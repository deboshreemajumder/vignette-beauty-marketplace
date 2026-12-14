-- Review only. Existing images stay shared. The lowest sort_order is the card
-- image and the first image within each variant is its main photograph.
ALTER TABLE product_variants
    ADD UNIQUE KEY uq_gallery_variant (product_id, variant_id);

ALTER TABLE product_images
    ADD COLUMN variant_id INT UNSIGNED NULL,
    ADD CONSTRAINT fk_gallery_variant FOREIGN KEY (product_id, variant_id)
        REFERENCES product_variants (product_id, variant_id);
