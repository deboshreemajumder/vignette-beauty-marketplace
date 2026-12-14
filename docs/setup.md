# Vignette | Public portfolio installation

Start with a clean checkout and complete the dependency and .env.example steps in the [README](../README.md#local-setup). The application uses synthetic inventory and simulated COD. Use invented guest details only. The SQL files target a database named `vignette`. Use a new, disposable MySQL instance with separate accounts. Existing installations need their own upgrade and backup plan.

## Placeholder assets

The public repository contains the placeholder generator. The private photographs and their optimised copies are intentionally absent. In a clean Windows checkout, review [prepare-placeholders.ps1](prepare-placeholders.ps1) and run it from the project root.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\docs\prepare-placeholders.ps1
~~~

The policy override applies only to this process. The script uses Windows System.Drawing to make ten neutral homepage and seed images plus 240 numbered SVGs for the gallery. It makes no network requests and refuses to overwrite an image collection. Generated files are ignored by Git. Leave VIGNETTE_LOCAL_GALLERY at 0.

On another platform, provide your own neutral PNG for campaign_reference.png and JPEGs for makeup, skincare, fragrance, tools, edit, blush, milk, lipstick and tint in frontend/assets/images. The required portfolio fixture expects demo-1.svg through demo-240.svg in that same folder. Use different numbers so switches between variants are visible.

Do not distribute photos, screenshots containing unlicensed assets, supplier downloads or local file manifests. Record the creator, source URL, permission, licence scope and attribution privately before considering any replacement for redistribution.

## Initialise a disposable database

Open the MySQL command-line client as a local administrator. Use the correct port and password prompt. Keep generated passwords out of SQL files, shell arguments and screenshots. In the examples below, replace C:/VignettePortfolio with the absolute path of this clean repository. Use forward slashes in the MySQL client. Run each SOURCE directive on its own line in the client.

~~~sql
SELECT @@hostname, @@port, @@server_uuid;
SHOW DATABASES LIKE 'vignette';
~~~

Stop if the server is the development instance or if the schema exists. DDL can commit independently. Stop on errors and use a new empty instance if a partial run needs to be repeated.

~~~sql
CREATE DATABASE vignette CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE vignette;
SOURCE C:/VignettePortfolio/database/schema.sql
SOURCE C:/VignettePortfolio/database/seed.sql
~~~

The seed leaves its transaction open. Verify 20 brands, 50 categories, 60 products, 125 memberships, 177 total variants, six image rows and zero missing primary links. If any value differs, run ROLLBACK and stop. Otherwise continue in the same session.

~~~sql
COMMIT;
SOURCE C:/VignettePortfolio/database/migration_003_guest_checkout.sql
SOURCE C:/VignettePortfolio/database/migration_004_gallery.sql
SOURCE C:/VignettePortfolio/docs/portfolio-demo.sql
~~~

The base schema already includes the category structures from 001. **Skip Migration 002.** The [portfolio fixture](portfolio-demo.sql) checks for the fresh seed and empty customer and order tables. It adds the active flag, applies the catalogue corrections and creates anonymous image references. It does not read a local database export. Keep the definer of the checkout_guests view available.

~~~sql
SELECT COUNT(*) AS active_variants FROM product_variants WHERE is_active = 1;
SELECT COUNT(*) AS image_rows, COUNT(DISTINCT variant_id) AS dedicated_variants
FROM product_images;
~~~

Expect 176 active variants, 246 image rows and 162 variants with a dedicated image. The remaining 14 use shared views.

## Provision two local accounts

Check that the names are unused on the disposable server. Use the host MySQL resolves for local TCP connections. The checkout account script uses 127.0.0.1. Do not save real credentials in the example file or either SQL script. The following grants restrict the reader to the six catalogue tables.

~~~sql
CREATE USER 'vignette_reader'@'127.0.0.1' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT ON vignette.brands TO 'vignette_reader'@'127.0.0.1';
GRANT SELECT ON vignette.categories TO 'vignette_reader'@'127.0.0.1';
GRANT SELECT ON vignette.products TO 'vignette_reader'@'127.0.0.1';
GRANT SELECT ON vignette.product_categories TO 'vignette_reader'@'127.0.0.1';
GRANT SELECT ON vignette.product_variants TO 'vignette_reader'@'127.0.0.1';
GRANT SELECT ON vignette.product_images TO 'vignette_reader'@'127.0.0.1';
SHOW GRANTS FOR 'vignette_reader'@'127.0.0.1';
~~~

Save the generated reader password privately. Run [the checkout account script](../database/migration_003_account.sql) statement by statement, saving its separately generated password. Finish with the permission needed to reject inactive variants.

~~~sql
GRANT SELECT (is_active) ON vignette.product_variants TO 'vignette_checkout'@'127.0.0.1';
SHOW GRANTS FOR 'vignette_checkout'@'127.0.0.1';
SELECT @@port, @@datadir, @@global.caching_sha2_password_public_key_path;
~~~

Resolve the public key path relative to the reported MySQL data directory if necessary. Copy only the trusted **public** PEM to .mysql/public_key.pem under the project root. Never copy the server's private key. Protect the public file against replacement and refresh it when the server key changes.

## Start and verify

Complete the [environment configuration](../README.md#environment-configuration). Quote generated passwords in the private .env file so characters such as # are preserved. Match the port to the verified instance. Never run the application as a database administrator.

~~~powershell
npm.cmd test
npm.cmd run test:catalogue
node --test backend/gallery.test.mjs
npm.cmd start
~~~

Open [the local site](http://127.0.0.1:3000/). Try searching for Glazing Milk and switch between 50 ml and 124 ml. The numbered main image should change. Test COD only with synthetic details on the disposable instance. Confirm that one new order deducts the requested quantity once and that a retry with the same key does not deduct stock again.
