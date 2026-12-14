const express = require('express');
const { createHash } = require('node:crypto');
const { getCheckoutPool } = require('./db');

const router = express.Router();

class CheckoutError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

function validate(body) {
  const invalid = message => { throw new CheckoutError(400, message); };
  if (!body || body.paymentMethod !== 'COD') invalid('Only simulated Cash on Delivery is available.');
  const key = body.idempotencyKey;
  if (typeof key !== 'string' || !/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(key)) {
    invalid('Invalid checkout key.');
  }
  function field(name, max, optional = false) {
    const value = body.delivery?.[name] ?? '';
    if (typeof value !== 'string' || (!optional && !value.trim()) ||
        value.length > max || /[\x00-\x1f]/.test(value)) invalid('Check your delivery details.');
    return value.trim();
  }
  const delivery = {
    name: field('name', 200), email: field('email', 254).toLowerCase(),
    phone: field('phone', 20).replace(/[ ()-]/g, ''),
    address1: field('address1', 255), address2: field('address2', 255, true),
    city: field('city', 100), state: field('state', 100), pin: field('pin', 6)
  };
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(delivery.email)) invalid('Check your email address.');
  if (!/^(?:\+91)?[6-9]\d{9}$/.test(delivery.phone)) invalid('Enter an Indian mobile number.');
  if (!/^[1-9]\d{5}$/.test(delivery.pin)) invalid('Enter a six-digit PIN code.');

  if (!Array.isArray(body.items) || !body.items.length) invalid('Your bag is empty.');
  const seen = new Set();
  const positive = n => Number.isInteger(n) && n > 0 && n <= 4294967295;
  const items = body.items.map(item => {
    if (!item || !positive(item.productId) || !positive(item.variantId) ||
        !positive(item.quantity) || seen.has(item.variantId) ||
        typeof item.expectedPrice !== 'string' || !/^\d{1,8}\.\d{2}$/.test(item.expectedPrice)) {
      invalid('Check your bag items and quantities.');
    }
    seen.add(item.variantId);
    return { productId: item.productId, variantId: item.variantId,
      quantity: item.quantity, expectedPrice: item.expectedPrice };
  });
  // The same lock order reduces deadlocks when two bags overlap.
  items.sort((a, b) => a.variantId - b.variantId);
  const hash = createHash('sha256').update(JSON.stringify({ delivery, items })).digest('hex');
  return { key, hash, delivery, items };
}

async function previousOrder(db, order) {
  const [rows] = await db.execute(
    'SELECT order_id, request_hash FROM orders WHERE idempotency_key = ?', [order.key]);
  if (!rows.length) return null;
  if (rows[0].request_hash !== order.hash) {
    throw new CheckoutError(409, 'This checkout was already submitted with different details.');
  }
  return { orderId: String(rows[0].order_id), replayed: true };
}

async function guestId(db, delivery) {
  // Never accept a customer ID from the browser or update an existing profile.
  try {
    const [result] = await db.execute(
      'INSERT INTO customers (full_name, email, phone) VALUES (?, ?, ?)',
      [delivery.name, delivery.email, delivery.phone]);
    return result.insertId;
  } catch (error) {
    if (error.code !== 'ER_DUP_ENTRY') throw error;
    const [rows] = await db.execute(
      'SELECT customer_id FROM checkout_guests WHERE email = ? FOR SHARE', [delivery.email]);
    if (!rows.length) throw new CheckoutError(409, 'This email cannot be used for guest checkout.');
    return rows[0].customer_id;
  }
}

async function addItem(db, orderId, item) {
  const [rows] = await db.execute(
    'SELECT product_id, price, stock_quantity FROM product_variants WHERE variant_id = ? AND is_active = 1 FOR UPDATE',
    [item.variantId]);
  const variant = rows[0];
  if (!variant || variant.product_id !== item.productId) {
    throw new CheckoutError(409, 'An option is unavailable. Review your bag.');
  }
  // Only the database price is recorded. The displayed price is a change check.
  if (variant.price !== item.expectedPrice) {
    throw new CheckoutError(409, 'A price changed. Review your bag before ordering.');
  }
  if (variant.stock_quantity < item.quantity) {
    throw new CheckoutError(409, 'Insufficient stock. Review your bag.');
  }
  const [result] = await db.execute(
    'UPDATE product_variants SET stock_quantity = stock_quantity - ? WHERE variant_id = ? AND is_active = 1 AND stock_quantity >= ?',
    [item.quantity, item.variantId, item.quantity]);
  if (result.affectedRows !== 1) throw new CheckoutError(409, 'Stock changed. Review your bag.');
  await db.execute(
    'INSERT INTO order_items (order_id, variant_id, quantity, unit_price) VALUES (?, ?, ?, ?)',
    [orderId, item.variantId, item.quantity, variant.price]);
}

async function placeOrder(order) {
  const db = await getCheckoutPool().getConnection();
  try {
    const previous = await previousOrder(db, order);
    if (previous) return previous;
    await db.beginTransaction();
    try {
      const d = order.delivery;
      const customerId = await guestId(db, d);
      const [result] = await db.execute(
        `INSERT INTO orders (customer_id, customer_name, customer_email, customer_phone,
          address_line1, address_line2, city, state, postal_code, country, payment_method,
          idempotency_key, request_hash)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'India', 'COD', ?, ?)`,
        [customerId, d.name, d.email, d.phone, d.address1, d.address2 || null,
          d.city, d.state, d.pin, order.key, order.hash]);
      for (const item of order.items) await addItem(db, result.insertId, item);
      await db.commit();
      return { orderId: String(result.insertId), replayed: false };
    } catch (error) {
      try { await db.rollback(); } catch (failure) { db.destroy(); throw failure; }
      // A concurrent request can win the unique-key race after our first lookup.
      if (error.code === 'ER_DUP_ENTRY') {
        const previous = await previousOrder(db, order);
        if (previous) return previous;
      }
      throw error;
    }
  } finally {
    db.release();
  }
}

router.post('/', express.json({ limit: '64kb' }), async (req, res) => {
  if (!req.is('application/json')) return res.status(415).json({ error: 'Expected JSON.' });
  const result = await placeOrder(validate(req.body));
  res.status(result.replayed ? 200 : 201).json(result);
});

router.use((error, req, res, next) => {
  if (error instanceof CheckoutError) return res.status(error.status).json({ error: error.message });
  if (error.status >= 400 && error.status < 500) {
    return res.status(error.status).json({ error: 'Invalid checkout request.' });
  }
  res.status(503).json({ error: 'Order not confirmed. Retry with the same details.' });
});

module.exports = router;
