// Run with node --test backend/orders.test.js. No MySQL access or .env needed.
const test = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const { randomUUID } = require('node:crypto');

test('guest order HTTP and transaction contract', async t => {
  const log = [];
  let existing, registered, failure, race;
  const duplicate = () => Object.assign(new Error('private'), { code: 'ER_DUP_ENTRY' });
  const db = {
    beginTransaction: async () => log.push('begin'),
    rollback: async () => log.push('rollback'),
    commit: async () => log.push('commit'),
    release: () => log.push('release'),
    async execute(sql, args) {
      log.push(sql);
      if (sql.startsWith('SELECT order_id')) return [existing ? [existing] : []];
      if (sql.startsWith('INSERT INTO customers')) {
        if (registered !== undefined) throw duplicate();
        return [{ insertId: 7 }];
      }
      if (sql.includes('FROM checkout_guests')) return [registered ? [] : [{ customer_id: 7 }]];
      if (sql.startsWith('INSERT INTO orders')) {
        assert.equal(args[0], 7);
        if (race) {
          existing = { order_id: 42, request_hash: args.at(-1) };
          throw duplicate();
        }
        db.hash = args.at(-1);
        return [{ insertId: 42 }];
      }
      if (sql.includes('FOR UPDATE')) return [[{ product_id: 1, price: '12.50', stock_quantity: 2 }]];
      if (sql.startsWith('UPDATE product_variants')) return [{ affectedRows: failure === 'stock' ? 0 : 1 }];
      if (sql.startsWith('INSERT INTO order_items')) {
        if (failure === 'item') throw new Error('private');
        assert.equal(args[3], '12.50');
        return [{}];
      }
      throw new Error('Unexpected query');
    }
  };
  // Replace the entire database module before loading the route.
  require.cache[require.resolve('./db')] = {
    loaded: true, exports: { getCheckoutPool: () => ({ getConnection: async () => db }) }
  };
  const server = express().use('/api/orders', require('./orders')).listen(0, '127.0.0.1');
  t.after(() => server.close());
  await new Promise(resolve => server.once('listening', resolve));
  const url = 'http://127.0.0.1:' + server.address().port + '/api/orders';
  const line = { productId: 1, variantId: 3, quantity: 1, expectedPrice: '12.50' };
  const body = {
    paymentMethod: 'COD', idempotencyKey: randomUUID(), items: [line],
    delivery: { name: 'Demo', email: 'demo@example.invalid', phone: '9000000000',
      address1: 'Sample', city: 'Test', state: 'Test', pin: '600001' }
  };
  async function post(status, changes = {}) {
    log.length = 0;
    const res = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ ...body, ...changes }) });
    const data = await res.json();
    assert.equal(res.status, status, JSON.stringify(data));
    assert(!JSON.stringify(data).includes('private'));
    if (status === 400) assert.equal(log.length, 0);
    if (log.includes('begin')) {
      assert.deepEqual(log.filter(entry => !entry.startsWith('SELECT')).slice(-2), [status === 201 ? 'commit' : 'rollback', 'release']);
    }
    return data;
  }
  await post(400, { items: [] });
  await post(400, { items: [line, line] });
  await post(400, { items: [{ ...line, quantity: -1 }] });
  await post(400, { paymentMethod: 'card' });
  await post(400, { delivery: {} });
  await post(409, { items: [{ ...line, expectedPrice: '0.01' }] });
  await post(409, { items: [{ ...line, productId: 99 }] });
  await post(409, { items: [{ ...line, quantity: 3 }] });
  failure = 'stock';
  await post(409);
  failure = 'item';
  await post(503);
  failure = null;
  registered = true;
  await post(409);
  assert(!log.some(sql => sql.startsWith('INSERT INTO orders')));
  registered = false;
  await post(201);
  registered = undefined;
  assert.equal((await post(201)).orderId, '42');
  existing = { order_id: 42, request_hash: db.hash };
  assert.equal((await post(200)).replayed, true);
  assert(!log.includes('begin'));
  await post(409, { items: [{ ...line, quantity: 2 }] });
  existing = null;
  race = true;
  assert.equal((await post(200)).replayed, true);
});
