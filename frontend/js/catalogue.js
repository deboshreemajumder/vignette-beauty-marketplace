import { money, findPath, creditPhoto } from './product-utils.js';
import { tree, element, link, label, categoryLink, request } from './navigation.js';

const params = new URLSearchParams(location.search);
const message = document.querySelector('[role=status]');
const cards = document.querySelector('#cards');
const pages = document.querySelector('.pages');
const crumbs = document.querySelector('.crumbs');
const filters = document.querySelector('#filters');
const fields = filters.elements;

function addCategories(nodes, parents = []) {
  for (const node of nodes) {
    const path = [...parents, label(node)];
    fields.categoryId.add(new Option(path.join(' / '), node.id));
    addCategories(node.children, path);
  }
}

// A fresh search starts on page one. Links and browser history retain the selection.
filters.oninput = () => fields.maxPrice.setCustomValidity('');
filters.onsubmit = event => {
  event.preventDefault();
  const next = new URLSearchParams();
  for (const [key, value] of new FormData(filters)) {
    if (!value.trim()) continue;
    // Number inputs accept scientific notation. Send validated prices as decimal INR.
    const field = fields.namedItem(key);
    next.set(key, field.type === 'number' ? field.valueAsNumber.toFixed(2) : value.trim());
  }
  if (fields.minPrice.valueAsNumber > fields.maxPrice.valueAsNumber) {
    fields.maxPrice.setCustomValidity('Maximum price must be at least the minimum price.');
    fields.maxPrice.reportValidity();
    return;
  }
  location.assign('/catalogue.html' + (next.size ? '?' + next : ''));
};

function heading(title) {
  document.title = title + ' | vignette';
  document.querySelector('h1').textContent = title;
  crumbs.append(element('span', title));
}

function card(product) {
  const article = element('article');
  article.dataset.productId = product.id;
  const photo = element('div', 'vignette', 'product-photo');
  photo.setAttribute('aria-hidden', 'true');
  if (product.imageUrl?.startsWith('/assets/images/')) {
    const image = element('img');
    image.alt = '';
    image.loading = 'lazy';
    image.onerror = () => { photo.textContent = 'vignette'; };
    image.src = product.imageUrl;
    photo.replaceChildren(image);
  }
  let price = 'Out of stock';
  if (product.minPrice != null) {
    price = (product.minPrice === product.maxPrice ? '' : 'From ') + money.format(product.minPrice);
  }
  const anchor = link('', '/product.html?id=' + product.id);
  anchor.className = 'product-link';
  anchor.append(photo, element('h3', product.brand.name), element('span', product.name), element('strong', price));
  article.append(anchor);
  creditPhoto(photo.querySelector('img'), product.imageUrl, article);
  return article;
}

function pageUrl(number) {
  const next = new URLSearchParams(params);
  next.set('page', number);
  return '/catalogue.html?' + next;
}

async function load() {
  if (params.get('section') === 'new-in') {
    heading('New In');
    message.textContent = 'Our next selection is coming soon.';
    pages.append(link('Browse all products', '/catalogue.html'));
    return;
  }
  const [roots, { brands }] = await Promise.all([tree, request('/api/brands')]);
  if (!roots) throw new Error('Categories unavailable');
  addCategories(roots);
  for (const brand of brands) fields.brandId.add(new Option(brand.name, brand.id));
  const query = new URLSearchParams({ page: params.get('page') ?? '1', limit: '12' });
  for (const [key] of new FormData(filters)) {
    const value = params.get(key)?.trim();
    if (!value) continue;
    fields.namedItem(key).value = value;
    query.set(key, value);
  }
  filters.hidden = false;
  if (params.has('categoryId')) {
    const path = findPath(roots, params.get('categoryId'));
    if (!path) {
      heading('Category unavailable');
      message.textContent = 'We could not find this category.';
      pages.append(link('Browse all products', '/catalogue.html'));
      return;
    }
    crumbs.append(...path.slice(0, -1).map(categoryLink));
    heading(label(path.at(-1)));
  } else heading(query.has('search') ? 'Search results' : 'All products');

  const { products, pagination } = await request('/api/products?' + query);
  const { total, page, totalPages } = pagination;
  if (!products.length) {
    const refined = ['search', 'brandId', 'minPrice', 'maxPrice'].some(key => query.has(key));
    message.textContent = total ? 'This page is unavailable.' : refined
      ? 'No matches found. Try another search or adjust your filters.'
      : 'No products in this category yet.';
    pages.append(total ? link('First page', pageUrl(1)) : link('Browse all products', '/catalogue.html'));
    return;
  }
  message.textContent = total + (total === 1 ? ' product' : ' products');
  cards.append(...products.map(card));
  if (totalPages > 1) {
    if (page > 1) pages.append(link('Previous', pageUrl(page - 1)));
    pages.append(element('span', 'Page ' + page + ' of ' + totalPages));
    if (page < totalPages) pages.append(link('Next', pageUrl(page + 1)));
  }
}

load().catch(() => {
  message.textContent = 'Unable to load this selection.';
  const retry = element('button', 'Try again');
  retry.onclick = () => location.reload();
  pages.replaceChildren(retry, link('All products', '/catalogue.html'));
});
