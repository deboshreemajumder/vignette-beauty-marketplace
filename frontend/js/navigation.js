import './bag.js';
export function element(tag, text, className) {
  const node = document.createElement(tag);
  if (text != null) node.textContent = text;
  if (className) node.className = className;
  return node;
}

export function link(text, href) {
  const anchor = element('a', text);
  anchor.href = href;
  return anchor;
}

export async function request(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error('Request failed');
  return response.json();
}

export const label = node => node.name === 'Tools & Brushes' ? 'Brushes & Tools' : node.name;
export const categoryLink = node => link(label(node), '/catalogue.html?categoryId=' + node.id);
const nav = document.querySelector('#navigation');
const menu = document.querySelector('#menu');
const mobile = matchMedia('(max-width:700px)');
let current;
let timer;

function expand(item) {
  clearTimeout(timer);
  if (current) {
    current.panel.hidden = true;
    current.button.setAttribute('aria-expanded', 'false');
  }
  current = item;
  if (item) {
    item.panel.hidden = false;
    item.button.setAttribute('aria-expanded', 'true');
  }
}

function toggleMobile(open) {
  expand(null);
  nav.classList.toggle('open', open);
  menu.setAttribute('aria-expanded', String(open));
}
menu.onclick = () => toggleMobile(!nav.classList.contains('open'));
mobile.addEventListener('change', () => toggleMobile(false));
document.addEventListener('click', event => {
  if (!nav.contains(event.target) && !menu.contains(event.target)) toggleMobile(false);
});
document.addEventListener('keydown', event => {
  if (event.key !== 'Escape') return;
  if (current) {
    current.button.focus();
    expand(null);
  } else if (nav.classList.contains('open')) {
    toggleMobile(false);
    menu.focus();
  }
});
nav.addEventListener('focusout', event => {
  if (!nav.contains(event.relatedTarget) && !mobile.matches) expand(null);
});
nav.firstElementChild.onpointerenter = () => { if (!mobile.matches) expand(null); };

// Display order only. All labels, IDs and relationships come from MySQL.
function ordered(nodes, names) {
  const rank = node => names.indexOf(node.name) < 0 ? names.length : names.indexOf(node.name);
  return [...nodes].sort((a, b) => rank(a) - rank(b));
}

function department(root) {
  const row = element('div', null, 'department');
  const anchor = categoryLink(root);
  row.append(anchor);
  if (!root.children.length) return row;
  const button = element('button');
  const panel = element('div', null, 'mega');
  const columns = element('div', null, 'columns wrap');
  panel.id = 'department-' + root.id;
  panel.hidden = true;
  button.setAttribute('aria-label', label(root) + ' subcategories');
  button.setAttribute('aria-controls', panel.id);
  button.setAttribute('aria-expanded', 'false');
  const grouped = root.children.some(child => child.children.length);
  // Only departments with a third level need a multi-column menu.
  if (!grouped) row.classList.add('compact');
  const children = grouped ? ordered(root.children, ['Face', 'Cheeks', 'Eyes', 'Lips']) : root.children;
  for (const child of children) {
    const column = element('div');
    const heading = categoryLink(child);
    if (grouped) heading.className = 'group-title';
    column.append(heading, ...child.children.map(categoryLink));
    columns.append(column);
  }
  panel.append(columns);
  row.append(button, panel);
  const item = { row, button, panel };
  button.onclick = () => expand(current === item ? null : item);
  row.onpointerenter = event => {
    if (!mobile.matches && event.pointerType === 'mouse') expand(item);
  };
  row.onpointerleave = () => {
    if (!mobile.matches && !panel.contains(document.activeElement)) {
      timer = setTimeout(() => { if (current === item) expand(null); }, 180);
    }
  };
  row.onfocusin = () => { if (current && current !== item) expand(null); };
  row.onkeydown = event => {
    if (event.key === 'ArrowDown' && !panel.contains(event.target)) {
      event.preventDefault();
      expand(item);
      panel.querySelector('a').focus();
    }
  };
  return row;
}

export const tree = request('/api/categories').then(({ categories }) => {
  if (!categories.length) throw new Error('Missing categories');
  const roots = ordered(categories, ['Makeup', 'Skincare', 'Haircare', 'Fragrance', 'Tools & Brushes']);
  nav.append(...roots.map(department));

  // Retain homepage sample filters as a fallback if the API is offline.
  for (const tile of document.querySelectorAll('#categories [data-filter]')) {
    const root = roots.find(node => node.name === (tile.dataset.filter === 'Tools' ? 'Tools & Brushes' : tile.dataset.filter));
    if (root) tile.onclick = () => location.assign(categoryLink(root).href);
  }
  return roots;
}).catch(() => {
  const retry = element('button', 'Reload categories');
  retry.onclick = () => location.reload();
  nav.append(retry);
  return null;
});
