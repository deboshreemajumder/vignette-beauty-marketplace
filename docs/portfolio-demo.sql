-- Optional fixture for a NEW disposable portfolio installation only.
-- Use after schema, seed, 003 guest checkout and 004 gallery. No production data.
-- The procedure checks the seed before DDL (which commits independently).
USE vignette;
DELIMITER //
CREATE PROCEDURE prepare_portfolio_fixture()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    IF (SELECT COUNT(*) FROM products) <> 60
       OR (SELECT COUNT(*) FROM product_variants) <> 177
       OR (SELECT COUNT(*) FROM product_images) <> 6
       OR EXISTS (SELECT 1 FROM customers)
       OR EXISTS (SELECT 1 FROM orders)
       OR EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema=DATABASE() AND table_name='product_variants' AND column_name='is_active')
       OR NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema=DATABASE() AND table_name='product_images' AND column_name='variant_id') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Expected a fresh seeded demo after 003 and 004';
    END IF;

    ALTER TABLE product_variants ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE;
    START TRANSACTION;
    UPDATE products SET name='Nutritive Bain Satin Riche',
        description='A creamy, foaming shampoo for dry to very dry hair. It cleanses while replenishing moisture and leaves hair feeling soft and light.'
        WHERE name='Nutritive Bain Satin';
    UPDATE products SET name='Nutritive Masquintense Riche',
        description='A thick, nourishing rinse-out mask for dry, medium to thick hair. It softens the lengths and ends and adds shine without sacrificing movement.'
        WHERE name='Nutritive Masquintense';
    UPDATE product_variants SET is_active=FALSE WHERE sku='KE-MQ-75';
    UPDATE product_variants SET price=CASE sku WHEN 'KE-BS-250' THEN 2900
        WHEN 'KE-BS-500' THEN 4950 WHEN 'KE-MQ-200' THEN 3950 END
        WHERE sku IN ('KE-BS-250','KE-BS-500','KE-MQ-200');
    UPDATE product_variants SET sku='RH-GM-50', size_label='50 ml' WHERE sku='RH-GM-65';
    UPDATE product_variants SET sku='RH-GM-124', size_label='124 ml' WHERE sku='RH-GM-140';
    UPDATE product_variants SET sku='IL-ST-15', shade_name='Porto Covo', shade_hex='#864A24'
        WHERE sku='IL-ST-05';

    -- Anonymous, numbered illustrations. No photo URLs or data exports.
    INSERT INTO product_images (product_id,variant_id,image_url,alt_text,sort_order)
    WITH RECURSIVE positions(n) AS (
        SELECT 1 UNION ALL SELECT n+1 FROM positions WHERE n<5
    ), shared (sku,views) AS (
        SELECT 'RB-BL-01',2 UNION ALL SELECT 'CT-MR-01',4 UNION ALL SELECT 'IL-ST-01',2
        UNION ALL SELECT 'DI-FF-01',2 UNION ALL SELECT 'EL-DW-01',3 UNION ALL SELECT 'FB-PF-01',2
        UNION ALL SELECT 'NA-RC-01',1 UNION ALL SELECT 'DI-SC-01',1 UNION ALL SELECT 'NA-BL-01',4
        UNION ALL SELECT 'BB-CL-01',1 UNION ALL SELECT 'MA-SM-01',3 UNION ALL SELECT 'YS-RP-01',3
        UNION ALL SELECT 'CT-HF-01',4 UNION ALL SELECT 'RB-MB-01',4 UNION ALL SELECT 'FB-GB-01',4
        UNION ALL SELECT 'RH-GM-50',1 UNION ALL SELECT 'CL-MS-15',3 UNION ALL SELECT 'EL-AN-20',5
        UNION ALL SELECT 'LA-AG-30',3 UNION ALL SELECT 'CT-MC-15',3 UNION ALL SELECT 'CL-TD-30',3
        UNION ALL SELECT 'BB-FB-15',4 UNION ALL SELECT 'DI-CT-30',1 UNION ALL SELECT 'LA-TC-200',2
        UNION ALL SELECT 'DI-JA-30',2 UNION ALL SELECT 'YS-LI-30',2 UNION ALL SELECT 'LA-LV-30',1
        UNION ALL SELECT 'CL-HA-30',3 UNION ALL SELECT 'YS-BO-30',2 UNION ALL SELECT 'MO-CD-75',1
        UNION ALL SELECT 'DI-SA-60',1
    ), slots (pid,vid,label,seq) AS (
        SELECT product_id,variant_id,CONCAT('Demo variant ',sku),1 FROM product_variants
        WHERE is_active=1 AND sku NOT IN ('EL-AN-20','EL-AN-30','EL-AN-50','LA-TC-200','LA-TC-400',
            'MR-RO-30','MR-RO-50','MR-RO-100','CL-HA-30','CL-HA-50','CL-HA-100','MO-CD-75','MO-CD-250','AL-PB-1')
        UNION ALL SELECT product_id,variant_id,'Refill pouch shown separately. Demo only.',2
            FROM product_variants WHERE sku='KE-BS-500'
        UNION ALL SELECT v.product_id,NULL,CONCAT('Shared demo image ',n),10+n
            FROM shared s JOIN product_variants v ON s.sku=v.sku JOIN positions ON n<=s.views
    )
    SELECT pid,vid,CONCAT('/assets/images/demo-',ROW_NUMBER() OVER (ORDER BY pid,seq,vid),'.svg'),label,seq
    FROM slots;

    IF (SELECT COUNT(*) FROM product_images)<>246
       OR (SELECT COUNT(DISTINCT variant_id) FROM product_images)<>162
       OR (SELECT COUNT(*) FROM product_variants WHERE is_active=1)<>176
       OR EXISTS (SELECT 1 FROM product_variants v WHERE v.is_active=1 AND NOT EXISTS
           (SELECT 1 FROM product_images i WHERE i.product_id=v.product_id
            AND (i.variant_id IS NULL OR i.variant_id=v.variant_id))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Demo fixture failed verification';
    END IF;
    COMMIT;
END//
DELIMITER ;
CALL prepare_portfolio_fixture();
DROP PROCEDURE prepare_portfolio_fixture;
