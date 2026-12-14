// Sample catalogue only. Prices are illustrative amounts in Indian rupees.
const products = [
  { id:'blush', brand:'Rare Beauty', name:'Soft Pinch Liquid Blush', price:2900, category:'Makeup', glam:true },
  { id:'milk', brand:'rhode', name:'Glazing Milk', price:3500, category:'Skincare', fresh:true },
  { id:'lipstick', brand:'Charlotte Tilbury', name:'Matte Revolution Lipstick', price:3650, category:'Makeup', glam:true },
  { id:'tint', brand:'ILIA', name:'Super Serum Skin Tint', price:4600, category:'Makeup', glam:true, fresh:true },
  { id:'fragrance', brand:'Maison Rose', name:'Rose Eau de Parfum', price:6200, category:'Fragrance', fresh:true },
  { id:'tools', brand:'Atelier Lumière', name:'Powder Brush Set', price:2100, category:'Tools' }
];

const select = selector => document.querySelector(selector);
const grid = select('#products .grid');
const wishlist = new Set();
try {
  for (const id of JSON.parse(localStorage.getItem('vignette-wishlist') || '[]')) wishlist.add(id);
} catch { /* Keep the wishlist in memory when storage is unavailable. */ }

function showProducts(filter) {
  let results = products.filter(item => [item.brand, item.category].includes(filter));
  if (filter === 'Bestsellers') results = products.slice(0, 4);
  if (filter === 'The Soft Glam Edit') results = products.filter(item => item.glam);
  if (filter === 'Wishlist') results = products.filter(item => wishlist.has(item.id));
  select('#products h2').textContent = filter;
  select('#products p button').hidden = filter === 'Bestsellers';
  select('#saved').classList.toggle('active', wishlist.size > 0);
  grid.innerHTML = results.map(item => `
    <article>
      <a class="product-link" data-feature="${item.id}">
        <img src="assets/images/${item.id}.jpg" alt="${item.name}" loading="lazy">
        <h3>${item.brand}</h3>
        <span>${item.name}</span>
        <strong>₹${item.price.toLocaleString('en-IN')}</strong>
      </a>
      <button data-id="${item.id}" aria-label="Wishlist, ${item.name}" aria-pressed="${wishlist.has(item.id)}">
        <svg><use href="#heart"/></svg>
      </button>
    </article>`).join('');
  connectProductLinks();
  if (!results.length) grid.textContent = filter === 'Wishlist' ? 'Your wishlist is empty.' : 'No products found.';
  grid.querySelectorAll('button').forEach(button => {
    button.onclick = () => {
      const id = button.dataset.id;
      if (wishlist.has(id)) wishlist.delete(id);
      else wishlist.add(id);
      try { localStorage.setItem('vignette-wishlist', JSON.stringify([...wishlist])); } catch {}
      showProducts(filter);
      grid.querySelector('[data-id="' + id + '"]')?.focus({ preventScroll:true });
    };
  });
}
// Keep local wishlist keys separate from database IDs.
function connectProductLinks() {
  for (const anchor of grid.querySelectorAll('[data-feature]')) {
    const item = products.find(entry => entry.id === anchor.dataset.feature);
    if (item.productId) {
      anchor.href = '/product.html?id=' + item.productId;
      anchor.querySelector('strong').textContent = item.cataloguePrice;
    }
  }
}

showProducts('Bestsellers');
async function loadFeaturedIds() {
  const pending = new Set(products);
  for (let page = 1; pending.size; page++) {
    const response = await fetch('/api/products?limit=100&page=' + page);
    if (!response.ok) throw new Error('Catalogue unavailable');
    const { products: records, pagination } = await response.json();
    for (const button of document.querySelectorAll('#brands [data-filter]')) {
      const match = records.find(p => p.brand.name === button.dataset.filter);
      if (match) button.onclick = () => location.assign('/catalogue.html?brandId=' + match.brand.id);
    }
    for (const item of pending) {
      const match = records.find(p => p.brand.name === item.brand && p.name === item.name);
      if (match) {
        item.productId = match.id;
        const prefix = match.minPrice === match.maxPrice ? '' : 'From ';
        item.cataloguePrice = match.minPrice == null ? 'Out of stock' :
          prefix + '₹' + Number(match.minPrice).toLocaleString('en-IN');
        pending.delete(item);
      }
    }
    connectProductLinks();
    if (page >= pagination.totalPages) break;
  }
}
loadFeaturedIds().catch(() => {
  const notice = document.createElement('p');
  notice.textContent = 'Product details are temporarily unavailable.';
  grid.after(notice);
});

function browse(filter) {
  if (select('#navigation').classList.contains('open')) select('#menu').click();
  showProducts(filter);
  select('#products').scrollIntoView();
}
document.querySelectorAll('[data-filter]').forEach(button => {
  button.onclick = () => browse(button.dataset.filter);
});
select('#saved').onclick = () => browse('Wishlist');
const searchPanel = select('#search-panel');
searchPanel.addEventListener('click', event => {
  if (event.target.closest('a, [data-preview]')) searchPanel.hidePopover();
});

// These previews do not submit or store any personal information.
function preview(title, message) {
  select('dialog h2').textContent = title;
  select('dialog p').textContent = message;
  select('dialog').showModal();
}
document.querySelectorAll('[data-preview]').forEach(button => {
  button.onclick = () => preview(button.dataset.preview, 'This feature is coming soon.');
});
select('#newsletter form').onsubmit = event => {
  event.preventDefault();
  preview('Newsletter preview', 'Subscriptions are coming soon. Your email was not saved.');
};
