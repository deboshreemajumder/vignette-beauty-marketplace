const fs = require('node:fs/promises');
const path = require('node:path');
const { createHash } = require('node:crypto');
const sharp = require('sharp');

const root = path.resolve(__dirname, '..');
const photos = path.join(root, 'vignette product photographs');
const output = path.join(root, 'dist');
const gallery = path.join(output, 'assets/images/phase8');

function placeholder(label, height = 720) {
  return Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" width="720" height="${height}">
    <rect width="100%" height="100%" fill="#faf8fc"/>
    <text x="50%" y="50%" text-anchor="middle" font-family="serif" font-size="36" fill="#302239">Demo / ${label}</text>
  </svg>`);
}

async function build() {
  await fs.rm(output, { recursive: true, force: true });
  await fs.cp(path.join(root, 'frontend'), output, { recursive: true });
  const images = path.join(output, 'assets/images');
  await fs.mkdir(images, { recursive: true });
  // The public SQL fixture uses numbered SVGs. Keep any supplied assets.
  for (let n = 1; n <= 240; n++) {
    const target = path.join(images, `demo-${n}.svg`);
    if (!require('node:fs').existsSync(target)) await fs.writeFile(target, placeholder(n));
  }
  for (const name of ['campaign_reference.png', 'makeup.jpg', 'skincare.jpg', 'fragrance.jpg',
    'tools.jpg', 'edit.jpg', 'blush.jpg', 'milk.jpg', 'lipstick.jpg', 'tint.jpg']) {
    const target = path.join(images, name);
    if (require('node:fs').existsSync(target)) continue;
    const label = path.parse(name).name.replace('_', ' ');
    await sharp(placeholder(label, name.endsWith('.png') ? 960 : 720)).toFile(target);
  }
  if (!require('node:fs').existsSync(photos)) {
    console.log('Built portfolio with demo gallery.');
    return;
  }
  const entries = await fs.readdir(photos, { recursive: true, withFileTypes: true });
  const files = entries.filter(entry =>
    entry.isFile() && /\.(avif|jpe?g|png|webp)$/i.test(entry.name));
  if (!files.length) throw new Error('No product photographs found');

  await fs.mkdir(gallery, { recursive: true });

  const generated = new Set();
  for (const file of files) {
    const original = await fs.readFile(path.join(file.parentPath, file.name));
    // product_images.image_url uses the first 20 hex characters of the original hash.
    const id = createHash('sha256').update(original).digest('hex').slice(0, 20);
    if (generated.has(id)) continue;
    await sharp(original).autoOrient()
      .resize(1800, 1800, { fit: 'inside', withoutEnlargement: true })
      .webp({ quality: 94 })
      .toFile(path.join(gallery, id + '.webp'));
    generated.add(id);
  }
  console.log(`Built ${generated.size} unique WebP images from ${files.length} photos.`);
}

build().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
