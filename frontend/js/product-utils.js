export const money = new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', minimumFractionDigits: 0 });

// Keep the complete landscape photo visible and its attribution next to each use.
export function creditPhoto(image, url, container) {
  if (url !== '/assets/images/products/030-ysl-beauty-black-opium-eau-de-parfum.jpg') return;
  image.style.objectFit = 'contain';
  const credit = document.createElement('small');
  credit.className = 'photo-credit';
  const source = document.createElement('a');
  source.href = 'https://www.flickr.com/photos/84891494@N02/24876412474';
  source.textContent = 'My parfum · K.B.L. Luccia-1.000 pic';
  const license = document.createElement('a');
  license.href = 'https://creativecommons.org/licenses/by/2.0/';
  license.textContent = 'CC BY 2.0';
  credit.append(source, ' · ', license);
  container.append(credit);
  image.addEventListener('error', () => credit.remove(), { once: true });
}

export function findPath(nodes, id) {
  for (const node of nodes) {
    if (String(node.id) === id) return [node];
    const rest = findPath(node.children, id);
    if (rest) return [node, ...rest];
  }
}

