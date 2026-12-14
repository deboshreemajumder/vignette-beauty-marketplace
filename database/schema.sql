-- Vignette | MySQL 8.0.29+ for conditional trigger creation.
-- Select the existing database. Existing tables are left unchanged.
USE vignette;

-- Each primary key identifies one row. AUTO_INCREMENT assigns the next ID.
-- A foreign key links a row to an existing row in another table.
-- InnoDB prevents removal of parent rows while other rows reference them.

-- 1. Many products can share one brand.
CREATE TABLE IF NOT EXISTS brands (
    brand_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Category tree for fresh installations. Upgrade older schemas with migration_001_categories.sql.
-- NULL marks a root. Unique indexes allow repeated NULLs, so the generated
-- scope maps roots to -1, outside the unsigned range of real parent IDs.
CREATE TABLE IF NOT EXISTS categories (
    category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    parent_category_id INT UNSIGNED NULL,
    sibling_scope BIGINT GENERATED ALWAYS AS (COALESCE(CAST(parent_category_id AS SIGNED), -1)) STORED,
    UNIQUE KEY uq_category_siblings (sibling_scope, name),
    INDEX idx_category_parent (parent_category_id, name),
    CONSTRAINT fk_category_parent FOREIGN KEY (parent_category_id) REFERENCES categories (category_id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Each product belongs to one brand and one primary category.
-- All shades and sizes share this name and description.
CREATE TABLE IF NOT EXISTS products (
    product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    brand_id INT UNSIGNED NOT NULL,
    category_id INT UNSIGNED NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    INDEX idx_products_brand (brand_id, name),
    INDEX idx_products_category (category_id, name),
    FOREIGN KEY (brand_id) REFERENCES brands (brand_id),
    FOREIGN KEY (category_id) REFERENCES categories (category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Each sellable combination has its own SKU, price and inventory.
-- Use an empty label when an option does not apply. This keeps the unique
-- key effective even for a product with only one default variant.
-- A shade can repeat across sizes, for example Rose in 5 ml and 10 ml.
CREATE TABLE IF NOT EXISTS product_variants (
    variant_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    sku VARCHAR(100) NOT NULL UNIQUE,
    shade_name VARCHAR(100) NOT NULL DEFAULT '',
    shade_hex VARCHAR(7),
    size_label VARCHAR(60) NOT NULL DEFAULT '',
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_product_options (product_id, shade_name, size_label),
    CHECK (CHAR_LENGTH(TRIM(sku)) > 0),
    CHECK (price >= 0),
    CHECK (shade_hex IS NULL OR (
        CHAR_LENGTH(TRIM(shade_name)) > 0 AND
        shade_hex REGEXP '^#[0-9A-Fa-f]{6}$'
    )),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Each image belongs to one product. Show lower positions first.
-- Store a file path or URL so the image itself can stay in asset storage.
CREATE TABLE IF NOT EXISTS product_images (
    image_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(2048) NOT NULL,
    alt_text VARCHAR(255),
    sort_order INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_gallery (product_id, sort_order, image_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Each customer has one account identified by a unique email address.
-- The application must hash passwords before saving them. Store only
-- the encoded password hash, including its salt and algorithm settings.
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (CHAR_LENGTH(TRIM(email)) > 0),
    CHECK (CHAR_LENGTH(TRIM(password_hash)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. One customer can place many orders. The index helps retrieve
-- a customer's order history by date.
CREATE TABLE IF NOT EXISTS orders (
    order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (status IN ('pending', 'paid', 'shipped', 'delivered', 'cancelled', 'refunded')),
    INDEX idx_customer_orders (customer_id, created_at),
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. Each line connects an order to the exact variant purchased.
-- Save the actual price per unit at checkout so future catalog price
-- changes leave past purchases intact. Sum quantity * unit_price across
-- the order's lines to calculate its merchandise subtotal.
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT UNSIGNED NOT NULL,
    variant_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (quantity > 0),
    CHECK (unit_price >= 0),
    INDEX idx_items_order (order_id),
    INDEX idx_items_variant (variant_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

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
