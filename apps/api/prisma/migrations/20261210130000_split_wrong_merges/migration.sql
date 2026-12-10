-- Splits merges that joined two different products (another flavour, glass vs plastic,
-- white vs green onion). Same steps as admin "Birlashtirilganlar" → ajratish: the merged-away
-- product comes back from its saved copy and its store prices move back to it.

-- LA KUBA anorli ↔ oddiy LA KUBA
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_an_14448')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_an_14448') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14448' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_an_14448'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_14448');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_an_14448' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_14448');

-- Rich mango shisha ↔ PET
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_an_13846')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_an_13846') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13846' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_an_13846'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_13846');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_an_13846' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_13846');

-- YETI dyushes ↔ oddiy YETI
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_an_23388')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_an_23388') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23388' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_an_23388'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_23388');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_an_23388' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_23388');

-- Magnat Gold qaymoqli ↔ Magnat Gold Caramel
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_an_22110')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_an_22110') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22110' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_an_22110'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_22110');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_an_22110' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'an_22110');

-- Coca-Cola 0,33 ↔ Coca-Cola Cherry 0,33
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_bs_21379')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_bs_21379') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21379' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_bs_21379'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_21379');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_bs_21379' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_21379');

-- Coca-Cola Zero Caffeine ↔ Coca-Cola Zero
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_bs_21996')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_bs_21996') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21996' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_bs_21996'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_21996');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_bs_21996' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_21996');

-- Хрутка Duo ↔ oddiy Хрутка
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_bs_11103')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_bs_11103') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11103' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_bs_11103'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_11103');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_bs_11103' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_11103');

-- Oq piyoz ↔ ko'k piyoz
INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (SELECT "product"::json FROM "ProductMerge" WHERE "id" = 'mg_bs_12903')) WHERE EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg_bs_12903') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12903' WHERE "id" = ANY(string_to_array((SELECT "priceIds" FROM "ProductMerge" WHERE "id" = 'mg_bs_12903'), ',')) AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_12903');
DELETE FROM "ProductMerge" WHERE "id" = 'mg_bs_12903' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_12903');
