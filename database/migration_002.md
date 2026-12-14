# Category expansion 002

Prepared for MySQL 8.0.29+ and the committed 50-category seed. The SQL file
commits automatically after all assertions pass. Obtain approval first.
Use a maintenance account with trigger privileges, preferably the original
trigger definer. Never grant additional rights to vignette_reader.

## Baseline and backup

For a fresh database, apply schema.sql, then seed.sql, verify and manually
COMMIT the seed in its own session. Skip 001, which is for the original
eight-table schema. Then follow these same upgrade steps. Do not run the
flat seed after 002 because it would recreate old second-level categories.

Pause writers and schema changes until verification is complete. Save the
output of SHOW CREATE TRIGGER vignette.category_parent_update and compare
the rule against 001. Confirm the definer, SQL mode and all six triggers.
Use the same SQL mode and definer when restoring the rule. Stop on any
unexpected difference. Save the pre-migration ID list for comparison.

```sql
SHOW CREATE TRIGGER vignette.category_parent_update;
SHOW TRIGGERS FROM vignette;
SELECT category_id, name, parent_category_id FROM vignette.categories ORDER BY category_id;
```

In Windows Command Prompt (cmd.exe), substitute an authorized maintenance
username for ADMIN. Choose an unused backup filename each time.

```bat
cd /d C:\Vignette
set "PATH=C:\Program Files\MySQL\MySQL Server 26.10\bin;%PATH%"
if not exist backups mkdir backups
mysqldump -h 127.0.0.1 -u ADMIN -p --single-transaction --no-tablespaces --triggers --routines --events --set-gtid-purged=OFF --skip-add-drop-table --result-file=backups\before_002.sql vignette
```

Check the exit code immediately with echo %ERRORLEVEL%. Require zero.
Store the dump privately outside source control and verify a restore on
an isolated instance before proceeding. The dump assumes an empty target.

## Approved execution only

In that same Command Prompt, use a dedicated connection. Never use --force,
a client that continues after errors, or a partial selection of the file.
A failed assertion must terminate the connection and roll back pending DML.

```bat
mysql -h 127.0.0.1 -u ADMIN -p --skip-reconnect --show-warnings vignette < database\migration_002_expand_categories.sql
```

Require exit code zero and all checks passed. The named lock serializes
copies of this script. The 50-row precondition rejects a second application.
The replacement trigger guards parent edits while the original is exchanged.
The original depth, foreign key, sibling and membership checks remain active.
Only categories receives data changes. No items are assigned to new leaves.

## Verification

Run in MySQL after execution. Compare original IDs 1 through 50 to the saved list.
Only IDs 34 through 45 should have different parents on this installation.

```sql
USE vignette;
SELECT category_id, name, parent_category_id FROM categories ORDER BY category_id;
SHOW TRIGGERS;
SHOW CREATE TRIGGER category_parent_update;

-- Expect 130, 20, 60, 177, 6, 125.
SELECT (SELECT COUNT(*) FROM categories) AS categories,
       (SELECT COUNT(*) FROM brands) AS brands,
       (SELECT COUNT(*) FROM products) AS products,
       (SELECT COUNT(*) FROM product_variants) AS variants,
       (SELECT COUNT(*) FROM product_images) AS images,
       (SELECT COUNT(*) FROM product_categories) AS memberships;

-- Each total includes its root. Expect 29, 27, 25, 21, 28 by root ID.
WITH RECURSIVE tree AS (
  SELECT category_id, category_id AS root_id, 1 AS depth
  FROM categories WHERE parent_category_id IS NULL
  UNION ALL
  SELECT c.category_id, t.root_id, t.depth + 1
  FROM categories c JOIN tree t ON c.parent_category_id = t.category_id
)
SELECT r.name, COUNT(*) AS nodes, MAX(t.depth) AS max_depth
FROM tree t JOIN categories r ON r.category_id = t.root_id
GROUP BY r.category_id, r.name ORDER BY r.category_id;

-- Expect zero missing links and no sibling duplicates.
SELECT COUNT(*) AS missing_primary_links
FROM products p LEFT JOIN product_categories pc
ON pc.product_id = p.product_id AND pc.category_id = p.category_id
WHERE pc.product_id IS NULL;
SELECT parent_category_id, name, COUNT(*) AS copies FROM categories
GROUP BY parent_category_id, name HAVING COUNT(*) > 1;

-- Three fragrance parents, each with its own Eau de Parfum ID.
SELECT g.name, c.category_id FROM categories c JOIN categories g
ON g.category_id = c.parent_category_id WHERE c.name = 'Eau de Parfum';
```

Refresh the browser. Check all five dropdowns, both generic links below
Brushes & Tools, breadcrumbs, an empty leaf and mobile expansion.

## Recovery

Trigger DDL commits independently. On any failure keep writers paused.
If still connected with uncommitted DML, issue ROLLBACK and disconnect.
Check the category count and SHOW TRIGGERS in a new administrative session.

- With 50 rows and the original six triggers, the old taxonomy remains.
  Auto-increment gaps after rollback are harmless.
- With v002_guard present, ensure the original category_parent_update rule
  is active first. If missing, recreate it from the saved SHOW CREATE TRIGGER
  with its original definer and settings. Only once verified, retire the
  extra guard using the final DROP TRIGGER v002_guard statement in 002.
  Do not rerun the entire file to repair trigger DDL.
- With 130 rows, COMMIT already succeeded. Verify before deciding whether
  to retain the expansion. For a full rollback or an unexpected state,
  restore the backup into an empty vignette schema on an isolated recovery
  instance, verify the 50 rows, IDs, memberships and six triggers, then
  arrange a controlled DBA cutover. Never import over populated tables.
  Keep the current database intact until the restored copy is verified.
  Reconcile later writes before switching if writers have resumed.

Example on the isolated recovery host with an existing empty schema:

```bat
mysql -h RECOVERY_HOST -u ADMIN -p vignette < backups\before_002.sql
```
