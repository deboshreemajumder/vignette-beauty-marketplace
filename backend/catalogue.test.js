// Read-only integration tests. Use a local copy of the seeded Vignette catalogue.
const test = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const { once } = require('node:events');
const { getPool } = require('./db');

test('seeded catalogue', async t => {
  const server = express().use('/api', require('./catalogue')).listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(async () => {
    server.close();
    await getPool().end();
  });
  async function get(path, status = 200) {
    const response = await fetch('http://127.0.0.1:' + server.address().port + '/api/' + path);
    assert.equal(response.status, status, path);
    return response.json();
  }

  const { products } = await get('products?limit=100');
  const { categories } = await get('categories');
  const { brands } = await get('brands');
  const ids = rows => rows.map(row => row.id).sort((a, b) => a - b);
  const flatten = nodes => nodes.flatMap(node => [node, ...flatten(node.children)]);
  assert.equal(products.length, 60);
  assert.equal(brands.length, 20);
  assert.equal(flatten(categories).length, 50);

  await t.test('product detail, membership, images and unique SKUs', async () => {
    const skus = new Set();
    let images = 0;
    for (const item of products) {
      const { product } = await get('products/' + item.id);
      assert.equal(product.name, item.name);
      assert.deepEqual(product.brand, item.brand);
      assert(product.categories.some(c => c.id === product.primaryCategoryId));
      assert(product.variants.length);
      item.variants = product.variants;
      for (const variant of item.variants) {
        assert(!skus.has(variant.sku));
        skus.add(variant.sku);
        assert.match(variant.price, /^\d+\.\d{2}$/);
        assert(variant.stockQuantity >= 0);
      }
      images += product.images.length;
    }
    assert.equal(skus.size, 176);
    assert.equal(images, 246);
  });

  await t.test('every category includes descendants once', async () => {
    for (const node of flatten(categories)) {
      const allowed = new Set(ids(flatten([node])));
      const expected = products.filter(p => p.categories.some(c => allowed.has(c.id)));
      const result = await get('products?limit=100&categoryId=' + node.id);
      assert.deepEqual(ids(result.products), ids(expected), node.name);
      assert.equal(result.pagination.total, expected.length);
    }
  });

  await t.test('brand and product searches, combined filters and empty results', async () => {
    for (const brand of brands) {
      const result = await get('products?limit=100&brandId=' + brand.id);
      assert.deepEqual(ids(result.products), ids(products.filter(p => p.brand.id === brand.id)));
    }
    const blush = products.find(p => p.name === 'Soft Pinch Liquid Blush');
    assert((await get('products?search=rare%20beauty')).products.some(p => p.id === blush.id));
    for (const category of blush.categories) {
      const query = new URLSearchParams({ search: 'soft pinch', categoryId: category.id,
        brandId: blush.brand.id, minPrice: '2900', maxPrice: '2900', sort: 'price_desc' });
      const result = await get('products?' + query);
      assert.deepEqual(ids(result.products), blush.minPrice ? [blush.id] : []);
    }
    assert.equal((await get('products?search=absent-test-xyz')).pagination.total, 0);
  });

  await t.test('price sorting and pagination use only matching in-stock variants', async () => {
    for (const direction of ['asc', 'desc']) {
      const expected = [];
      for (const p of products) {
        const prices = p.variants.filter(v => v.stockQuantity && +v.price >= 3000.5 && +v.price <= 5300);
        if (prices.length) expected.push([p.id, Math.min(...prices.map(v => +v.price))]);
      }
      expected.sort(([a, x], [b, y]) => (direction === 'asc' ? x - y : y - x) || a - b);
      const actual = [];
      for (let page = 1; page <= Math.max(1, Math.ceil(expected.length / 12)); page++) {
        const result = await get('products?minPrice=3000.50&maxPrice=5300&sort=price_' + direction + '&page=' + page);
        assert.equal(result.pagination.total, expected.length);
        actual.push(...result.products.map(p => [p.id, +p.minPrice]));
      }
      assert.deepEqual(actual, expected);
    }
  });

  await t.test('invalid input and unavailable products', async () => {
    for (const query of ['page=0', 'limit=101', 'minPrice=-1', 'maxPrice=1.234',
      'sort=invalid', 'brandId=1&brandId=2', 'minPrice=2&maxPrice=1', 'categoryId=x']) {
      await get('products?' + query, 400);
    }
    await get('products/invalid', 400);
    await get('products/4294967295', 404);
  });
});
