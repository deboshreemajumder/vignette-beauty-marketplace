# Vignette | Public portfolio edition

**An independent educational e-commerce prototype for exploring beauty products and simulating guest checkout.** Vignette is a portfolio project with no commercial affiliation to the brands shown. Prices and inventory are demonstration data. Simulated Cash on Delivery (COD) creates a local order and deducts stock. No payment is collected and no goods are shipped.

[Local setup](#local-setup) · [Architecture](#architecture) · [API](#http-api) · [Testing](#testing) · [Image rights](#photography-and-licensing)

## Catalogue at a glance

This edition runs locally from a synthetic seed. Follow the [setup guide](docs/setup.md) to generate neutral image placeholders before starting the server. The original layout, fonts, colours, shade and size controls, and gallery interactions are retained.

| Catalogue metric | Count |
| --- | ---: |
| Brands | 20 |
| Departments | 5 |
| Categories across all levels | 50 |
| Products | 60 |
| Active variants | 176 |
| Image records per installation | 246 |

The private local edition has 246 image records. The public fixture reproduces those counts with placeholders. In each edition, 162 active variants have a dedicated image and 14 use shared views. One additional inactive variant remains in the database for a total of 177 SKUs.

## Shopping experience

- Browse Makeup, Skincare, Haircare, Fragrance and Tools & Brushes using desktop menus or mobile accordions.
- Search product names, descriptions and brands. Combine category, brand and price filters, sort by price and share a paginated URL.
- Select a shade or size to see the corresponding price, stock and gallery. Variant images appear first, followed by shared swatches, editorial photography and additional views.
- Save featured products to a wishlist. Add specific SKUs to the bag, change quantities and restore the bag after a refresh.
- Review the total in INR, enter a synthetic Indian delivery address and submit a simulated COD order.

## Architecture

| Layer | Implementation |
| --- | --- |
| Browser | Semantic HTML, responsive CSS, vanilla JavaScript modules, Fetch and Web Storage |
| HTTP server | Node.js and Express 5, static pages and a same-origin JSON API |
| Data access | mysql2/promise, parameterised queries, separate reader and checkout connection pools |
| Persistence | MySQL InnoDB, foreign keys, constraints, triggers and transactions |
| Configuration and tests | dotenv, npm lockfile, Node.js test runner and strict assertions |

~~~mermaid
flowchart LR
    UI[Browser] -->|Pages and assets| Web[Express]
    UI -->|JSON| Web
    Web -->|GET| Read[Catalogue router]
    Web -->|POST| Write[Order router]
    Read -->|Reader pool| DB[(MySQL)]
    Write -->|Checkout transaction| DB
~~~

[The server](backend/server.js) listens on 127.0.0.1:3000. It serves the frontend and can optionally mount a private gallery on the local machine. [Catalogue queries](backend/catalogue.js) aggregate prices per product and include descendant categories without duplicating products. Both price bounds must match the same available SKU.

[Checkout](backend/orders.js) validates the request and locks variants in ID order. The server checks the submitted price against the database and verifies stock before recording the line price. Guest lookup, order creation, order items and inventory deductions share a transaction. A failure rolls back the entire order. A unique retry key and request hash let a client recover the original confirmation after a lost response.

The browser keeps the bag, featured wishlist and pending retry key in local storage. The confirmation uses session storage. Use one hostname throughout a session because browser storage is origin-specific.

### Database relationships

| Tables | Relationship and invariant |
| --- | --- |
| brands → products | One brand can own many catalogue entries. |
| categories → categories | A nullable parent builds a hierarchy up to three levels deep. |
| products ↔ categories | Each product has a primary category. The product_categories junction stores 125 memberships, including secondary categories. Six triggers enforce hierarchy and membership rules. |
| products → product_variants | Every SKU has a unique identity, shade or size, decimal price, stock and active status. Inactive rows stay available to historical references. |
| products → product_images | Ordered images belong to a product. A nullable variant ID distinguishes shared imagery from SKU-specific imagery. A composite foreign key prevents cross-product associations. |
| customers → orders | Orders retain delivery details at purchase time. The checkout_guests view exposes only guest IDs and email addresses to the checkout account. |
| orders → order_items ← product_variants | Each line stores the purchased variant, quantity and unit price, preserving purchase amounts when catalogue prices change. |

## Local setup

Tested on Windows with Node.js 26.15, npm 11.21 and MySQL 26.10. Use a modern browser with JavaScript and storage enabled. The frontend has no build step.

1. Open a PowerShell terminal at the root of a **fresh source-only copy** and a disposable MySQL instance. The SQL scripts select the database named `vignette`. Never point the setup at an existing installation.
2. Install dependencies and create the local environment file from the project root.

~~~powershell
npm.cmd ci
if (!(Test-Path .env)) { Copy-Item .env.example .env }
~~~

3. Follow the [database and placeholder setup](docs/setup.md). This supplies the active-variant column, checkout permissions and gallery fixtures required by the current code. The original schema and seed alone are incomplete. Migration 002 remains deferred.
4. Fill in the private environment file, then run the following commands.

~~~powershell
npm.cmd start
~~~

Open [Vignette](http://127.0.0.1:3000/) and [the health endpoint](http://127.0.0.1:3000/api/health). A healthy seeded reader reports 60 products. Health does not exercise checkout permissions. Restart Node after configuration changes.

### Environment configuration

| Variable | Local value or purpose |
| --- | --- |
| DB_HOST, DB_PORT | 127.0.0.1 and the port of the disposable MySQL instance |
| DB_NAME | vignette |
| DB_USER, DB_PASSWORD | Dedicated catalogue reader and its generated password |
| CHECKOUT_DB_USER, CHECKOUT_DB_PASSWORD | vignette_checkout and a separate generated password |
| CHECKOUT_DB_PUBLIC_KEY_PATH | Trusted public RSA key of that MySQL server, typically .mysql/public_key.pem |
| VIGNETTE_LOCAL_GALLERY | Leave at 0 for placeholders. Only a private local installation with the matching image collection should enable 1. |

The [example configuration](.env.example) contains no passwords. Keep credentials, keys, customer data, dumps and browser profiles outside the repository and web root.

## HTTP API

| Method | Endpoint | Result |
| --- | --- | --- |
| GET | /api/health | Reader connectivity and product count |
| GET | /api/brands | Brand IDs and names |
| GET | /api/categories | Nested category tree |
| GET | /api/products | Product summaries, price ranges, card image URLs and pagination |
| GET | /api/products/:id | Product details, active variants, availability and ordered gallery |
| POST | /api/orders | Simulated COD order ID and replay flag |

The listing accepts `search` (1–100 characters), `categoryId`, `brandId`, inclusive `minPrice` and `maxPrice`, `sort` (price_asc or price_desc), `page` (default 1) and `limit` (default 12, maximum 100). Sorting uses the lowest matching price. [Try a filtered listing](http://127.0.0.1:3000/api/products?search=blush&maxPrice=3500&sort=price_asc).

Send orders as JSON with `paymentMethod` set to `COD`, a UUID v4 `idempotencyKey`, a `delivery` object and a non-empty `items` array. Delivery fields are name, email, phone, address1, optional address2, city, state and six-digit pin. Each line needs productId, variantId, a positive integer quantity and expectedPrice as a string with two decimal places. Each variant may appear once.

A new order returns 201. An identical retry with the same key returns 200 and the original order ID. Changed details with that key, insufficient inventory or a price change return 409. Other responses include 400 for invalid input, 404 for missing products, 415 for unsupported order content types and 503 for service failures.

## Testing

~~~powershell
npm.cmd test
npm.cmd run test:catalogue
node --test backend/gallery.test.mjs
~~~

The order suite uses a test double. The catalogue suite reads the configured database through a temporary loopback server. The gallery suite checks variant isolation, shared images and deduplication. Use a separate, disposable database with synthetic addresses for browser checkout and concurrency testing.

These results were recorded in a fresh clone of the portfolio edition using generated placeholders and a separate MySQL instance with synthetic data.

| Verification | Recorded result |
| --- | --- |
| Automated suites | 8 tests passed, including a fresh placeholder installation |
| Desktop and mobile Edge emulation | 50 category pages, 352 variant checks and 790 gallery states passed |
| Asset and link audit | 121 internal URLs checked and 246 placeholder image URLs verified. No broken links or unexpected browser errors observed. |
| Isolated database rehearsal | COD, bag persistence, stale prices, insufficient stock, rollback, concurrent purchases and duplicate submissions passed |

Numbered images demonstrate gallery selection and thumbnail order. They do not represent actual shades or packaging. The three commands above run the automated suites only.

## Photography and licensing

Most product photographs in the private local edition were sourced from John Lewis & Partners. Other sources include the official Rare Beauty and rhode websites. Redistribution permissions remain unverified. No photographs from those sources are included here. The source package excludes the originals, optimised copies, sourcing records and database exports. The [placeholder guide](docs/setup.md#placeholder-assets) provides a local alternative without downloading brand imagery. Keep the bundled font licence notices with their respective font files. Brand names and trademarks belong to their owners.

## Scope and limitations

Vignette is an independent educational prototype intended for local demonstration. Account, newsletter and New In screens are previews. The wishlist covers featured items. There is no real payment processing, fulfilment, account authentication or shade finder. Swatches are approximate and packaging may vary by region.

The local setup assumes a trusted loopback connection. The checkout public key protects password exchange, while SQL traffic requires separate transport protection. Any public service would need a separate security and privacy review, verified media rights, access controls, abuse protection and testing across browsers and physical devices.
