const router = require('express').Router();
const { getPool } = require('./db');

async function read(sql, values = []) {
  const [rows] = await getPool().execute({ sql, timeout: 5000 }, values);
  return rows;
}

class InvalidInput extends Error {}

function integer(value, field, max = 4294967295) {
  if (typeof value !== 'string' || !/^[1-9]\d*$/.test(value) || Number(value) > max) {
    throw new InvalidInput(`Invalid ${field}`);
  }
  return Number(value);
}

function checkQuery(query, allowed = []) {
  for (const key of Object.keys(query)) {
    if (!allowed.includes(key) || typeof query[key] !== 'string') {
      throw new InvalidInput('Unknown or repeated query parameter');
    }
  }
}

router.get('/brands', async (req, res) => {
  checkQuery(req.query);
  res.json({ brands: await read('SELECT brand_id AS id, name FROM brands ORDER BY name, brand_id') });
});

router.get('/categories', async (req, res) => {
  checkQuery(req.query);
  const rows = await read(`
    SELECT category_id AS id, name, parent_category_id AS parentId
    FROM categories ORDER BY name, category_id`);
  // Build every node first so children may arrive before their parents.
  const nodes = new Map(rows.map(row => [row.id, { ...row, children: [] }]));
  const roots = [];
  for (const node of nodes.values()) {
    if (node.parentId === null) roots.push(node);
    else nodes.get(node.parentId).children.push(node);
  }
  res.json({ categories: roots });
});

const productFrom = 'FROM products p JOIN brands b ON b.brand_id = p.brand_id';

// Aggregate before joining so each product has just one price range.
const productSelect = `
  SELECT p.product_id AS id, p.name, p.description, p.category_id AS primaryCategoryId,
         b.brand_id AS brandId, b.name AS brandName, prices.minPrice, prices.maxPrice,
         (SELECT i.image_url FROM product_images i WHERE i.product_id = p.product_id
          ORDER BY i.sort_order, i.image_id LIMIT 1) AS imageUrl
  ${productFrom}`;

// Both bounds must match the same available variant. With no budget keep sold-out products.
function priceJoin(q, values) {
  const filters = ['is_active = 1 AND stock_quantity > 0'];
  for (const [key, operator] of [['minPrice', '>='], ['maxPrice', '<=']]) {
    if (q[key] === undefined) continue;
    if (!/^\d{1,8}(\.\d{1,2})?$/.test(q[key])) throw new InvalidInput('Invalid ' + key);
    filters.push('price ' + operator + ' CAST(? AS DECIMAL(10,2))');
    values.push(q[key]);
  }
  if (Number(q.minPrice) > Number(q.maxPrice)) throw new InvalidInput('Invalid price range');
  return ` ${filters.length > 1 ? 'INNER' : 'LEFT'} JOIN (
    SELECT product_id, MIN(price) AS minPrice, MAX(price) AS maxPrice
    FROM product_variants WHERE ${filters.join(' AND ')} GROUP BY product_id
  ) prices ON prices.product_id = p.product_id`;
}

// Fetch all memberships for the page in one query, including secondary ones.
async function products(sql, values) {
  const rows = await read(productSelect + sql, values);
  if (!rows.length) return [];
  const links = await read(`
    SELECT pc.product_id AS productId, c.category_id AS id, c.name,
           c.parent_category_id AS parentId
    FROM product_categories pc JOIN categories c ON c.category_id = pc.category_id
    WHERE pc.product_id IN (${rows.map(() => '?').join(',')})
    ORDER BY c.name, c.category_id`, rows.map(row => row.id));
  const byId = new Map(rows.map(({ brandId, brandName, ...row }) =>
    [row.id, { ...row, brand: { id: brandId, name: brandName }, categories: [] }]));
  for (const { productId, ...category } of links) {
    byId.get(productId).categories.push(category);
  }
  return [...byId.values()];
}

router.get('/products', async (req, res) => {
  const q = req.query;
  checkQuery(q, ['categoryId', 'brandId', 'search', 'minPrice', 'maxPrice', 'sort', 'page', 'limit']);
  const page = integer(q.page ?? '1', 'page');
  const limit = integer(q.limit ?? '12', 'limit', 100);
  const conditions = [];
  const values = [];
  const prices = priceJoin(q, values);

  if (q.categoryId !== undefined) {
    // A membership can match directly, through its parent or through its
    // grandparent. EXISTS keeps one result even when several paths match.
    const id = integer(q.categoryId, 'categoryId');
    conditions.push(`EXISTS (
      SELECT 1 FROM product_categories pc
      JOIN categories c ON c.category_id = pc.category_id
      LEFT JOIN categories parent ON parent.category_id = c.parent_category_id
      WHERE pc.product_id = p.product_id
        AND (c.category_id = ? OR c.parent_category_id = ? OR parent.parent_category_id = ?)
    )`);
    values.push(id, id, id);
  }
  if (q.brandId !== undefined) {
    conditions.push('p.brand_id = ?');
    values.push(integer(q.brandId, 'brandId'));
  }
  if (q.search !== undefined) {
    const term = q.search.trim();
    if (!term || term.length > 100) throw new InvalidInput('Search must contain 1 to 100 characters');
    conditions.push('(LOCATE(?, p.name) OR LOCATE(?, p.description) OR LOCATE(?, b.name))');
    values.push(term, term, term);
  }

  let order = 'p.product_id';
  if (q.sort === 'price_asc') order = 'prices.minPrice IS NULL, prices.minPrice ASC, p.product_id';
  else if (q.sort === 'price_desc') order = 'prices.minPrice IS NULL, prices.minPrice DESC, p.product_id';
  else if (q.sort !== undefined) throw new InvalidInput('Use price_asc or price_desc');

  const where = conditions.length ? ' WHERE ' + conditions.join(' AND ') : '';
  const [{ total }] = await read(`SELECT COUNT(*) AS total ${productFrom}${prices}${where}`, values);
  const offset = (page - 1) * limit;
  const items = offset >= total ? [] : await products(
    `${prices}${where} ORDER BY ${order} LIMIT ? OFFSET ?`,
    [...values, String(limit), String(offset)]
  );
  res.json({ products: items, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } });
});

router.get('/products/:id', async (req, res) => {
  checkQuery(req.query);
  const id = integer(req.params.id, 'product ID');
  const [product] = await products(priceJoin({}, []) + ' WHERE p.product_id = ?', [id]);
  if (!product) return res.status(404).json({ error: 'Product not found' });

  product.variants = await read(`
    SELECT variant_id AS id, sku, shade_name AS shadeName, shade_hex AS shadeHex,
           size_label AS sizeLabel, price, stock_quantity AS stockQuantity
    FROM product_variants WHERE is_active = 1 AND product_id = ?
    ORDER BY variant_id`, [id]);
  // Read both pre-migration and variant-aware rows, exposing only public fields.
  const images = await read(`
    SELECT *
    FROM product_images WHERE product_id = ? ORDER BY sort_order, image_id`, [id]);
  product.images = images.map(row => ({
    id: row.image_id, url: row.image_url, altText: row.alt_text,
    sortOrder: row.sort_order, variantId: row.variant_id ?? null
  }));
  res.json({ product });
});

// Express 5 forwards rejected route promises here. Keep SQL details private.
router.use((error, req, res, next) => {
  if (error instanceof InvalidInput) return res.status(400).json({ error: error.message });
  if (error instanceof URIError) return res.status(400).json({ error: 'Invalid URL' });
  res.status(503).json({ error: 'Catalogue temporarily unavailable' });
});

module.exports = router;
