-- One-time change for the existing Vignette schema. Independent of 002.
-- Read migration_003.md first. DDL commits implicitly. Run without --force.
USE vignette;

-- Existing hashes remain intact. The current nonblank CHECK accepts NULL
-- (a guest), but still rejects an empty string.
ALTER TABLE customers
    MODIFY COLUMN password_hash VARCHAR(255) NULL DEFAULT NULL,
    ADD COLUMN phone VARCHAR(20) NULL;

-- Only the view owner needs access to password_hash. This lookup excludes
-- registered accounts even if a guest supplies their email address.
CREATE SQL SECURITY DEFINER VIEW checkout_guests AS
SELECT customer_id, email FROM customers WHERE password_hash IS NULL;

-- Old orders have NULL in new fields. Never invent delivery data for them.
-- Each checkout keeps its own contact snapshot and a unique retry key.
ALTER TABLE orders
    ADD COLUMN customer_name VARCHAR(200) NULL,
    ADD COLUMN customer_email VARCHAR(254) NULL,
    ADD COLUMN customer_phone VARCHAR(20) NULL,
    ADD COLUMN address_line1 VARCHAR(255) NULL,
    ADD COLUMN address_line2 VARCHAR(255) NULL,
    ADD COLUMN city VARCHAR(100) NULL,
    ADD COLUMN state VARCHAR(100) NULL,
    ADD COLUMN postal_code VARCHAR(10) NULL,
    ADD COLUMN country VARCHAR(100) NULL,
    ADD COLUMN payment_method VARCHAR(20) NULL,
    ADD COLUMN idempotency_key CHAR(36) CHARACTER SET ascii NULL,
    ADD COLUMN request_hash CHAR(64) CHARACTER SET ascii NULL,
    ADD UNIQUE KEY uq_orders_checkout (idempotency_key),
    ADD CONSTRAINT chk_orders_guest_snapshot CHECK (
      (idempotency_key IS NULL AND request_hash IS NULL AND payment_method IS NULL)
      OR (idempotency_key IS NOT NULL AND request_hash IS NOT NULL
          AND customer_name IS NOT NULL AND customer_email IS NOT NULL
          AND customer_phone IS NOT NULL AND address_line1 IS NOT NULL
          AND city IS NOT NULL AND state IS NOT NULL AND postal_code IS NOT NULL
          AND country IS NOT NULL AND payment_method IS NOT NULL
          AND payment_method = 'COD')
    );
