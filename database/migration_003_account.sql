-- Manual, one-time provisioning AFTER 003. Run as an authorized administrator.
-- Stop if the account already exists. Do not reuse an account with unknown grants.
-- Save the generated password privately from the first result, never in this file.
CREATE USER 'vignette_checkout'@'127.0.0.1' IDENTIFIED BY RANDOM PASSWORD;

GRANT INSERT (full_name, email, phone)
ON vignette.customers TO 'vignette_checkout'@'127.0.0.1';

GRANT SELECT (customer_id, email)
ON vignette.checkout_guests TO 'vignette_checkout'@'127.0.0.1';

GRANT SELECT (order_id, idempotency_key, request_hash),
      INSERT (customer_id, customer_name, customer_email, customer_phone,
              address_line1, address_line2, city, state, postal_code,
              country, payment_method, idempotency_key, request_hash)
ON vignette.orders TO 'vignette_checkout'@'127.0.0.1';

GRANT INSERT (order_id, variant_id, quantity, unit_price)
ON vignette.order_items TO 'vignette_checkout'@'127.0.0.1';

GRANT SELECT (variant_id, product_id, price, stock_quantity),
      UPDATE (stock_quantity)
ON vignette.product_variants TO 'vignette_checkout'@'127.0.0.1';

SHOW GRANTS FOR 'vignette_checkout'@'127.0.0.1';
