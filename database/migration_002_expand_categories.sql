-- Vignette 002 | MySQL 8.0.29+ | one-time upgrade from the 50-category seed.
-- Back up first and stop writers. Use mysql batch input WITHOUT --force.
-- Fresh setup: schema.sql, seed.sql, manual COMMIT of seed, then this file.
-- Do not run the original seed again after expansion: it creates flat leaves.
-- DDL commits implicitly. The replacement guard overlaps the original at
-- both boundaries. All category writes run in a single transaction.
-- If interrupted, close the session to roll back uncommitted DML. Inspect
-- triggers and row counts before recovery (see migration_002.md).
USE vignette;
SET NAMES utf8mb4;

-- A failed check must stop the batch. Temporary tables expire at disconnect.
CREATE TEMPORARY TABLE v002_checks (
    step_name VARCHAR(80) PRIMARY KEY,
    passed TINYINT NOT NULL CHECK (passed = 1)
);
INSERT INTO v002_checks VALUES ('exclusive migration session',
    GET_LOCK('vignette.categories.002', 0));
INSERT INTO v002_checks VALUES ('expected baseline, not already expanded',
    (SELECT COUNT(*) = 50 FROM categories));
INSERT INTO v002_checks VALUES ('five expected roots',
    (SELECT COUNT(*) = 5 FROM categories WHERE parent_category_id IS NULL
     AND name IN ('Makeup','Skincare','Haircare','Fragrance','Tools & Brushes')));
INSERT INTO v002_checks VALUES ('original six triggers visible',
    (SELECT COUNT(*) = 6 FROM information_schema.triggers
     WHERE trigger_schema = DATABASE() AND trigger_name IN
        ('category_depth_insert','category_parent_update','product_primary_insert',
         'product_primary_update','membership_delete','membership_update')));
-- Refuse to overwrite a customized parent rule.
INSERT INTO v002_checks VALUES ('standard immutable parent trigger',
    (SELECT COUNT(*) = 1 FROM information_schema.triggers
     WHERE trigger_schema = DATABASE() AND trigger_name = 'category_parent_update'
       AND event_object_table = 'categories' AND action_timing = 'BEFORE'
       AND event_manipulation = 'UPDATE'
       AND REGEXP_REPLACE(action_statement, '[[:space:]]+', '') =
           'BEGINIFNOT(NEW.parent_category_id<=>OLD.parent_category_id)THENSIGNALSQLSTATE''45000''SETMESSAGE_TEXT=''Categoryparentsarefixedaftercreation'';ENDIF;END'));

-- Match paths by names within a department, never by assumed auto-increment IDs.
-- reuse_leaf = 1 means move the existing row, retaining its primary key.
CREATE TEMPORARY TABLE v002_plan (
    department VARCHAR(150) NOT NULL,
    group_name VARCHAR(150) NOT NULL,
    leaf VARCHAR(150) NOT NULL,
    reuse_leaf BOOLEAN NOT NULL,
    PRIMARY KEY (department, group_name, leaf)
) DEFAULT CHARSET=utf8mb4;

INSERT INTO v002_plan VALUES
    ('Skincare', 'Cleansers', 'Cleanser', 1),
    ('Skincare', 'Cleansers', 'Face Wash', 0),
    ('Skincare', 'Cleansers', 'Cleansing Balm', 0),
    ('Skincare', 'Cleansers', 'Cleansing Oil', 0),
    ('Skincare', 'Cleansers', 'Micellar Water', 0),
    ('Skincare', 'Cleansers', 'Exfoliators', 0),
    ('Skincare', 'Treatments', 'Toner', 1),
    ('Skincare', 'Treatments', 'Essence', 1),
    ('Skincare', 'Treatments', 'Serum', 1),
    ('Skincare', 'Treatments', 'Ampoules', 0),
    ('Skincare', 'Treatments', 'Face Masks', 0),
    ('Skincare', 'Treatments', 'Peels', 0),
    ('Skincare', 'Moisturizers', 'Moisturizer', 1),
    ('Skincare', 'Moisturizers', 'Day Cream', 0),
    ('Skincare', 'Moisturizers', 'Night Cream', 0),
    ('Skincare', 'Moisturizers', 'Gel Moisturizer', 0),
    ('Skincare', 'Moisturizers', 'Face Oils', 0),
    ('Skincare', 'Sun, Eye & Lip Care', 'Sunscreen', 1),
    ('Skincare', 'Sun, Eye & Lip Care', 'Eye Cream', 0),
    ('Skincare', 'Sun, Eye & Lip Care', 'Eye Masks', 0),
    ('Skincare', 'Sun, Eye & Lip Care', 'Lip Balm', 0),
    ('Skincare', 'Sun, Eye & Lip Care', 'Lip Masks', 0),
    ('Haircare', 'Wash & Condition', 'Shampoo', 1),
    ('Haircare', 'Wash & Condition', 'Conditioner', 1),
    ('Haircare', 'Wash & Condition', 'Dry Shampoo', 0),
    ('Haircare', 'Wash & Condition', 'Clarifying Shampoo', 0),
    ('Haircare', 'Wash & Condition', 'Leave-in Conditioner', 0),
    ('Haircare', 'Hair Treatments', 'Serums & Masks', 1),
    ('Haircare', 'Hair Treatments', 'Hair Oils', 1),
    ('Haircare', 'Hair Treatments', 'Hair Masks', 0),
    ('Haircare', 'Hair Treatments', 'Hair Serums', 0),
    ('Haircare', 'Hair Treatments', 'Bond Repair', 0),
    ('Haircare', 'Scalp Care', 'Scalp Serums', 0),
    ('Haircare', 'Scalp Care', 'Scalp Scrubs', 0),
    ('Haircare', 'Scalp Care', 'Anti-Dandruff Treatments', 0),
    ('Haircare', 'Scalp Care', 'Hair Growth Treatments', 0),
    ('Haircare', 'Styling & Protection', 'Styling Products', 1),
    ('Haircare', 'Styling & Protection', 'Heat Protectants', 1),
    ('Haircare', 'Styling & Protection', 'Hair Spray', 0),
    ('Haircare', 'Styling & Protection', 'Hair Mousse', 0),
    ('Haircare', 'Styling & Protection', 'Hair Gel', 0),
    ('Haircare', 'Styling & Protection', 'Texturizing Spray', 0),
    ('Fragrance', 'Women''s Fragrance', 'Eau de Parfum', 0),
    ('Fragrance', 'Women''s Fragrance', 'Eau de Toilette', 0),
    ('Fragrance', 'Women''s Fragrance', 'Parfum', 0),
    ('Fragrance', 'Women''s Fragrance', 'Body Mists', 0),
    ('Fragrance', 'Men''s Fragrance', 'Eau de Parfum', 0),
    ('Fragrance', 'Men''s Fragrance', 'Eau de Toilette', 0),
    ('Fragrance', 'Men''s Fragrance', 'Parfum', 0),
    ('Fragrance', 'Men''s Fragrance', 'Cologne', 0),
    ('Fragrance', 'Unisex Fragrance', 'Eau de Parfum', 0),
    ('Fragrance', 'Unisex Fragrance', 'Eau de Toilette', 0),
    ('Fragrance', 'Unisex Fragrance', 'Parfum', 0),
    ('Fragrance', 'Unisex Fragrance', 'Perfume Oils', 0),
    ('Fragrance', 'Sets & Discovery', 'Discovery Sets', 0),
    ('Fragrance', 'Sets & Discovery', 'Travel Sizes', 0),
    ('Fragrance', 'Sets & Discovery', 'Miniatures', 0),
    ('Fragrance', 'Sets & Discovery', 'Fragrance Gift Sets', 0),
    ('Tools & Brushes', 'Face Brushes', 'Foundation Brushes', 0),
    ('Tools & Brushes', 'Face Brushes', 'Concealer Brushes', 0),
    ('Tools & Brushes', 'Face Brushes', 'Powder Brushes', 0),
    ('Tools & Brushes', 'Face Brushes', 'Blush Brushes', 0),
    ('Tools & Brushes', 'Face Brushes', 'Contour Brushes', 0),
    ('Tools & Brushes', 'Face Brushes', 'Highlighter Brushes', 0),
    ('Tools & Brushes', 'Eye & Lip Brushes', 'Eyeshadow Brushes', 0),
    ('Tools & Brushes', 'Eye & Lip Brushes', 'Blending Brushes', 0),
    ('Tools & Brushes', 'Eye & Lip Brushes', 'Eyeliner Brushes', 0),
    ('Tools & Brushes', 'Eye & Lip Brushes', 'Brow Brushes', 0),
    ('Tools & Brushes', 'Eye & Lip Brushes', 'Lip Brushes', 0),
    ('Tools & Brushes', 'Makeup Tools', 'Beauty Sponges', 0),
    ('Tools & Brushes', 'Makeup Tools', 'Powder Puffs', 0),
    ('Tools & Brushes', 'Makeup Tools', 'Eyelash Curlers', 0),
    ('Tools & Brushes', 'Makeup Tools', 'Tweezers', 0),
    ('Tools & Brushes', 'Makeup Tools', 'Sharpeners', 0),
    ('Tools & Brushes', 'Brush Care & Accessories', 'Brush Sets', 0),
    ('Tools & Brushes', 'Brush Care & Accessories', 'Brush Cleansers', 0),
    ('Tools & Brushes', 'Brush Care & Accessories', 'Brush Holders', 0),
    ('Tools & Brushes', 'Brush Care & Accessories', 'Makeup Bags', 0),
    ('Tools & Brushes', 'Brush Care & Accessories', 'Mirrors', 0);

CREATE TEMPORARY TABLE v002_before AS
SELECT category_id, name, parent_category_id FROM categories;

CREATE TEMPORARY TABLE v002_moves AS
SELECT c.category_id, r.category_id AS root_id, plan.group_name
FROM v002_plan plan
JOIN categories r ON r.name = plan.department AND r.parent_category_id IS NULL
JOIN categories c ON c.parent_category_id = r.category_id AND c.name = plan.leaf
WHERE plan.reuse_leaf = 1;
INSERT INTO v002_checks VALUES ('twelve distinct old leaves without children',
    (SELECT COUNT(DISTINCT m.category_id) = 12 AND COUNT(child.category_id) = 0
     FROM v002_moves m LEFT JOIN categories child ON child.parent_category_id = m.category_id));
INSERT INTO v002_checks VALUES ('existing fragrance groups and broad tools links',
    (SELECT COUNT(*) = 5 FROM categories c JOIN categories r ON r.category_id = c.parent_category_id
     WHERE r.parent_category_id IS NULL AND
       ((r.name = 'Fragrance' AND c.name IN ('Women''s Fragrance','Men''s Fragrance','Unisex Fragrance'))
        OR (r.name = 'Tools & Brushes' AND c.name IN ('Tools','Brushes')))));

-- Install first. Other sessions still cannot move anything. Even this session
-- can move only a childless, unchanged second-level record under the exact
-- approved second-level sibling. This rules out cycles and fourth levels.
DELIMITER $$
CREATE TRIGGER v002_guard BEFORE UPDATE ON categories
FOR EACH ROW
BEGIN
    IF NOT (NEW.parent_category_id <=> OLD.parent_category_id) THEN
        IF NOT (IS_USED_LOCK('vignette.categories.002') <=> CONNECTION_ID())
           OR NEW.category_id <> OLD.category_id OR NEW.name <> OLD.name
           OR EXISTS (SELECT 1 FROM categories WHERE parent_category_id = OLD.category_id)
           OR NOT EXISTS (
               SELECT 1 FROM categories r
               JOIN categories g ON g.parent_category_id = r.category_id
               WHERE r.category_id = OLD.parent_category_id AND r.parent_category_id IS NULL
                 AND g.category_id = NEW.parent_category_id
                 AND (r.name, g.name, OLD.name) IN (
                     ('Skincare', 'Cleansers', 'Cleanser'),
                     ('Skincare', 'Treatments', 'Toner'),
                     ('Skincare', 'Treatments', 'Essence'),
                     ('Skincare', 'Treatments', 'Serum'),
                     ('Skincare', 'Moisturizers', 'Moisturizer'),
                     ('Skincare', 'Sun, Eye & Lip Care', 'Sunscreen'),
                     ('Haircare', 'Wash & Condition', 'Shampoo'),
                     ('Haircare', 'Wash & Condition', 'Conditioner'),
                     ('Haircare', 'Hair Treatments', 'Serums & Masks'),
                     ('Haircare', 'Hair Treatments', 'Hair Oils'),
                     ('Haircare', 'Styling & Protection', 'Styling Products'),
                     ('Haircare', 'Styling & Protection', 'Heat Protectants')
                 )
           ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid category move during migration 002';
        END IF;
    END IF;
END$$
DELIMITER ;
DROP TRIGGER category_parent_update;

START TRANSACTION;

-- Add 13 groups. Keep all three fragrance groups and leave both generic
-- Tools and Brushes siblings intact. No product classification is inferred.
INSERT INTO categories (parent_category_id, name)
SELECT DISTINCT r.category_id, plan.group_name
FROM v002_plan plan
JOIN categories r ON r.name = plan.department AND r.parent_category_id IS NULL
LEFT JOIN categories g ON g.parent_category_id = r.category_id AND g.name = plan.group_name
WHERE g.category_id IS NULL;
SET @groups_added = ROW_COUNT();
INSERT INTO v002_checks VALUES ('13 new groups', @groups_added = 13);

UPDATE categories c
JOIN v002_moves m ON m.category_id = c.category_id
JOIN categories g ON g.parent_category_id = m.root_id AND g.name = m.group_name
SET c.parent_category_id = g.category_id
WHERE c.parent_category_id = m.root_id;
SET @moved = ROW_COUNT();
INSERT INTO v002_checks VALUES ('12 existing leaves moved', @moved = 12);

-- Repeated fragrance names have distinct parents and therefore distinct keys.
INSERT INTO categories (parent_category_id, name)
SELECT g.category_id, plan.leaf
FROM v002_plan plan
JOIN categories r ON r.name = plan.department AND r.parent_category_id IS NULL
JOIN categories g ON g.parent_category_id = r.category_id AND g.name = plan.group_name
WHERE plan.reuse_leaf = 0;
SET @leaves_added = ROW_COUNT();
INSERT INTO v002_checks VALUES ('67 new leaves', @leaves_added = 67);

INSERT INTO v002_checks VALUES ('130 categories', (SELECT COUNT(*) = 130 FROM categories));
INSERT INTO v002_checks VALUES ('all 79 approved paths',
    (SELECT COUNT(*) = 79 FROM v002_plan plan
     JOIN categories r ON r.name = plan.department AND r.parent_category_id IS NULL
     JOIN categories g ON g.parent_category_id = r.category_id AND g.name = plan.group_name
     JOIN categories c ON c.parent_category_id = g.category_id AND c.name = plan.leaf));
INSERT INTO v002_checks VALUES ('all original IDs and names, only approved parent changes',
    (SELECT COUNT(*) = 50 FROM v002_before b
     JOIN categories c ON c.category_id = b.category_id AND c.name = b.name
     LEFT JOIN v002_moves m ON m.category_id = b.category_id
     LEFT JOIN categories g ON g.category_id = c.parent_category_id
     WHERE (m.category_id IS NULL AND (b.parent_category_id <=> c.parent_category_id))
        OR (g.name = m.group_name AND g.parent_category_id = m.root_id)));
INSERT INTO v002_checks VALUES ('every primary membership is valid',
    NOT EXISTS (SELECT 1 FROM products p LEFT JOIN product_categories pc
                ON pc.product_id = p.product_id AND pc.category_id = p.category_id
                WHERE pc.product_id IS NULL));
COMMIT;

-- Restore the immutable rule before retiring the temporary guard.
DELIMITER $$
CREATE TRIGGER category_parent_update BEFORE UPDATE ON categories
FOR EACH ROW
BEGIN
    IF NOT (NEW.parent_category_id <=> OLD.parent_category_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Category parents are fixed after creation';
    END IF;
END$$
DELIMITER ;
DROP TRIGGER v002_guard;
SELECT RELEASE_LOCK('vignette.categories.002') AS released;
SELECT step_name, passed FROM v002_checks ORDER BY step_name;
