-- Splits two seventh-pass merges back apart after a re-check: the variant is not the same.
-- Mirrors undoMerge in src/import/dedupe.ts. Safe to re-run: every step needs the ProductMerge row.

-- Bo'tqa Nestle supreme <- Nestle NAN 3 Supreme 400 g (porridge vs formula, stage unclear)
INSERT INTO "Product" SELECT r.* FROM "ProductMerge" m, json_populate_record(NULL::"Product", m."product"::json) r WHERE m."id" = 'mgx7_p_55b844be3c4a41dcacf1' ON CONFLICT ("id") DO NOTHING;
UPDATE "PriceHistory" SET "productId" = 'p_55b844be3c4a41dcacf1' WHERE "productId" = 'an_19320' AND "storeId" IN (SELECT p."storeId" FROM "Price" p, "ProductMerge" m WHERE m."id" = 'mgx7_p_55b844be3c4a41dcacf1' AND p."productId" = 'an_19320' AND p."id" = ANY(string_to_array(m."priceIds", ',')));
UPDATE "Price" SET "productId" = 'p_55b844be3c4a41dcacf1' WHERE "productId" = 'an_19320' AND "id" IN (SELECT unnest(string_to_array(m."priceIds", ',')) FROM "ProductMerge" m WHERE m."id" = 'mgx7_p_55b844be3c4a41dcacf1') AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'p_55b844be3c4a41dcacf1');
DELETE FROM "ProductMerge" WHERE "id" = 'mgx7_p_55b844be3c4a41dcacf1' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'p_55b844be3c4a41dcacf1');

-- 7Up 449 g <- 7up moxito 0.449 L (plain vs mojito flavour)
INSERT INTO "Product" SELECT r.* FROM "ProductMerge" m, json_populate_record(NULL::"Product", m."product"::json) r WHERE m."id" = 'mgx7_p_0f424cb5fddf4149baf4' ON CONFLICT ("id") DO NOTHING;
UPDATE "PriceHistory" SET "productId" = 'p_0f424cb5fddf4149baf4' WHERE "productId" = 'zl_22544' AND "storeId" IN (SELECT p."storeId" FROM "Price" p, "ProductMerge" m WHERE m."id" = 'mgx7_p_0f424cb5fddf4149baf4' AND p."productId" = 'zl_22544' AND p."id" = ANY(string_to_array(m."priceIds", ',')));
UPDATE "Price" SET "productId" = 'p_0f424cb5fddf4149baf4' WHERE "productId" = 'zl_22544' AND "id" IN (SELECT unnest(string_to_array(m."priceIds", ',')) FROM "ProductMerge" m WHERE m."id" = 'mgx7_p_0f424cb5fddf4149baf4') AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'p_0f424cb5fddf4149baf4');
DELETE FROM "ProductMerge" WHERE "id" = 'mgx7_p_0f424cb5fddf4149baf4' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'p_0f424cb5fddf4149baf4');
