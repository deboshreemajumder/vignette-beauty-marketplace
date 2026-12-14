import { addToBag } from './bag.js';
import { galleryImages } from './gallery.mjs';
import { tree, element, link, categoryLink } from './navigation.js';
import { money, findPath, creditPhoto } from './product-utils.js';

const select = selector => document.querySelector(selector);
const feedback = select('#feedback');

function showError(message, retry = false) {
  feedback.replaceChildren(element('h1', message), link('Browse products', '/catalogue.html'));
  if (retry) {
    const button = element('button', 'Try again');
    button.onclick = () => location.reload();
    feedback.append(button);
  }
}

function gallery(product, variantId) {
  const photo = select('#photo');
  const thumbnails = select('#thumbnails');
  const images = galleryImages(product.images, variantId);
  thumbnails.replaceChildren();
  photo.parentElement.querySelector('.refill-note')?.remove();
  photo.parentElement.querySelector('.photo-credit')?.remove();
  photo.textContent = 'vignette';

  function display(image) {
    const main = element('img');
    main.alt = image.altText || product.name;
    main.onerror = () => {
      if (!photo.contains(main)) return;
      const next = images[images.indexOf(image) + 1];
      if (next) display(next);
      else photo.textContent = 'vignette';
    };
    main.src = image.url;
    photo.replaceChildren(main);
    photo.parentElement.querySelector('.refill-note')?.remove();
    const note = image.altText?.includes('Refill pouch shown separately.') && 'Promotional savings shown do not apply.';
    if (note) photo.after(element('small', 'You are buying the 500 ml bottle. Refill pouch not included. ' + note, 'refill-note'));
    photo.parentElement.querySelector('.photo-credit')?.remove();
    creditPhoto(main, image.url, photo.parentElement);
    for (const button of thumbnails.children) {
      button.setAttribute('aria-pressed', String(button.dataset.url === image.url));
    }
  }

  if (images.length > 1) {
    images.forEach((image, index) => {
      const button = element('button');
      button.dataset.url = image.url;
      button.setAttribute('aria-label', 'View image ' + (index + 1) + ' ' + (image.altText || ''));
      const thumb = element('img');
      thumb.alt = '';
      thumb.onerror = () => button.remove();
      thumb.src = image.url;
      button.append(thumb);
      if (image.altText?.includes('Refill pouch shown separately.')) {
        button.append(element('small', 'Refill only'));
        button.setAttribute('aria-label', 'View refill pouch for reference. Not included.');
      }
      button.onclick = () => display(image);
      thumbnails.append(button);
    });
  }
  if (images.length) display(images[0]);
}

// Each button represents an actual SKU, including its specific shade and size.
function showVariants(product) {
  const { variants } = product;
  const add = select('#add-to-bag');
  const message = select('#pending');
  let selected;
  let busy = false;
  add.onclick = async () => {
    if (busy || !selected || selected.stockQuantity < 1) return;
    busy = true;
    add.disabled = true;
    message.textContent = 'Checking availability?';
    try {
      await addToBag(product.id, selected.id);
      message.textContent = '';
    } catch (error) {
      message.textContent = error.message;
    } finally {
      busy = false;
      add.disabled = !selected || selected.stockQuantity < 1;
    }
  };
  const options = select('#options');
  if (!variants.length) {
    gallery(product);
    select('#stock').textContent = 'No variants available';
    return;
  }
  const sizes = new Set(variants.map(v => v.sizeLabel));
  function choose(variant) {
    if (busy) return;
    selected = variant;
    gallery(product, variant.id);
    add.disabled = variant.stockQuantity < 1;
    message.textContent = '';
    select('#price').textContent = money.format(variant.price);
    select('#shade').textContent = variant.shadeName ? 'Shade · ' + variant.shadeName : '';
    select('#size').textContent = variant.sizeLabel ? 'Size · ' + variant.sizeLabel : '';
    select('#stock').textContent = variant.stockQuantity > 0
      ? 'In stock · ' + variant.stockQuantity + ' available' : 'Out of stock';
    for (const button of options.children) {
      button.setAttribute('aria-pressed', String(button.dataset.id === String(variant.id)));
    }
  }

  for (const variant of variants) {
    const button = element('button');
    button.dataset.id = variant.id;
    const labels = [variant.shadeName];
    if (!variant.shadeName || sizes.size > 1) labels.push(variant.sizeLabel);
    const name = labels.filter(Boolean).join(' · ') || 'Standard';
    if (/^#[0-9a-f]{6}$/i.test(variant.shadeHex)) {
      const swatch = element('span', null, 'swatch');
      swatch.style.backgroundColor = variant.shadeHex;
      button.append(swatch);
    }
    button.disabled = variant.stockQuantity === 0;
    button.append(name + (button.disabled ? ' · Out of stock' : ''));
    button.onclick = () => choose(variant);
    options.append(button);
  }
  choose(variants.find(variant => variant.stockQuantity > 0) || variants[0]);
}

async function loadProduct() {
  const ids = new URLSearchParams(location.search).getAll('id');
  const id = ids[0];
  if (ids.length !== 1 || !/^[1-9]\d*$/.test(id) || Number(id) > 4294967295) {
    return showError('Invalid product ID');
  }
  const response = await fetch('/api/products/' + id);
  if (response.status === 404) return showError('Product unavailable');
  if (!response.ok) throw new Error('Request failed');
  const { product } = await response.json();
  document.title = product.name + ' | vignette';
  select('#brand').textContent = product.brand.name;
  select('#detail h1').textContent = product.name;
  select('#description').textContent = product.description;
  showVariants(product);
  feedback.hidden = true;
  select('#detail').hidden = false;

  const roots = await tree;
  const path = findPath(roots || [], String(product.primaryCategoryId));
  const links = path ? path.map(categoryLink) : [link('Catalogue', '/catalogue.html')];
  select('.crumbs').append(...links, element('span', product.name));
}

loadProduct().catch(() => showError('Unable to load this product', true));
