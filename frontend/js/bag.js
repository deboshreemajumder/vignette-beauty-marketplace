import { galleryImages } from './gallery.mjs';
import { money, creditPhoto } from './product-utils.js';

const key = 'vignette-bag-v1';
const toolbar = document.querySelector('.toolbar');
let tools = toolbar.querySelector('.tools');
if (!tools) {
  tools = document.createElement('div');
  tools.className = 'tools';
  toolbar.append(tools);
}

// Only fixed markup goes here. Product and storage values use textContent.
const icon = document.createElement('button');
icon.id = 'bag-button';
icon.setAttribute('aria-haspopup', 'dialog');
icon.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4.5 7.5h15L21 22H3ZM8 9V6a4 4 0 0 1 8 0v3"/></svg><span></span>';
tools.append(icon);

const bag = document.createElement('dialog');
bag.id = 'bag';
bag.setAttribute('aria-labelledby', 'bag-title');
bag.innerHTML = `
  <div class="bag-header">
    <h2 id="bag-title">Shopping bag</h2>
    <button aria-label="Close shopping bag" autofocus>×</button>
  </div>
  <div id="bag-body">
    <div id="bag-message" role="status"></div>
    <div id="bag-items"></div>
  </div>
  <div class="bag-footer">
    <div id="bag-total" aria-live="polite"></div>
    <a id="checkout-link" class="cta" href="/checkout.html" hidden>Proceed to checkout</a>
    <button class="cta">Continue shopping</button>
  </div>`;
document.body.append(bag);
const items = bag.querySelector('#bag-items');
const message = bag.querySelector('#bag-message');
const total = bag.querySelector('#bag-total');
const close = bag.querySelector('.bag-header button');
close.onclick = () => bag.close();
const checkout = bag.querySelector('#checkout-link');
bag.querySelector('button.cta').onclick = () => bag.close();

let lines = [];
let busy = false;
let storageWarning = '';
const count = () => lines.reduce((sum, line) => sum + line.quantity, 0);
const positive = value => Number.isSafeInteger(value) && value > 0;
const validPrice = price => /^\d{1,8}(\.\d{1,2})?$/.test(price);

function updateIcon() {
  const quantity = count();
  icon.querySelector('span').textContent = quantity || '';
  icon.setAttribute('aria-label', 'Shopping bag, ' + quantity + (quantity === 1 ? ' item' : ' items'));
}

function restore() {
  try {
    const saved = JSON.parse(localStorage.getItem(key) ?? '[]');
    const seen = new Set();
    if (!Array.isArray(saved)) throw new Error();
    lines = saved.filter(line => {
      if (!line || !positive(line.productId) || !positive(line.variantId) ||
          !positive(line.quantity) || !validPrice(line.unitPrice) ||
          !['name', 'brand', 'shade', 'size'].every(field => typeof line[field] === 'string') ||
          seen.has(line.variantId)) return false;
      seen.add(line.variantId);
      return true;
    });
    storageWarning = saved.length === lines.length ? '' : 'Some saved items could not be restored.';
  } catch {
    storageWarning = 'Your saved bag could not be read in this browser.';
  }
  updateIcon();
}

function save() {
  try {
    const value = JSON.stringify(lines);
    if (localStorage.getItem(key) !== value) localStorage.setItem(key, value);
    storageWarning = '';
  } catch {
    storageWarning = 'Changes are only available on this page. Browser storage is unavailable.';
  }
  updateIcon();
}

async function fetchProduct(id) {
  try {
    const response = await fetch('/api/products/' + id, { cache: 'no-store', signal: AbortSignal.timeout(8000) });
    if (response.status === 404) return null;
    if (!response.ok) throw new Error();
    const { product } = await response.json();
    if (product.id !== id || !Array.isArray(product.variants)) throw new Error();
    return product;
  } catch {
    throw new Error('Unable to check stock. Please try again.');
  }
}

function variantFor(product, id) {
  return product?.variants.find(v => v.id === id && validPrice(v.price) &&
    Number.isSafeInteger(v.stockQuantity) && v.stockQuantity >= 0);
}

function makeLine(product, variant, quantity) {
  return {
    productId: product.id, variantId: variant.id,
    name: product.name, brand: product.brand.name,
    shade: variant.shadeName, size: variant.sizeLabel,
    unitPrice: variant.price, quantity, stock: variant.stockQuantity,
    image: galleryImages(product.images, variant.id)[0]?.url || ''
  };
}

// Recheck the chosen SKU before every addition, including the plus button.
export async function addToBag(productId, variantId) {
  if (busy) throw new Error('Please wait for the current bag update.');
  const opening = !bag.open;
  busy = true;
  try {
    const product = await fetchProduct(productId);
    const variant = variantFor(product, variantId);
    const line = lines.find(entry => entry.variantId === variantId);
    if (!variant || !variant.stockQuantity || (line && line.productId !== productId)) {
      if (line) {
        line.stock = 0;
        save();
      }
      throw new Error('This option is currently unavailable.');
    }
    const quantity = (line?.quantity || 0) + 1;
    if (quantity > variant.stockQuantity) {
      if (line) {
        Object.assign(line, makeLine(product, variant, variant.stockQuantity));
        save();
      }
      throw new Error('Only ' + variant.stockQuantity + ' available for this option.');
    }
    const next = makeLine(product, variant, quantity);
    if (line) Object.assign(line, next);
    else lines.push(next);
    save();
    if (opening) {
      bag.showModal();
      busy = false;
      await refresh(product, 'Added to bag.');
    } else {
      render('Added to bag.');
    }
  } finally {
    busy = false;
  }
}

// Fetch each distinct product once, even if several shades are in the bag.
async function refresh(knownProduct = null, note = '') {
  if (busy) return;
  if (!lines.length) return render();
  busy = true;
  checkout.hidden = true;
  message.textContent = 'Checking prices and availability…';
  items.replaceChildren();
  total.replaceChildren();
  const catalog = new Map();
  if (knownProduct) catalog.set(knownProduct.id, knownProduct);
  const snapshot = lines;
  let adjusted = false;
  try {
    for (const line of lines) {
      if (!catalog.has(line.productId)) {
        catalog.set(line.productId, await fetchProduct(line.productId).catch(() => undefined));
        // Another tab may have replaced the saved bag during a request.
        if (snapshot !== lines) return;
      }
      const product = catalog.get(line.productId);
      const variant = variantFor(product, line.variantId);
      if (!variant) {
        line.stock = product === undefined ? null : 0;
        continue;
      }
      const quantity = variant.stockQuantity ? Math.min(line.quantity, variant.stockQuantity) : line.quantity;
      if (quantity !== line.quantity || line.unitPrice !== variant.price) adjusted = true;
      Object.assign(line, makeLine(product, variant, quantity));
    }
    save();
  } finally {
    busy = false;
  }
  render(adjusted ? note + ' Prices or quantities were updated to match the catalogue.' : note);
}

function node(tag, text, className) {
  const el = document.createElement(tag);
  el.textContent = text;
  if (className) el.className = className;
  return el;
}

function control(text, label, disabled, action) {
  const button = node('button', text);
  button.setAttribute('aria-label', label);
  button.disabled = disabled;
  button.onclick = action;
  return button;
}

function render(note = '') {
  const focus = document.activeElement.getAttribute('aria-label');
  items.replaceChildren();
  total.replaceChildren();
  checkout.hidden = !lines.length || !!storageWarning || lines.some(line => !line.stock || line.quantity > line.stock);
  message.textContent = [storageWarning, note].filter(Boolean).join(' ');
  if (!lines.length) {
    items.append(node('h3', 'Your bag is empty'), node('p', 'Explore the collection to find your favourites.'));
    const browse = node('a', 'Browse products');
    browse.href = '/catalogue.html';
    items.append(browse);
    return;
  }

  let subtotal = 0;
  for (const line of lines) {
    const row = node('div', '', 'bag-line');
    const photo = node('div', 'vignette', 'product-photo');
    if (typeof line.image === 'string' && line.image.startsWith('/assets/images/')) {
      const image = document.createElement('img');
      image.alt = '';
      image.onerror = () => { photo.textContent = 'vignette'; };
      image.src = line.image;
      photo.replaceChildren(image);
    }
    const info = node('div', '');
    const name = node('a', line.name);
    name.href = '/product.html?id=' + line.productId;
    const option = [line.shade, line.size].filter(Boolean).join(' · ');
    info.append(node('strong', line.brand), name, node('small', option));
    creditPhoto(photo.querySelector('img'), line.image, info);
    // Work in whole paise to avoid decimal rounding errors.
    const amount = Math.round(Number(line.unitPrice) * 100) * line.quantity;
    if (line.stock > 0) subtotal += amount;
    const pricing = node('div', '', 'bag-pricing');
    if (line.stock > 0) {
      pricing.append(node('span', money.format(line.unitPrice) + ' each'), node('strong', money.format(amount / 100)));
    } else {
      pricing.textContent = line.stock === null ? 'Stock check failed' : 'Out of stock';
    }
    info.append(pricing);
    const actions = node('div', '', 'bag-actions');
    const label = line.name + ' ' + option;
    const minus = control('−', 'Decrease ' + label, line.quantity <= 1, () => {
      if (busy) return;
      line.quantity--;
      save();
      render();
    });
    const plus = control('+', 'Increase ' + label, !line.stock || line.quantity >= line.stock, async () => {
      if (busy) return;
      message.textContent = 'Checking availability…';
      try {
        await addToBag(line.productId, line.variantId);
      } catch (error) {
        render(error.message);
      }
    });
    const remove = control('Remove', 'Remove ' + label, false, () => {
      if (busy) return;
      lines = lines.filter(entry => entry !== line);
      save();
      render('Item removed.');
      close.focus();
    });
    actions.append(minus, node('span', line.quantity), plus, remove);
    info.append(actions);
    if (line.stock && line.quantity >= line.stock) info.append(node('small', 'Stock limit reached'));
    row.append(photo, info);
    items.append(row);
  }
  if (lines.some(line => !line.stock)) {
    items.append(node('small', 'Unavailable or unverified items are excluded from the subtotal. '),
      control('Retry', 'Retry stock check', false, () => refresh()));
  }
  total.append(node('span', 'Subtotal · ' + count() + (count() === 1 ? ' item' : ' items')),
    node('strong', money.format(subtotal / 100)));
  if (focus && bag.open) {
    const buttons = [...bag.querySelectorAll('button')];
    (buttons.find(button => !button.disabled && button.getAttribute('aria-label') === focus) || close).focus();
  }
}

icon.onclick = () => {
  bag.showModal();
  refresh();
};
restore();
window.addEventListener('storage', event => {
  if (event.key !== key && event.key !== null) return;
  restore();
  if (bag.open) render();
});
window.addEventListener('pageshow', event => {
  if (event.persisted) {
    restore();
    if (bag.open) refresh();
  }
});

// The checkout page uses a snapshot. Never clear items edited during a request.
export async function checkoutSnapshot() {
  await refresh();
  if (storageWarning || busy) throw new Error('Enable browser storage and refresh the page.');
  return structuredClone(lines);
}

export function bagMatches(snapshot) {
  return JSON.stringify(snapshot) === localStorage.getItem(key);
}

export function clearOrderedBag(snapshot) {
  if (!bagMatches(snapshot)) return false;
  localStorage.removeItem(key);
  lines = [];
  updateIcon();
  return true;
}
