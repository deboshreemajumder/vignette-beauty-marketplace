-- Vignette demo catalog. Prices in INR, inventory and shade hex codes
-- are illustrative demo data. Swatches are approximate.
-- Run in one session after schema.sql. Stop on error and issue ROLLBACK
-- before retrying. Review counts and manually COMMIT in the same session.
USE vignette;
SET NAMES utf8mb4;
START TRANSACTION;

-- 1. Insert parents first. A duplicate name keeps the existing row unchanged.
INSERT INTO brands (name) VALUES
    ('Rare Beauty'),
    ('Charlotte Tilbury'),
    ('ILIA'),
    ('Dior'),
    ('Estée Lauder'),
    ('Fenty Beauty'),
    ('NARS'),
    ('Bobbi Brown'),
    ('MAC'),
    ('YSL Beauty'),
    ('rhode'),
    ('Clinique'),
    ('Lancôme'),
    ('Maison Rose'),
    ('Kérastase'),
    ('Olaplex'),
    ('Moroccanoil'),
    ('Jo Malone London'),
    ('Beautyblender'),
    ('Atelier Lumière')
ON DUPLICATE KEY UPDATE brand_id = brand_id;

-- 2. Create parents before children. The null-safe equality operator <=>
-- matches two NULLs for roots. Every lookup includes its parent.
INSERT INTO categories (parent_category_id, name) VALUES
    (NULL, 'Makeup'),
    (NULL, 'Skincare'),
    (NULL, 'Haircare'),
    (NULL, 'Fragrance'),
    (NULL, 'Tools & Brushes')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_makeup = (SELECT category_id FROM categories WHERE parent_category_id <=> NULL AND name = 'Makeup');
SET @cat_skincare = (SELECT category_id FROM categories WHERE parent_category_id <=> NULL AND name = 'Skincare');
SET @cat_haircare = (SELECT category_id FROM categories WHERE parent_category_id <=> NULL AND name = 'Haircare');
SET @cat_fragrance = (SELECT category_id FROM categories WHERE parent_category_id <=> NULL AND name = 'Fragrance');
SET @cat_tools_brushes = (SELECT category_id FROM categories WHERE parent_category_id <=> NULL AND name = 'Tools & Brushes');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_makeup, 'Face'),
    (@cat_makeup, 'Cheeks'),
    (@cat_makeup, 'Eyes'),
    (@cat_makeup, 'Lips')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_face = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_makeup AND name = 'Face');
SET @cat_cheeks = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_makeup AND name = 'Cheeks');
SET @cat_eyes = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_makeup AND name = 'Eyes');
SET @cat_lips = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_makeup AND name = 'Lips');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_face, 'Foundation'),
    (@cat_face, 'Concealer'),
    (@cat_face, 'Loose Powder'),
    (@cat_face, 'Pressed Powder'),
    (@cat_face, 'Powder Foundation'),
    (@cat_face, 'Blush'),
    (@cat_face, 'Primer'),
    (@cat_face, 'Setting Spray')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_foundation = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Foundation');
SET @cat_concealer = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Concealer');
SET @cat_loose_powder = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Loose Powder');
SET @cat_pressed_powder = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Pressed Powder');
SET @cat_powder_foundation = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Powder Foundation');
SET @cat_blush = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Blush');
SET @cat_primer = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Primer');
SET @cat_setting_spray = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_face AND name = 'Setting Spray');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_cheeks, 'Bronzer'),
    (@cat_cheeks, 'Contour'),
    (@cat_cheeks, 'Blush'),
    (@cat_cheeks, 'Highlighter')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_bronzer = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_cheeks AND name = 'Bronzer');
SET @cat_contour = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_cheeks AND name = 'Contour');
SET @cat_cheeks_blush = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_cheeks AND name = 'Blush');
SET @cat_highlighter = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_cheeks AND name = 'Highlighter');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_eyes, 'Eyeshadow'),
    (@cat_eyes, 'Eyebrows'),
    (@cat_eyes, 'Mascara'),
    (@cat_eyes, 'Eyeliner'),
    (@cat_eyes, 'False Lashes'),
    (@cat_eyes, 'Contact Lenses')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_eyeshadow = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_eyes AND name = 'Eyeshadow');
SET @cat_eyebrows = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_eyes AND name = 'Eyebrows');
SET @cat_mascara = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_eyes AND name = 'Mascara');
SET @cat_eyeliner = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_eyes AND name = 'Eyeliner');
SET @cat_false_lashes = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_eyes AND name = 'False Lashes');
SET @cat_contact_lenses = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_eyes AND name = 'Contact Lenses');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_lips, 'Lip Liner'),
    (@cat_lips, 'Liquid Lipstick'),
    (@cat_lips, 'Bullet Lipstick'),
    (@cat_lips, 'Lip Gloss'),
    (@cat_lips, 'Lip Oil'),
    (@cat_lips, 'Lip Tint')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_lip_liner = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_lips AND name = 'Lip Liner');
SET @cat_liquid_lipstick = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_lips AND name = 'Liquid Lipstick');
SET @cat_bullet_lipstick = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_lips AND name = 'Bullet Lipstick');
SET @cat_lip_gloss = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_lips AND name = 'Lip Gloss');
SET @cat_lip_oil = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_lips AND name = 'Lip Oil');
SET @cat_lip_tint = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_lips AND name = 'Lip Tint');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_skincare, 'Cleanser'),
    (@cat_skincare, 'Toner'),
    (@cat_skincare, 'Essence'),
    (@cat_skincare, 'Serum'),
    (@cat_skincare, 'Moisturizer'),
    (@cat_skincare, 'Sunscreen')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_cleanser = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_skincare AND name = 'Cleanser');
SET @cat_toner = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_skincare AND name = 'Toner');
SET @cat_essence = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_skincare AND name = 'Essence');
SET @cat_serum = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_skincare AND name = 'Serum');
SET @cat_moisturizer = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_skincare AND name = 'Moisturizer');
SET @cat_sunscreen = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_skincare AND name = 'Sunscreen');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_haircare, 'Shampoo'),
    (@cat_haircare, 'Conditioner'),
    (@cat_haircare, 'Serums & Masks'),
    (@cat_haircare, 'Hair Oils'),
    (@cat_haircare, 'Styling Products'),
    (@cat_haircare, 'Heat Protectants')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_shampoo = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_haircare AND name = 'Shampoo');
SET @cat_conditioner = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_haircare AND name = 'Conditioner');
SET @cat_serums_masks = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_haircare AND name = 'Serums & Masks');
SET @cat_hair_oils = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_haircare AND name = 'Hair Oils');
SET @cat_styling_products = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_haircare AND name = 'Styling Products');
SET @cat_heat_protectants = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_haircare AND name = 'Heat Protectants');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_fragrance, 'Women''s Fragrance'),
    (@cat_fragrance, 'Men''s Fragrance'),
    (@cat_fragrance, 'Unisex Fragrance')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_womens_fragrance = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_fragrance AND name = 'Women''s Fragrance');
SET @cat_mens_fragrance = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_fragrance AND name = 'Men''s Fragrance');
SET @cat_unisex_fragrance = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_fragrance AND name = 'Unisex Fragrance');

INSERT INTO categories (parent_category_id, name) VALUES
    (@cat_tools_brushes, 'Tools'),
    (@cat_tools_brushes, 'Brushes')
ON DUPLICATE KEY UPDATE category_id = category_id;

SET @cat_tools = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_tools_brushes AND name = 'Tools');
SET @cat_brushes = (SELECT category_id FROM categories WHERE parent_category_id <=> @cat_tools_brushes AND name = 'Brushes');

-- 3. Match existing products by brand and name. Run one seed at a time.
-- New products start in the department. Triggers keep that link when
-- the primary changes to the leaf. Keep other existing memberships too.
-- Intermediate groups are reached through the category tree.
-- Reuse the oldest ID if pre-existing duplicates need separate review.
-- A duplicate SKU or option leaves the current price and inventory intact.
-- Use only image paths already mapped by the homepage.

-- 1. Makeup | Rare Beauty | Soft Pinch Liquid Blush
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Rare Beauty');
SET @product_name = 'Soft Pinch Liquid Blush';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A lightweight liquid blush that blends from a sheer flush to a bold cheek colour.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_blush
WHERE product_id = @product_id AND category_id <> @cat_blush;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_blush), (@product_id, @cat_cheeks_blush)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'RB-BL-01', 'Hope', '#D48681', '7.5 ml', 2900.00, 8),
    (@product_id, 'RB-BL-02', 'Joy', '#EF815D', '7.5 ml', 2900.00, 21),
    (@product_id, 'RB-BL-03', 'Happy', '#EA7090', '7.5 ml', 2900.00, 34),
    (@product_id, 'RB-BL-04', 'Love', '#A54736', '7.5 ml', 2900.00, 8),
    (@product_id, 'RB-BL-05', 'Faith', '#853551', '7.5 ml', 2900.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

SET @image_url = '/assets/images/blush.jpg';
INSERT INTO product_images (product_id, image_url, alt_text, sort_order)
SELECT @product_id, @image_url, @product_name, 0
FROM products AS p
LEFT JOIN product_images AS im ON im.product_id = p.product_id AND im.image_url = @image_url
WHERE p.product_id = @product_id AND im.image_id IS NULL;

-- 2. Makeup | Charlotte Tilbury | Matte Revolution Lipstick
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Charlotte Tilbury');
SET @product_name = 'Matte Revolution Lipstick';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A soft matte bullet lipstick with a square tip for defining the lip line.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_bullet_lipstick
WHERE product_id = @product_id AND category_id <> @cat_bullet_lipstick;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_bullet_lipstick)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CT-MR-01', 'Pillow Talk', '#BE7872', '3.5 g', 3650.00, 34),
    (@product_id, 'CT-MR-02', 'Walk of No Shame', '#9A454C', '3.5 g', 3650.00, 8),
    (@product_id, 'CT-MR-03', 'Very Victoria', '#A26C5D', '3.5 g', 3650.00, 21),
    (@product_id, 'CT-MR-04', 'Red Carpet Red', '#AB1026', '3.5 g', 3650.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

SET @image_url = '/assets/images/lipstick.jpg';
INSERT INTO product_images (product_id, image_url, alt_text, sort_order)
SELECT @product_id, @image_url, @product_name, 0
FROM products AS p
LEFT JOIN product_images AS im ON im.product_id = p.product_id AND im.image_url = @image_url
WHERE p.product_id = @product_id AND im.image_id IS NULL;

-- 3. Makeup | ILIA | Super Serum Skin Tint
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'ILIA');
SET @product_name = 'Super Serum Skin Tint';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fluid skin tint with sheer coverage and a dewy finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_foundation
WHERE product_id = @product_id AND category_id <> @cat_foundation;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_foundation)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'IL-ST-01', 'Balos', '#F2CEAE', '30 ml', 4600.00, 8),
    (@product_id, 'IL-ST-02', 'Formosa', '#E7BE9B', '30 ml', 4600.00, 21),
    (@product_id, 'IL-ST-03', 'Diaz', '#C78D63', '30 ml', 4600.00, 34),
    (@product_id, 'IL-ST-04', 'Porto Ferro', '#AA6C46', '30 ml', 4600.00, 8),
    (@product_id, 'IL-ST-05', 'Makao', '#71442F', '30 ml', 4600.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

SET @image_url = '/assets/images/tint.jpg';
INSERT INTO product_images (product_id, image_url, alt_text, sort_order)
SELECT @product_id, @image_url, @product_name, 0
FROM products AS p
LEFT JOIN product_images AS im ON im.product_id = p.product_id AND im.image_url = @image_url
WHERE p.product_id = @product_id AND im.image_id IS NULL;

-- 4. Makeup | Dior | Dior Forever Foundation
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Dior Forever Foundation';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A liquid foundation that builds to an even, soft matte finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_foundation
WHERE product_id = @product_id AND category_id <> @cat_foundation;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_foundation)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-FF-01', '1N', '#F2D1B5', '30 ml', 5900.00, 34),
    (@product_id, 'DI-FF-02', '2W', '#E5B48A', '30 ml', 5900.00, 8),
    (@product_id, 'DI-FF-03', '3N', '#CA936B', '30 ml', 5900.00, 21),
    (@product_id, 'DI-FF-04', '4W', '#B47547', '30 ml', 5900.00, 34),
    (@product_id, 'DI-FF-05', '5N', '#905B40', '30 ml', 5900.00, 8),
    (@product_id, 'DI-FF-06', '7N', '#593529', '30 ml', 5900.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 5. Makeup | Estée Lauder | Double Wear Stay-in-Place Makeup
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Estée Lauder');
SET @product_name = 'Double Wear Stay-in-Place Makeup';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A matte foundation with buildable coverage for a polished base.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_foundation
WHERE product_id = @product_id AND category_id <> @cat_foundation;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_foundation)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'EL-DW-01', '1N1 Ivory Nude', '#F3D5BB', '30 ml', 4900.00, 34),
    (@product_id, 'EL-DW-02', '2W2 Rattan', '#E0B383', '30 ml', 4900.00, 8),
    (@product_id, 'EL-DW-03', '3W1 Tawny', '#C78D60', '30 ml', 4900.00, 21),
    (@product_id, 'EL-DW-04', '4W1 Honey Bronze', '#AE7045', '30 ml', 4900.00, 34),
    (@product_id, 'EL-DW-05', '5W1 Bronze', '#925537', '30 ml', 4900.00, 8),
    (@product_id, 'EL-DW-06', '6W1 Sandalwood', '#673E2C', '30 ml', 4900.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 6. Makeup | Fenty Beauty | Pro Filt'r Soft Matte Longwear Foundation
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Fenty Beauty');
SET @product_name = 'Pro Filt''r Soft Matte Longwear Foundation';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A blendable liquid base with a smooth, shine-controlled finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_foundation
WHERE product_id = @product_id AND category_id <> @cat_foundation;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_foundation)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'FB-PF-01', '120', '#F6DAC2', '32 ml', 4300.00, 34),
    (@product_id, 'FB-PF-02', '210', '#E9B88E', '32 ml', 4300.00, 8),
    (@product_id, 'FB-PF-03', '290', '#CA956C', '32 ml', 4300.00, 21),
    (@product_id, 'FB-PF-04', '330', '#AD714B', '32 ml', 4300.00, 34),
    (@product_id, 'FB-PF-05', '420', '#834C32', '32 ml', 4300.00, 8),
    (@product_id, 'FB-PF-06', '490', '#472820', '32 ml', 4300.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 7. Makeup | NARS | Radiant Creamy Concealer
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'NARS');
SET @product_name = 'Radiant Creamy Concealer';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A creamy concealer for brightening under the eyes and spot coverage.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_concealer
WHERE product_id = @product_id AND category_id <> @cat_concealer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_concealer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'NA-RC-01', 'Vanilla', '#F4D5BF', '6 ml', 3200.00, 34),
    (@product_id, 'NA-RC-02', 'Custard', '#E6BE96', '6 ml', 3200.00, 8),
    (@product_id, 'NA-RC-03', 'Ginger', '#D29B72', '6 ml', 3200.00, 21),
    (@product_id, 'NA-RC-04', 'Caramel', '#B57751', '6 ml', 3200.00, 34),
    (@product_id, 'NA-RC-05', 'Amande', '#865136', '6 ml', 3200.00, 8),
    (@product_id, 'NA-RC-06', 'Cacao', '#583523', '6 ml', 3200.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 8. Makeup | Dior | Dior Forever Skin Correct
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Dior Forever Skin Correct';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A creamy full-coverage concealer with a natural finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_concealer
WHERE product_id = @product_id AND category_id <> @cat_concealer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_concealer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-SC-01', '1N', '#F2D1B5', '11 ml', 4100.00, 34),
    (@product_id, 'DI-SC-02', '2W', '#E5B48A', '11 ml', 4100.00, 8),
    (@product_id, 'DI-SC-03', '3N', '#CA936B', '11 ml', 4100.00, 21),
    (@product_id, 'DI-SC-04', '4W', '#B47547', '11 ml', 4100.00, 34),
    (@product_id, 'DI-SC-05', '5N', '#905B40', '11 ml', 4100.00, 8),
    (@product_id, 'DI-SC-06', '7N', '#593529', '11 ml', 4100.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 9. Makeup | NARS | Blush
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'NARS');
SET @product_name = 'Blush';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A pressed powder blush for layering colour across the cheeks.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_blush
WHERE product_id = @product_id AND category_id <> @cat_blush;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_blush), (@product_id, @cat_cheeks_blush)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'NA-BL-01', 'Orgasm', '#EF9085', '4.8 g', 3600.00, 34),
    (@product_id, 'NA-BL-02', 'Dolce Vita', '#AD5860', '4.8 g', 3600.00, 8),
    (@product_id, 'NA-BL-03', 'Taj Mahal', '#D46627', '4.8 g', 3600.00, 21),
    (@product_id, 'NA-BL-04', 'Exhibit A', '#D43A28', '4.8 g', 3600.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 10. Makeup | Bobbi Brown | Crushed Lip Color
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Bobbi Brown');
SET @product_name = 'Crushed Lip Color';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A balm-like lipstick that leaves a soft, blotted stain.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_bullet_lipstick
WHERE product_id = @product_id AND category_id <> @cat_bullet_lipstick;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_bullet_lipstick)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'BB-CL-01', 'Babe', '#CA7377', '3.4 g', 3200.00, 8),
    (@product_id, 'BB-CL-02', 'Ruby', '#963443', '3.4 g', 3200.00, 21),
    (@product_id, 'BB-CL-03', 'Cranberry', '#9B4050', '3.4 g', 3200.00, 34),
    (@product_id, 'BB-CL-04', 'Blackberry', '#663343', '3.4 g', 3200.00, 8)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 11. Makeup | MAC | M·A·Cximal Silky Matte Lipstick
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'MAC');
SET @product_name = 'M·A·Cximal Silky Matte Lipstick';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A richly pigmented lipstick with a silky matte finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_bullet_lipstick
WHERE product_id = @product_id AND category_id <> @cat_bullet_lipstick;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_bullet_lipstick)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MA-SM-01', 'Ruby Woo', '#BA1027', '3.5 g', 2550.00, 21),
    (@product_id, 'MA-SM-02', 'Mehr', '#A45A68', '3.5 g', 2550.00, 34),
    (@product_id, 'MA-SM-03', 'Velvet Teddy', '#B37864', '3.5 g', 2550.00, 8),
    (@product_id, 'MA-SM-04', 'Whirl', '#885049', '3.5 g', 2550.00, 21),
    (@product_id, 'MA-SM-05', 'Diva', '#691D32', '3.5 g', 2550.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 12. Makeup | YSL Beauty | Rouge Pur Couture
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'YSL Beauty');
SET @product_name = 'Rouge Pur Couture';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A satin lipstick with rich colour and a luminous sheen.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_bullet_lipstick
WHERE product_id = @product_id AND category_id <> @cat_bullet_lipstick;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_bullet_lipstick)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'YS-RP-01', 'Rouge Muse', '#BE1425', '3.8 g', 4200.00, 8),
    (@product_id, 'YS-RP-02', 'Nude Muse', '#B57467', '3.8 g', 4200.00, 21),
    (@product_id, 'YS-RP-03', 'Pink Muse', '#D45578', '3.8 g', 4200.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 13. Makeup | Charlotte Tilbury | Hollywood Flawless Filter
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Charlotte Tilbury');
SET @product_name = 'Hollywood Flawless Filter';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A luminous complexion booster to wear alone or beneath foundation.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_highlighter
WHERE product_id = @product_id AND category_id <> @cat_highlighter;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_highlighter)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CT-HF-01', '1 Fair', '#F4D9BD', '30 ml', 4900.00, 8),
    (@product_id, 'CT-HF-02', '3 Light Medium', '#E2B890', '30 ml', 4900.00, 21),
    (@product_id, 'CT-HF-03', '4 Medium', '#D19C72', '30 ml', 4900.00, 34),
    (@product_id, 'CT-HF-04', '6 Tan', '#A56B48', '30 ml', 4900.00, 8),
    (@product_id, 'CT-HF-05', '8 Deep', '#663D2C', '30 ml', 4900.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 14. Makeup | Rare Beauty | Stay Vulnerable Melting Blush
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Rare Beauty');
SET @product_name = 'Stay Vulnerable Melting Blush';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A cream blush that melts into a translucent wash of colour.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_blush
WHERE product_id = @product_id AND category_id <> @cat_blush;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_blush), (@product_id, @cat_cheeks_blush)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'RB-MB-01', 'Nearly Neutral', '#B76A60', '5 g', 2850.00, 34),
    (@product_id, 'RB-MB-02', 'Nearly Mauve', '#AC596D', '5 g', 2850.00, 8),
    (@product_id, 'RB-MB-03', 'Nearly Berry', '#893550', '5 g', 2850.00, 21),
    (@product_id, 'RB-MB-04', 'Nearly Apricot', '#E88059', '5 g', 2850.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 15. Makeup | Fenty Beauty | Gloss Bomb Universal Lip Luminizer
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Fenty Beauty');
SET @product_name = 'Gloss Bomb Universal Lip Luminizer';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A high-shine lip gloss with a sheer tint and fine shimmer.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_lip_gloss
WHERE product_id = @product_id AND category_id <> @cat_lip_gloss;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_lip_gloss)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'FB-GB-01', 'Fenty Glow', '#B87362', '9 ml', 2400.00, 8),
    (@product_id, 'FB-GB-02', 'Fu$$y', '#DD979F', '9 ml', 2400.00, 21),
    (@product_id, 'FB-GB-03', 'Hot Chocolit', '#77483D', '9 ml', 2400.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 16. Skincare | rhode | Glazing Milk
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'rhode');
SET @product_name = 'Glazing Milk';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A milky essence to pat into the skin before serum or moisturiser.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_essence
WHERE product_id = @product_id AND category_id <> @cat_essence;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_essence)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'RH-GM-65', '', NULL, '65 ml', 2200.00, 8),
    (@product_id, 'RH-GM-140', '', NULL, '140 ml', 3500.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

SET @image_url = '/assets/images/milk.jpg';
INSERT INTO product_images (product_id, image_url, alt_text, sort_order)
SELECT @product_id, @image_url, @product_name, 0
FROM products AS p
LEFT JOIN product_images AS im ON im.product_id = p.product_id AND im.image_url = @image_url
WHERE p.product_id = @product_id AND im.image_id IS NULL;

-- 17. Skincare | Clinique | Moisture Surge 100H Auto-Replenishing Hydrator
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Clinique');
SET @product_name = 'Moisture Surge 100H Auto-Replenishing Hydrator';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A lightweight gel cream that leaves skin feeling fresh and hydrated.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_moisturizer
WHERE product_id = @product_id AND category_id <> @cat_moisturizer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_moisturizer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CL-MS-15', '', NULL, '15 ml', 1150.00, 34),
    (@product_id, 'CL-MS-30', '', NULL, '30 ml', 2350.00, 8),
    (@product_id, 'CL-MS-50', '', NULL, '50 ml', 3650.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 18. Skincare | Estée Lauder | Advanced Night Repair
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Estée Lauder');
SET @product_name = 'Advanced Night Repair';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A silky evening serum to layer under night cream.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_serum
WHERE product_id = @product_id AND category_id <> @cat_serum;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_serum)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'EL-AN-20', '', NULL, '20 ml', 4200.00, 34),
    (@product_id, 'EL-AN-30', '', NULL, '30 ml', 6200.00, 8),
    (@product_id, 'EL-AN-50', '', NULL, '50 ml', 9200.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 19. Skincare | Lancôme | Advanced Génifique Serum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Lancôme');
SET @product_name = 'Advanced Génifique Serum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fast-absorbing facial serum with a light, smooth texture.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_serum
WHERE product_id = @product_id AND category_id <> @cat_serum;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_serum)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'LA-AG-30', '', NULL, '30 ml', 6800.00, 34),
    (@product_id, 'LA-AG-50', '', NULL, '50 ml', 9600.00, 8)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 20. Skincare | Charlotte Tilbury | Charlotte's Magic Cream
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Charlotte Tilbury');
SET @product_name = 'Charlotte''s Magic Cream';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A rich moisturising cream that creates a smooth base for makeup.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_moisturizer
WHERE product_id = @product_id AND category_id <> @cat_moisturizer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_moisturizer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CT-MC-15', '', NULL, '15 ml', 2900.00, 21),
    (@product_id, 'CT-MC-30', '', NULL, '30 ml', 5700.00, 34),
    (@product_id, 'CT-MC-50', '', NULL, '50 ml', 8900.00, 8)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 21. Skincare | Clinique | Take The Day Off Cleansing Balm
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Clinique');
SET @product_name = 'Take The Day Off Cleansing Balm';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A solid balm that turns into an oil to lift makeup before rinsing.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_cleanser
WHERE product_id = @product_id AND category_id <> @cat_cleanser;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_cleanser)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CL-TD-30', '', NULL, '30 ml', 1250.00, 21),
    (@product_id, 'CL-TD-125', '', NULL, '125 ml', 3650.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 22. Skincare | Bobbi Brown | Vitamin Enriched Face Base
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Bobbi Brown');
SET @product_name = 'Vitamin Enriched Face Base';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A creamy moisturiser and primer with a soft citrus scent.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_moisturizer
WHERE product_id = @product_id AND category_id <> @cat_moisturizer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_moisturizer), (@product_id, @cat_makeup), (@product_id, @cat_primer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'BB-FB-15', '', NULL, '15 ml', 2300.00, 8),
    (@product_id, 'BB-FB-50', '', NULL, '50 ml', 6100.00, 21)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 23. Skincare | Dior | Capture Totale Le Sérum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Capture Totale Le Sérum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A lightly textured facial serum for a supple finish under moisturiser.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_serum
WHERE product_id = @product_id AND category_id <> @cat_serum;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_serum)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-CT-30', '', NULL, '30 ml', 9900.00, 34),
    (@product_id, 'DI-CT-50', '', NULL, '50 ml', 14500.00, 8)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 24. Skincare | Lancôme | Tonique Confort
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Lancôme');
SET @product_name = 'Tonique Confort';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A milky toner for a comforting step after cleansing.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_toner
WHERE product_id = @product_id AND category_id <> @cat_toner;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_toner)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'LA-TC-200', '', NULL, '200 ml', 3500.00, 21),
    (@product_id, 'LA-TC-400', '', NULL, '400 ml', 5500.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 25. Fragrance | Maison Rose | Rose Eau de Parfum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Maison Rose');
SET @product_name = 'Rose Eau de Parfum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A rose floral fragrance with a soft musk dry-down.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_womens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_womens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_womens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MR-RO-30', '', NULL, '30 ml', 4200.00, 8),
    (@product_id, 'MR-RO-50', '', NULL, '50 ml', 6200.00, 21),
    (@product_id, 'MR-RO-100', '', NULL, '100 ml', 9400.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

SET @image_url = '/assets/images/fragrance.jpg';
INSERT INTO product_images (product_id, image_url, alt_text, sort_order)
SELECT @product_id, @image_url, @product_name, 0
FROM products AS p
LEFT JOIN product_images AS im ON im.product_id = p.product_id AND im.image_url = @image_url
WHERE p.product_id = @product_id AND im.image_id IS NULL;

-- 26. Fragrance | Dior | J'adore Eau de Parfum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'J''adore Eau de Parfum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A radiant floral bouquet of jasmine, rose and ylang-ylang.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_womens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_womens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_womens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-JA-30', '', NULL, '30 ml', 7500.00, 8),
    (@product_id, 'DI-JA-50', '', NULL, '50 ml', 10900.00, 21),
    (@product_id, 'DI-JA-100', '', NULL, '100 ml', 15700.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 27. Fragrance | YSL Beauty | Libre Eau de Parfum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'YSL Beauty');
SET @product_name = 'Libre Eau de Parfum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A floral fragrance pairing aromatic lavender with orange blossom and vanilla.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_womens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_womens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_womens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'YS-LI-30', '', NULL, '30 ml', 6600.00, 8),
    (@product_id, 'YS-LI-50', '', NULL, '50 ml', 9500.00, 21),
    (@product_id, 'YS-LI-90', '', NULL, '90 ml', 13400.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 28. Fragrance | Lancôme | La Vie Est Belle Eau de Parfum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Lancôme');
SET @product_name = 'La Vie Est Belle Eau de Parfum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A sweet iris fragrance with notes of praline and patchouli.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_womens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_womens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_womens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'LA-LV-30', '', NULL, '30 ml', 6200.00, 8),
    (@product_id, 'LA-LV-50', '', NULL, '50 ml', 8900.00, 21),
    (@product_id, 'LA-LV-100', '', NULL, '100 ml', 12900.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 29. Fragrance | Clinique | Happy Perfume Spray
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Clinique');
SET @product_name = 'Happy Perfume Spray';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A bright citrus scent with a light floral heart.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_womens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_womens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_womens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CL-HA-30', '', NULL, '30 ml', 3800.00, 8),
    (@product_id, 'CL-HA-50', '', NULL, '50 ml', 5400.00, 21),
    (@product_id, 'CL-HA-100', '', NULL, '100 ml', 7600.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 30. Fragrance | YSL Beauty | Black Opium Eau de Parfum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'YSL Beauty');
SET @product_name = 'Black Opium Eau de Parfum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A warm gourmand fragrance with coffee, vanilla and white flowers.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_womens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_womens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_womens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'YS-BO-30', '', NULL, '30 ml', 6600.00, 8),
    (@product_id, 'YS-BO-50', '', NULL, '50 ml', 9500.00, 21),
    (@product_id, 'YS-BO-90', '', NULL, '90 ml', 13400.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 31. Makeup | Dior | Forever Cushion Powder
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Forever Cushion Powder';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fine loose powder for a softly set base.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_loose_powder
WHERE product_id = @product_id AND category_id <> @cat_loose_powder;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_loose_powder)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-CP-01', 'Light', '#F2D9C0', '10 g', 5300.00, 8),
    (@product_id, 'DI-CP-02', 'Medium', '#C89972', '10 g', 5300.00, 15),
    (@product_id, 'DI-CP-03', 'Deep', '#805339', '10 g', 5300.00, 22)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 32. Makeup | Charlotte Tilbury | Airbrush Flawless Finish
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Charlotte Tilbury');
SET @product_name = 'Airbrush Flawless Finish';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A compact finishing powder for touch-ups.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_pressed_powder
WHERE product_id = @product_id AND category_id <> @cat_pressed_powder;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_pressed_powder)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CT-AF-01', 'Fair', '#F4DBBF', '8 g', 4800.00, 29),
    (@product_id, 'CT-AF-02', 'Medium', '#D4A078', '8 g', 4800.00, 36),
    (@product_id, 'CT-AF-03', 'Tan', '#AB724D', '8 g', 4800.00, 12),
    (@product_id, 'CT-AF-04', 'Deep', '#71452D', '8 g', 4800.00, 19)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 33. Makeup | MAC | Studio Fix Powder Plus Foundation
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'MAC');
SET @product_name = 'Studio Fix Powder Plus Foundation';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A buildable powder base in a travel compact.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_powder_foundation
WHERE product_id = @product_id AND category_id <> @cat_powder_foundation;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_powder_foundation)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MA-SF-01', 'NC20', '#F2CEAA', '15 g', 3900.00, 26),
    (@product_id, 'MA-SF-02', 'NC35', '#D8A476', '15 g', 3900.00, 33),
    (@product_id, 'MA-SF-03', 'NC45', '#A76F45', '15 g', 3900.00, 9),
    (@product_id, 'MA-SF-04', 'NC50', '#794730', '15 g', 3900.00, 16)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 34. Makeup | Rare Beauty | Always an Optimist Illuminating Primer
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Rare Beauty');
SET @product_name = 'Always an Optimist Illuminating Primer';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A light-reflecting primer for a luminous base.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_primer
WHERE product_id = @product_id AND category_id <> @cat_primer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_primer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'RB-IP-15', '', NULL, '15 ml', 1600.00, 23),
    (@product_id, 'RB-IP-28', '', NULL, '28 ml', 2800.00, 30)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 35. Makeup | Charlotte Tilbury | Airbrush Flawless Setting Spray
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Charlotte Tilbury');
SET @product_name = 'Airbrush Flawless Setting Spray';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fine finishing mist for the final step of makeup.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_setting_spray
WHERE product_id = @product_id AND category_id <> @cat_setting_spray;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_setting_spray)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CT-SS-34', '', NULL, '34 ml', 1800.00, 6),
    (@product_id, 'CT-SS-100', '', NULL, '100 ml', 3800.00, 13)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 36. Makeup | Fenty Beauty | Sun Stalk'r Instant Warmth Bronzer
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Fenty Beauty');
SET @product_name = 'Sun Stalk''r Instant Warmth Bronzer';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A matte bronzing powder for soft warmth.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_bronzer
WHERE product_id = @product_id AND category_id <> @cat_bronzer;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_bronzer)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'FB-SS-01', 'Shady Biz', '#D29769', '6.23 g', 3500.00, 20),
    (@product_id, 'FB-SS-02', 'Caramel Cutie', '#AA673E', '6.23 g', 3500.00, 27),
    (@product_id, 'FB-SS-03', 'Mocha Mami', '#79432D', '6.23 g', 3500.00, 34)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 37. Makeup | Fenty Beauty | Match Stix Contour Skinstick
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Fenty Beauty');
SET @product_name = 'Match Stix Contour Skinstick';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A cream stick for sculpting the cheeks and jawline.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_contour
WHERE product_id = @product_id AND category_id <> @cat_contour;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_contour)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'FB-MS-01', 'Amber', '#AD8875', '7.1 g', 3100.00, 10),
    (@product_id, 'FB-MS-02', 'Mocha', '#95664D', '7.1 g', 3100.00, 17),
    (@product_id, 'FB-MS-03', 'Espresso', '#553529', '7.1 g', 3100.00, 24)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 38. Makeup | Dior | Diorshow 5 Couleurs
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Diorshow 5 Couleurs';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A coordinated palette of five eye colours.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_eyeshadow
WHERE product_id = @product_id AND category_id <> @cat_eyeshadow;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_eyeshadow)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-5C-01', 'Nude Dress', '#BD9177', '7 g', 6800.00, 31),
    (@product_id, 'DI-5C-02', 'Soft Cashmere', '#876D62', '7 g', 6800.00, 7)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 39. Makeup | Bobbi Brown | Long-Wear Brow Pencil
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Bobbi Brown');
SET @product_name = 'Long-Wear Brow Pencil';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fine pencil for shaping and filling brows.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_eyebrows
WHERE product_id = @product_id AND category_id <> @cat_eyebrows;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_eyebrows)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'BB-BP-01', 'Blonde', '#A08564', '0.33 g', 3600.00, 14),
    (@product_id, 'BB-BP-02', 'Mahogany', '#54392B', '0.33 g', 3600.00, 21),
    (@product_id, 'BB-BP-03', 'Espresso', '#332420', '0.33 g', 3600.00, 28)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 40. Makeup | Lancôme | Lash Idôle Mascara
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Lancôme');
SET @product_name = 'Lash Idôle Mascara';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A curved brush separates lashes for a lifted look.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_mascara
WHERE product_id = @product_id AND category_id <> @cat_mascara;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_mascara)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'LA-LI-01', 'Black', '#121212', '8 ml', 3100.00, 35)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 41. Makeup | MAC | Eye Kohl
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'MAC');
SET @product_name = 'Eye Kohl';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A soft pencil for crisp lines or a smoky finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_eyeliner
WHERE product_id = @product_id AND category_id <> @cat_eyeliner;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_eyeliner)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MA-EK-01', 'Smolder', '#161517', '1.45 g', 2100.00, 11),
    (@product_id, 'MA-EK-02', 'Teddy', '#69422E', '1.45 g', 2100.00, 18)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 42. Makeup | Charlotte Tilbury | Lip Cheat
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Charlotte Tilbury');
SET @product_name = 'Lip Cheat';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A lip pencil for tracing and defining the lip contour.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_lip_liner
WHERE product_id = @product_id AND category_id <> @cat_lip_liner;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_lip_liner)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CT-LC-01', 'Pillow Talk', '#BD7872', '1.2 g', 2450.00, 25),
    (@product_id, 'CT-LC-02', 'Iconic Nude', '#AD7561', '1.2 g', 2450.00, 32),
    (@product_id, 'CT-LC-03', 'Foxy Brown', '#784536', '1.2 g', 2450.00, 8)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 43. Makeup | Rare Beauty | Lip Soufflé Matte Lip Cream
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Rare Beauty');
SET @product_name = 'Lip Soufflé Matte Lip Cream';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A whipped lip colour with a diffused matte finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_liquid_lipstick
WHERE product_id = @product_id AND category_id <> @cat_liquid_lipstick;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_liquid_lipstick)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'RB-LS-01', 'Brave', '#B95B48', '3.9 ml', 2500.00, 15),
    (@product_id, 'RB-LS-02', 'Inspire', '#BD2E29', '3.9 ml', 2500.00, 22),
    (@product_id, 'RB-LS-03', 'Transform', '#822B43', '3.9 ml', 2500.00, 29)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 44. Makeup | Dior | Dior Addict Lip Glow Oil
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Dior Addict Lip Glow Oil';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A sheer tinted oil with a glossy finish.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_lip_oil
WHERE product_id = @product_id AND category_id <> @cat_lip_oil;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_lip_oil)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-LO-01', 'Pink', '#F49CAA', '6 ml', 4100.00, 36),
    (@product_id, 'DI-LO-02', 'Cherry', '#DB364C', '6 ml', 4100.00, 12),
    (@product_id, 'DI-LO-03', 'Mahogany', '#894639', '6 ml', 4100.00, 19)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 45. Makeup | rhode | Peptide Lip Tint
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'rhode');
SET @product_name = 'Peptide Lip Tint';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A glossy balm with a wash of colour.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_makeup AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_lip_tint
WHERE product_id = @product_id AND category_id <> @cat_lip_tint;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_makeup), (@product_id, @cat_lip_tint)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'RH-PT-01', 'Toast', '#B47865', '10 ml', 2300.00, 26),
    (@product_id, 'RH-PT-02', 'Ribbon', '#ED9BA8', '10 ml', 2300.00, 33),
    (@product_id, 'RH-PT-03', 'Espresso', '#673B32', '10 ml', 2300.00, 9)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 46. Skincare | Clinique | Mineral Sunscreen Fluid for Face SPF 50
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Clinique');
SET @product_name = 'Mineral Sunscreen Fluid for Face SPF 50';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fluid mineral sunscreen for the face.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_skincare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_sunscreen
WHERE product_id = @product_id AND category_id <> @cat_sunscreen;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_skincare), (@product_id, @cat_sunscreen)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'CL-SF-30', '', NULL, '30 ml', 3200.00, 16)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 47. Haircare | Kérastase | Nutritive Bain Satin
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Kérastase');
SET @product_name = 'Nutritive Bain Satin';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A creamy shampoo for dry hair.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_shampoo
WHERE product_id = @product_id AND category_id <> @cat_shampoo;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_shampoo)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'KE-BS-250', '', NULL, '250 ml', 2600.00, 23),
    (@product_id, 'KE-BS-500', '', NULL, '500 ml', 4500.00, 30)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 48. Haircare | Olaplex | No. 4 Bond Maintenance Shampoo
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Olaplex');
SET @product_name = 'No. 4 Bond Maintenance Shampoo';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A concentrated shampoo for a gentle wash.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_shampoo
WHERE product_id = @product_id AND category_id <> @cat_shampoo;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_shampoo)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'OL-N4-100', '', NULL, '100 ml', 1450.00, 6),
    (@product_id, 'OL-N4-250', '', NULL, '250 ml', 3200.00, 13)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 49. Haircare | Olaplex | No. 5 Bond Maintenance Conditioner
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Olaplex');
SET @product_name = 'No. 5 Bond Maintenance Conditioner';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A rinse-out conditioner for smoother lengths.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_conditioner
WHERE product_id = @product_id AND category_id <> @cat_conditioner;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_conditioner)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'OL-N5-100', '', NULL, '100 ml', 1450.00, 20),
    (@product_id, 'OL-N5-250', '', NULL, '250 ml', 3200.00, 27)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 50. Haircare | Kérastase | Nutritive Masquintense
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Kérastase');
SET @product_name = 'Nutritive Masquintense';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A rich hair mask for the lengths and ends.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_serums_masks
WHERE product_id = @product_id AND category_id <> @cat_serums_masks;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_serums_masks)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'KE-MQ-75', '', NULL, '75 ml', 1800.00, 34),
    (@product_id, 'KE-MQ-200', '', NULL, '200 ml', 4200.00, 10)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 51. Haircare | Kérastase | Genesis Anti Hair-Fall Serum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Kérastase');
SET @product_name = 'Genesis Anti Hair-Fall Serum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A lightweight leave-in scalp serum.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_serums_masks
WHERE product_id = @product_id AND category_id <> @cat_serums_masks;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_serums_masks)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'KE-GS-90', '', NULL, '90 ml', 5400.00, 17)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 52. Haircare | Moroccanoil | Moroccanoil Treatment
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Moroccanoil');
SET @product_name = 'Moroccanoil Treatment';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A finishing oil for shine and softness.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_hair_oils
WHERE product_id = @product_id AND category_id <> @cat_hair_oils;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_hair_oils)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MO-TR-25', '', NULL, '25 ml', 1600.00, 24),
    (@product_id, 'MO-TR-100', '', NULL, '100 ml', 4500.00, 31)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 53. Haircare | Moroccanoil | Curl Defining Cream
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Moroccanoil');
SET @product_name = 'Curl Defining Cream';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A styling cream for shaping natural curls.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_styling_products
WHERE product_id = @product_id AND category_id <> @cat_styling_products;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_styling_products)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MO-CD-75', '', NULL, '75 ml', 1400.00, 7),
    (@product_id, 'MO-CD-250', '', NULL, '250 ml', 3200.00, 14)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 54. Haircare | Kérastase | Nutritive Nectar Thermique
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Kérastase');
SET @product_name = 'Nutritive Nectar Thermique';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A leave-in milk for blow-dry styling.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_haircare AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_heat_protectants
WHERE product_id = @product_id AND category_id <> @cat_heat_protectants;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_haircare), (@product_id, @cat_heat_protectants)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'KE-NT-50', '', NULL, '50 ml', 1300.00, 21),
    (@product_id, 'KE-NT-150', '', NULL, '150 ml', 3300.00, 28)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 55. Fragrance | Dior | Sauvage Eau de Toilette
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Dior');
SET @product_name = 'Sauvage Eau de Toilette';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A fresh blend of bergamot and pepper with a woody base.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_mens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_mens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_mens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'DI-SA-60', '', NULL, '60 ml', 8700.00, 35),
    (@product_id, 'DI-SA-100', '', NULL, '100 ml', 11900.00, 11)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 56. Fragrance | YSL Beauty | Y Eau de Parfum
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'YSL Beauty');
SET @product_name = 'Y Eau de Parfum';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'An aromatic fragrance with sage and cedar notes.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_mens_fragrance
WHERE product_id = @product_id AND category_id <> @cat_mens_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_mens_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'YS-YE-60', '', NULL, '60 ml', 8300.00, 18),
    (@product_id, 'YS-YE-100', '', NULL, '100 ml', 11400.00, 25)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 57. Fragrance | Jo Malone London | Wood Sage & Sea Salt Cologne
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Jo Malone London');
SET @product_name = 'Wood Sage & Sea Salt Cologne';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A mineral scent with sea salt and earthy sage.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_fragrance AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_unisex_fragrance
WHERE product_id = @product_id AND category_id <> @cat_unisex_fragrance;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_fragrance), (@product_id, @cat_unisex_fragrance)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'JM-WS-30', '', NULL, '30 ml', 5900.00, 32),
    (@product_id, 'JM-WS-100', '', NULL, '100 ml', 12200.00, 8)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 58. Tools & Brushes | Beautyblender | Original Makeup Sponge
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Beautyblender');
SET @product_name = 'Original Makeup Sponge';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A teardrop sponge for blending liquid foundation.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_tools_brushes AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_tools
WHERE product_id = @product_id AND category_id <> @cat_tools;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_tools_brushes), (@product_id, @cat_tools)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'BE-OS-1', '', NULL, '1 piece', 1950.00, 15)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 59. Tools & Brushes | MAC | Full Lash Curler
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'MAC');
SET @product_name = 'Full Lash Curler';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A curved lash tool with a cushioned pad.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_tools_brushes AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_tools
WHERE product_id = @product_id AND category_id <> @cat_tools;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_tools_brushes), (@product_id, @cat_tools)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'MA-FC-1', '', NULL, '1 piece', 2200.00, 22)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

-- 60. Tools & Brushes | Atelier Lumière | Powder Brush Set
SET @brand_id = (SELECT brand_id FROM brands WHERE name = 'Atelier Lumière');
SET @product_name = 'Powder Brush Set';

INSERT INTO products (brand_id, category_id, name, description)
SELECT @brand_id, c.category_id, @product_name,
       'A set of soft brushes for loose and pressed powders.'
FROM categories AS c
LEFT JOIN products AS p ON p.brand_id = @brand_id AND p.name = @product_name
WHERE c.category_id = @cat_tools_brushes AND p.product_id IS NULL;

SET @product_id = (SELECT MIN(product_id) FROM products
                   WHERE brand_id = @brand_id AND name = @product_name);

UPDATE products SET category_id = @cat_brushes
WHERE product_id = @product_id AND category_id <> @cat_brushes;

INSERT INTO product_categories (product_id, category_id)
VALUES (@product_id, @cat_tools_brushes), (@product_id, @cat_brushes)
ON DUPLICATE KEY UPDATE category_id = category_id;

INSERT INTO product_variants
    (product_id, sku, shade_name, shade_hex, size_label, price, stock_quantity)
VALUES
    (@product_id, 'AL-PB-1', '', NULL, '1 set', 2100.00, 29)
ON DUPLICATE KEY UPDATE variant_id = variant_id;

SET @image_url = '/assets/images/tools.jpg';
INSERT INTO product_images (product_id, image_url, alt_text, sort_order)
SELECT @product_id, @image_url, @product_name, 0
FROM products AS p
LEFT JOIN product_images AS im ON im.product_id = p.product_id AND im.image_url = @image_url
WHERE p.product_id = @product_id AND im.image_id IS NULL;

-- Review these results before ending the transaction. Extra existing
-- records will raise counts. Missing primary links should always be zero.
SELECT (SELECT COUNT(*) FROM brands) AS brands,
       (SELECT COUNT(*) FROM categories) AS categories,
       (SELECT COUNT(*) FROM products) AS products,
       (SELECT COUNT(*) FROM product_categories) AS memberships,
       (SELECT COUNT(*) FROM product_variants) AS variants,
       (SELECT COUNT(*) FROM product_images) AS images;

SELECT COUNT(*) AS missing_primary_links
FROM products p LEFT JOIN product_categories pc
  ON pc.product_id = p.product_id AND pc.category_id = p.category_id
WHERE pc.product_id IS NULL;

-- In this same session, manually run exactly one of the following.
-- COMMIT;
-- ROLLBACK;
