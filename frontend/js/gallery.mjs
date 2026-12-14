// Preserve the API's sort order within each group. Never borrow another shade.
export function galleryImages(images, variantId) {
  const own = [], shared = [];
  for (const image of images) {
    if (!image.url.startsWith('/assets/images/')) continue;
    if (image.variantId == null) shared.push(image);
    else if (image.variantId === variantId) own.push(image);
  }
  // The original shared ILIA bottle explicitly shows SPF 40.
  const differentLabel = own.some(image => image.altText?.includes('SPF 30 packaging'));
  const seen = new Set();
  return own.concat(shared).filter(({ url }) => {
    if (differentLabel && url === '/assets/images/tint.jpg') return false;
    if (seen.has(url)) return false;
    seen.add(url);
    return true;
  });
}
