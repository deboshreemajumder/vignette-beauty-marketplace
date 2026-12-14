-- One-time upgrade from the original eight-table schema, MySQL 8.0.29+.
-- Back up first and pause writers. DDL commits implicitly. Stop on errors.
-- Confirm SHOW INDEX FROM categories lists the old unique index named name.
USE vignette;

-- NULL marks a root. Unique indexes allow repeated NULLs, so the generated
-- scope maps roots to -1, outside the unsigned range of real parent IDs.
ALTER TABLE categories
    DROP INDEX `name`,
    ADD parent_category_id INT UNSIGNED NULL,
    ADD sibling_scope BIGINT GENERATED ALWAYS AS (COALESCE(CAST(parent_category_id AS SIGNED), -1)) STORED,
    ADD UNIQUE KEY uq_category_siblings (sibling_scope, name),
    ADD INDEX idx_category_parent (parent_category_id, name),
    ADD CONSTRAINT fk_category_parent FOREIGN KEY (parent_category_id) REFERENCES categories (category_id);

-- 9. A product can appear in several categories without copying its stock.
-- The pair is unique. The reverse index supports browsing by category.
CREATE TABLE IF NOT EXISTS product_categories (
    product_id INT UNSIGNED NOT NULL,
    category_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id, category_id),
    INDEX idx_category_products (category_id, product_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories (category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Copy every original primary association before enabling the new rules.
-- DDL below implicitly commits this backfill, independently of seed.sql.
INSERT INTO product_categories (product_id, category_id)
SELECT product_id, category_id FROM products;

-- MySQL 8.0.29+ supports IF NOT EXISTS for triggers.
-- Insert parents first. Fixed parent links prevent cycles and stop a
-- subtree from being moved below level three. Names can still change.
DELIMITER $$
CREATE TRIGGER IF NOT EXISTS category_depth_insert BEFORE INSERT ON categories
FOR EACH ROW
BEGIN
    IF NEW.parent_category_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM categories AS p
        LEFT JOIN categories AS gp ON gp.category_id = p.parent_category_id
        WHERE p.category_id = NEW.parent_category_id
          AND (p.parent_category_id IS NULL OR
               (gp.category_id IS NOT NULL AND gp.parent_category_id IS NULL))
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Parent must be an existing root or second-level category';
    END IF;
END$$

CREATE TRIGGER IF NOT EXISTS category_parent_update BEFORE UPDATE ON categories
FOR EACH ROW
BEGIN
    IF NOT (NEW.parent_category_id <=> OLD.parent_category_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Category parents are fixed after creation';
    END IF;
END$$

-- Every primary category must also be a membership. Changing the primary
-- keeps the previous category as a secondary membership.
CREATE TRIGGER IF NOT EXISTS product_primary_insert AFTER INSERT ON products
FOR EACH ROW
BEGIN
    INSERT INTO product_categories (product_id, category_id)
    VALUES (NEW.product_id, NEW.category_id);
END$$

CREATE TRIGGER IF NOT EXISTS product_primary_update AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.category_id <> OLD.category_id THEN
        INSERT INTO product_categories (product_id, category_id)
        VALUES (NEW.product_id, NEW.category_id)
        ON DUPLICATE KEY UPDATE category_id = NEW.category_id;
    END IF;
END$$

-- Change products.category_id first if you want to remove its old link.
CREATE TRIGGER IF NOT EXISTS membership_delete BEFORE DELETE ON product_categories
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM products WHERE product_id = OLD.product_id
               AND category_id = OLD.category_id FOR SHARE) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot remove the primary category';
    END IF;
END$$

CREATE TRIGGER IF NOT EXISTS membership_update BEFORE UPDATE ON product_categories
FOR EACH ROW
BEGIN
    IF NEW.product_id <> OLD.product_id OR NEW.category_id <> OLD.category_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Add and remove secondary memberships instead of changing keys';
    END IF;
END$$
DELIMITER ;
