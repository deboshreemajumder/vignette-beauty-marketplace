# Vignette guest checkout · migration 003

**One-time migration.** The development database already includes 003. Run it only on a verified pre-003 installation or a fresh schema after seeding. Keep 002 deferred.
Checkout uses simulated COD. A successful POST still writes real customer and order rows and reduces stock. Use fictional data on an isolated restored copy for the first end-to-end test.

## What changes

- Requires MySQL 8.0.29+ and the existing InnoDB schema. Migration 002 is independent and stays deferred. On a fresh database use schema.sql, the original seed and its manual COMMIT, then 003. Never reapply the original 001 to a current installation.
- Existing customer hashes, IDs, order rows, items and catalogue rows are preserved. A NULL hash means a guest. The original check still rejects blank strings. Future login features must reject NULL hashes and verify ownership before linking accounts.
- The view checkout_guests exposes guest IDs and emails only. It runs with the privileges of its creator, who needs SELECT on the referenced customer columns and must remain a valid definer. Use an authorized, durable maintenance identity. No account credentials go in SQL files.
- An existing guest email resolves to the same customer ID. Every order keeps its own delivery snapshot. Registered email collisions are refused. No profile is updated. Email alone does not prove ownership. The endpoint returns no customer data or order history.
- Old order snapshots, payment methods, retry keys and request hashes remain NULL. New guest orders are pending with COD. The unique retry key prevents double inserts. A SHA-256 request hash distinguishes a genuine retry from a different request under the same key. It is not authentication.
- The current reader has schema-wide SELECT. This also covers sensitive customer and order fields. Its grants remain unchanged. Keep both accounts and the local server private. Review reader access separately before public deployment.

## Before any changes

1. Stop the server and pause all writers and schema changes. Check the target and save the following results privately. Confirm nine original base tables, the expected six triggers, InnoDB and no existing 003 objects. If checkout columns, the view or either checkout account already exist, stop and investigate. Do not run the account script against an existing user.

```sql
USE vignette;
SELECT VERSION(), DATABASE(), CURRENT_USER();
SELECT table_name, engine FROM information_schema.tables WHERE table_schema='vignette';
SHOW CREATE TABLE customers;
SHOW CREATE TABLE orders;
SHOW CREATE TABLE order_items;
SHOW CREATE TABLE product_variants;
SHOW TRIGGERS;
SELECT User, Host FROM mysql.user WHERE User IN ('vignette_reader','vignette_checkout');
SHOW GRANTS FOR 'vignette_reader'@'localhost';
SELECT (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM orders) AS orders,
       (SELECT COUNT(*) FROM order_items) AS items,
       (SELECT COUNT(*) FROM categories) AS categories,
       (SELECT COUNT(*) FROM brands) AS brands,
       (SELECT COUNT(*) FROM products) AS products,
       (SELECT COUNT(*) FROM product_variants) AS variants,
       (SELECT COUNT(*) FROM product_images) AS images;
SELECT variant_id, stock_quantity, price FROM product_variants ORDER BY variant_id;
```

2. Use Windows Command Prompt (cmd.exe) with the local client tools. Replace ADMIN with the maintenance username. The commands prompt for a password. Do not put it on the command line. Use an unused backup name and a private, access-controlled location. Do not commit backups.

```bat
cd /d C:\Vignette
set "PATH=C:\Program Files\MySQL\MySQL Server 26.10\bin;%PATH%"
if not exist backups mkdir backups
if exist backups\before_003.sql (echo STOP - choose a new backup name) else (mysqldump -h 127.0.0.1 -u ADMIN -p --single-transaction --triggers --routines --events --no-tablespaces --set-gtid-purged=OFF --skip-add-drop-table --result-file=backups\before_003.sql vignette)
echo %ERRORLEVEL%
```

3. Require a newly created nonempty dump and exit code zero. Store an encrypted copy outside the workspace. The dump does not preserve MySQL accounts. Save account grants and definer information separately. Verify recovery using a separate isolated MySQL instance with an empty vignette database and appropriate definers. Replace RECOVERY_HOST and use a recovery administrator. Never target the live instance.

```bat
mysql -h RECOVERY_HOST -u ADMIN -p vignette < backups\before_003.sql
echo %ERRORLEVEL%
```

Compare the preflight results on the restored copy. Rehearse the entire change there first, including the restricted account, using a local test instance with the same loopback host and its own port. Supply the correct port with -P when needed. Keep the production app disconnected during rehearsal.

## Apply only after approval

Use the same cmd.exe directory and PATH. Apply each step once. Never use --force. Each ALTER and CREATE commits independently. A transaction cannot undo schema or account changes.

```bat
mysql -h 127.0.0.1 -u ADMIN -p --skip-reconnect --show-warnings vignette < database\migration_003_guest_checkout.sql
echo %ERRORLEVEL%
```

Require zero. Compare preflight counts, IDs, prices and stock before allowing orders. Expect 50 categories, 20 brands, 60 products, 177 variants, six images, nine base tables, one additional view and the same six triggers.

```sql
USE vignette;
SHOW CREATE TABLE customers;
SHOW CREATE TABLE orders;
SHOW CREATE VIEW checkout_guests;
SHOW INDEX FROM orders WHERE Key_name='uq_orders_checkout';
SELECT COUNT(*) AS registered_in_guest_view
FROM checkout_guests g JOIN customers c USING (customer_id)
WHERE c.password_hash IS NOT NULL;
```

Require a unique index (Non_unique = 0), the original foreign keys and zero registered rows in the guest view.

## Provision the separate local account

Open database/migration_003_account.sql in MySQL Workbench as the authorized administrator. Run CREATE USER alone first. Save the generated password privately. If it fails, stop. Run the five GRANT statements and SHOW GRANTS only for the newly created account. Verify there is no schema-wide grant, no password-hash access, no customer UPDATE, and only stock_quantity can be updated. Compare reader grants with preflight. No FLUSH PRIVILEGES is needed.

In the existing private project-root .env keep DB_USER=vignette_reader and every existing setting. Confirm DB_HOST=127.0.0.1 and DB_NAME=vignette. Add only these keys, placing the generated secret inside the quotes. Use a quote delimiter that preserves the exact password.

```dotenv
CHECKOUT_DB_USER=vignette_checkout
CHECKOUT_DB_PASSWORD=''
CHECKOUT_DB_PUBLIC_KEY_PATH=C:/Vignette/.mysql/public_key.pem
```

For local checkout use 127.0.0.1. Have the administrator verify the intended instance and locate its RSA public key using `SELECT @@port, @@datadir, @@global.caching_sha2_password_public_key_path;`. Resolve a relative filename against that data directory. Copy only the trusted public PEM to the path above, creating the directory if needed. Keep it outside frontend, readable by Node and protected from unauthorized replacement. Never copy the private key or reuse a rehearsal key. Refresh the copy after server key rotation and restart Node.

The checkout pool uses the pinned key for full password authentication without automatic key retrieval. This protects the password exchange only. Use verified TLS for remote connections. Never use root or put the password in .env.example. Protect the .env file locally and verify git check-ignore .env. Start or restart the server with npm.cmd start.

## Verify the application

Without MySQL privileges, run the automated route test in the workspace:

```bat
node --test backend/orders.test.js
```

It replaces the entire database module in the test process. It checks the SQL call sequence, responses and simulated failures. It does not test real MySQL syntax, locks or privileges.

After approval, on the isolated copy, connect with the new account to check the granted reads and lock access. Run this only on the isolated copy when no other tests are running.

```bat
mysql -h 127.0.0.1 -u vignette_checkout -p vignette
```

```sql
SHOW GRANTS;
START TRANSACTION;
SELECT customer_id FROM checkout_guests WHERE email='sample@example.invalid' FOR SHARE;
SELECT variant_id, product_id, price, stock_quantity FROM product_variants WHERE variant_id=1 FOR UPDATE;
ROLLBACK;
```

Use http://127.0.0.1:3000/product.html?id=1 in the isolated app. Select an available shade, add it twice and proceed to checkout. Enter fictional details with an Indian mobile number and a six-digit PIN. Check the INR total. Submit once. A success page shows the generated ID. In Workbench as the maintenance user, substitute that ID for 123 below.

```sql
USE vignette;
SET @test_order = 123;
SELECT o.order_id, o.customer_id, o.status, o.payment_method,
       o.customer_name, o.customer_email, o.customer_phone,
       o.address_line1, o.address_line2, o.city, o.state, o.postal_code, o.country
FROM orders o WHERE o.order_id=@test_order;
SELECT oi.variant_id, oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS line_total,
       v.stock_quantity AS stock_after
FROM order_items oi JOIN product_variants v USING (variant_id)
WHERE oi.order_id=@test_order;
SELECT SUM(quantity * unit_price) AS total_inr FROM order_items WHERE order_id=@test_order;
SELECT COUNT(*) AS duplicate_keys FROM (
  SELECT idempotency_key FROM orders WHERE idempotency_key IS NOT NULL
  GROUP BY idempotency_key HAVING COUNT(*) > 1
) AS duplicates;
SELECT COUNT(*) AS missing_items FROM orders o WHERE o.idempotency_key IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id=o.order_id);
```

Expect pending COD, the submitted address, matching totals, stock reduced once, zero duplicates and zero missing items. A repeat guest should keep the same customer ID and independent order addresses. Also test two connections competing for the last unit and repeat the identical request with the same key. Only one order may consume that unit. Use disposable test data only.

## Recovery

- Failed order: the server rolls back all uncommitted writes on its dedicated connection. A lost response can occur after COMMIT. Retry with the original details and key. A successful replay returns the existing ID. Do not create a fresh key to resolve a timeout.
- If a retry cannot be made (for example stock just sold out), pause and inspect the order privately using the checkout key from browser storage before attempting another order. A maintenance operator can use a bound lookup on orders.idempotency_key. Never publish this key or personal data.
- Schema or account failure: stop the app, keep writers paused and inspect SHOW CREATE TABLE, SHOW CREATE VIEW and SHOW GRANTS. Do not rerun the whole file or drop populated columns. Each DDL statement is separate. Have the DBA finish only verified missing steps or restore the tested backup to an empty isolated database. If only account provisioning failed, keep checkout credentials unset and have the administrator verify or lock the incomplete account.
- Application rollback: stop the process, unset the three CHECKOUT_DB_* settings and restart to disable new order writes. The catalogue remains usable. Have an authorized DBA lock the checkout account if needed. Existing order records remain available.
- Full recovery: compare the isolated restore with saved counts, IDs, stock and grants. Retain the current database and reconcile any orders and inventory changes made since backup before an approved cutover. Never overwrite the live database with a pre-checkout dump.

## Implementation notes

The browser sends a JSON POST to /api/orders with a random UUID, delivery fields, COD and a list of product IDs, variant IDs, quantities and displayed prices. The server accepts only positive integer quantities, rejects duplicate variant lines, locks variants in ID order, checks prices and stock, and records MySQL prices. The total is the sum of stored line prices times quantities. No shipping charge, tax engine, payment or fulfilment is implemented.

A new order returns HTTP 201. An identical retry returns HTTP 200. Invalid requests receive 400, conflicts 409 and unavailable checkout 503. The unique key applies per checkout attempt. It cannot deduplicate independently initiated requests with different keys. Keep the demo local. Browser storage is not an identity system. Avoid separate simultaneous checkouts in the same browser.

MySQL references include [locking reads](https://dev.mysql.com/doc/refman/8.0/en/innodb-locking-reads.html), [view security](https://dev.mysql.com/doc/refman/8.0/en/create-view.html) and [column-level grants](https://dev.mysql.com/doc/refman/8.0/en/grant.html).
