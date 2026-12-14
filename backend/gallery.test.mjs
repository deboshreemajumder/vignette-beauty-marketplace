import test from 'node:test';
import assert from 'node:assert/strict';
import { galleryImages } from '../frontend/js/gallery.mjs';

test('variant angles precede shared photos and never cross shades', () => {
  const image = (name, variantId) => ({ url: '/assets/images/' + name, variantId });
  const shared = image('swatches', null);
  const primary = image('pink', 1);
  const angle = image('pink-side', 1);
  const other = image('red', 2);
  const all = [shared, primary, angle, other, shared, { url: 'https://invalid.test' }];
  assert.deepEqual(galleryImages(all, 1), [primary, angle, shared]);
  assert.deepEqual(galleryImages(all, 2), [other, shared]);
  assert.deepEqual(galleryImages(all, 3), [shared]);
  assert.deepEqual(galleryImages([shared, image('box')]), [shared, image('box')]);
  assert.deepEqual(galleryImages([primary], 2), []);
});
