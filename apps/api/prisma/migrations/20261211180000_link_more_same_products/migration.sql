-- Same product in two stores that the name rules missed (Cyrillic vs Latin spelling, store abbreviations,
-- extra words). Found by comparing name words and pack size across stores, each pair checked by hand.

-- Nescafe, Clas кофнатраст гр пакет 12х34 g й19 → Nescafe, Clas кофнатраст гр пакет 12x34 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_11814', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11814' AND b."id" = 'zl_10130'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11814' AND y."productId" = 'zl_10130') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10130' WHERE "productId" = 'bs_11814' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11814');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11814' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11814') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10130');
UPDATE "CartItem" SET "productId" = 'zl_10130' WHERE "productId" = 'bs_11814' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11814');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10130' AND a."id" = 'bs_11814' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11814');
DELETE FROM "Product" WHERE "id" = 'bs_11814' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11814');

-- Тушеная говядина Ansor Кора ж/б 325 g → Ansor говядина тушеная 325 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_11281', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11281' AND b."id" = 'zl_21056'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11281' AND y."productId" = 'zl_21056') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21056' WHERE "productId" = 'bs_11281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11281');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11281') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21056');
UPDATE "CartItem" SET "productId" = 'zl_21056' WHERE "productId" = 'bs_11281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11281');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21056' AND a."id" = 'bs_11281' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11281');
DELETE FROM "Product" WHERE "id" = 'bs_11281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11281');

-- As Soliyev pirojnoe, assorti, qutida → A soliyev karobka pirojniy assorti
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_19208', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19208' AND b."id" = 'bs_20080'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19208' AND y."productId" = 'bs_20080') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20080' WHERE "productId" = 'an_19208' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19208');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19208' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19208') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20080');
UPDATE "CartItem" SET "productId" = 'bs_20080' WHERE "productId" = 'an_19208' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19208');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20080' AND a."id" = 'an_19208' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19208');
DELETE FROM "Product" WHERE "id" = 'an_19208' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19208');

-- Бритв.станок Жиллет Блу3 плюс Comfort Проктер, 1 dona → Бритв.станок Gillette Блу3 плюс комфорт Проктер, 1 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_11566', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11566' AND b."id" = 'zl_16017'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11566' AND y."productId" = 'zl_16017') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16017' WHERE "productId" = 'bs_11566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11566');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11566') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16017');
UPDATE "CartItem" SET "productId" = 'zl_16017' WHERE "productId" = 'bs_11566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11566');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16017' AND a."id" = 'bs_11566' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11566');
DELETE FROM "Product" WHERE "id" = 'bs_11566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11566');

-- Кубаночка Cola Orange → Storm kubanochka cola & orange
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_10337', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10337' AND b."id" = 'zn_r3985'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10337' AND y."productId" = 'zn_r3985') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3985' WHERE "productId" = 'bs_10337' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10337');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10337' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10337') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3985');
UPDATE "CartItem" SET "productId" = 'zn_r3985' WHERE "productId" = 'bs_10337' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10337');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3985' AND a."id" = 'bs_10337' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10337');
DELETE FROM "Product" WHERE "id" = 'bs_10337' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10337');

-- Crystal qo'lda yuvish uchun kir yuvish kukuni, limon ifori 250 g → Кир ювиш кукуни (қўлда ювиш учун) Crystal Кир ювиш кукуни қўлда ювиш учун ифори Альп софлиги Полипропилен пакет 250 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_23524', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23524' AND b."id" = 'bs_20445'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23524' AND y."productId" = 'bs_20445') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20445' WHERE "productId" = 'an_23524' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23524');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23524' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23524') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20445');
UPDATE "CartItem" SET "productId" = 'bs_20445' WHERE "productId" = 'an_23524' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23524');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20445' AND a."id" = 'an_23524' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23524');
DELETE FROM "Product" WHERE "id" = 'an_23524' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23524');

-- Masha Kasha shakarli sutli quruq bolalar bo'tqasi 0,4 kg → Маша Каша Шакар билан сутли болалар бўтқаси, Истеъмол қутиси 0,4 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_17928', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_17928' AND b."id" = 'zl_21840'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_17928' AND y."productId" = 'zl_21840') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21840' WHERE "productId" = 'an_17928' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17928');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_17928' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17928') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21840');
UPDATE "CartItem" SET "productId" = 'zl_21840' WHERE "productId" = 'an_17928' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17928');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21840' AND a."id" = 'an_17928' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17928');
DELETE FROM "Product" WHERE "id" = 'an_17928' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17928');

-- Richard bl.tea 25*1,5 g limon → Richard Bl.Tea 25x1.5 g Limon
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_20494', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_20494' AND b."id" = 'zl_20531'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_20494' AND y."productId" = 'zl_20531') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20531' WHERE "productId" = 'bs_20494' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20494');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_20494' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20494') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20531');
UPDATE "CartItem" SET "productId" = 'zl_20531' WHERE "productId" = 'bs_20494' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20494');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20531' AND a."id" = 'bs_20494' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20494');
DELETE FROM "Product" WHERE "id" = 'bs_20494' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20494');

-- Универсальное мыло Оливиа лимон фреш, штуч4780023587103 → Универсальное мыло Olivia лимон фреш, штуч
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_10680', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10680' AND b."id" = 'zl_15671'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10680' AND y."productId" = 'zl_15671') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15671' WHERE "productId" = 'bs_10680' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10680');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10680' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10680') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15671');
UPDATE "CartItem" SET "productId" = 'zl_15671' WHERE "productId" = 'bs_10680' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10680');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15671' AND a."id" = 'bs_10680' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10680');
DELETE FROM "Product" WHERE "id" = 'bs_10680' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10680');

-- Весна детс.мыло малышам с рождения 90 g → Весна Малышам детское мыло с рождения 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_10634', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10634' AND b."id" = 'zl_11995'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10634' AND y."productId" = 'zl_11995') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11995' WHERE "productId" = 'bs_10634' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10634');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10634' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10634') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11995');
UPDATE "CartItem" SET "productId" = 'zl_11995' WHERE "productId" = 'bs_10634' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10634');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11995' AND a."id" = 'bs_10634' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10634');
DELETE FROM "Product" WHERE "id" = 'bs_10634' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10634');

-- Splat Professional Sensitive o'rtacha tish cho'tkasi, 1 dona → Splat Professional sensitive medium 1 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_17916', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_17916' AND b."id" = 'bs_20633'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_17916' AND y."productId" = 'bs_20633') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20633' WHERE "productId" = 'an_17916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17916');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_17916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17916') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20633');
UPDATE "CartItem" SET "productId" = 'bs_20633' WHERE "productId" = 'an_17916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17916');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20633' AND a."id" = 'an_17916' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17916');
DELETE FROM "Product" WHERE "id" = 'an_17916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17916');

-- Губки для посуды Lemonmoon абрикос ART.L013 5 dona → Губки для посуды Lemon Moon абрикос ART.L013 5 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_13391', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13391' AND b."id" = 'zl_19212'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13391' AND y."productId" = 'zl_19212') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19212' WHERE "productId" = 'bs_13391' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13391');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13391' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13391') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19212');
UPDATE "CartItem" SET "productId" = 'zl_19212' WHERE "productId" = 'bs_13391' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13391');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19212' AND a."id" = 'bs_13391' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13391');
DELETE FROM "Product" WHERE "id" = 'bs_13391' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13391');

-- KOPUM PLUS СТИР.ПОРОШОК 3 КГ → Kopum plus korea poroshok 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_zn_r2785', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r2785' AND b."id" = 'zl_16923'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r2785' AND y."productId" = 'zl_16923') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16923' WHERE "productId" = 'zn_r2785' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r2785');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r2785' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r2785') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16923');
UPDATE "CartItem" SET "productId" = 'zl_16923' WHERE "productId" = 'zn_r2785' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r2785');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16923' AND a."id" = 'zn_r2785' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r2785');
DELETE FROM "Product" WHERE "id" = 'zn_r2785' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r2785');

-- IMPRA choy kg → Impra qora choy kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_zn_r6633', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r6633' AND b."id" = 'zl_14855'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r6633' AND y."productId" = 'zl_14855') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14855' WHERE "productId" = 'zn_r6633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r6633');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r6633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r6633') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14855');
UPDATE "CartItem" SET "productId" = 'zl_14855' WHERE "productId" = 'zn_r6633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r6633');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14855' AND a."id" = 'zn_r6633' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r6633');
DELETE FROM "Product" WHERE "id" = 'zn_r6633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r6633');

-- Kopum plus 9 kg → Kopum 9 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_20979', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_20979' AND b."id" = 'zl_21242'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_20979' AND y."productId" = 'zl_21242') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21242' WHERE "productId" = 'bs_20979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20979');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_20979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20979') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21242');
UPDATE "CartItem" SET "productId" = 'zl_21242' WHERE "productId" = 'bs_20979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20979');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21242' AND a."id" = 'bs_20979' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20979');
DELETE FROM "Product" WHERE "id" = 'bs_20979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20979');

-- Шоколадли батончик Mars Шоколад 50 g фл/п → Mars Шоколад 50 g фл/п
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_13966', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13966' AND b."id" = 'zl_21628'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13966' AND y."productId" = 'zl_21628') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21628' WHERE "productId" = 'bs_13966' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13966');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13966' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13966') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21628');
UPDATE "CartItem" SET "productId" = 'zl_21628' WHERE "productId" = 'bs_13966' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13966');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21628' AND a."id" = 'bs_13966' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13966');
DELETE FROM "Product" WHERE "id" = 'bs_13966' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13966');

-- Хамиртуруш Bakerdream 500 g → Bakerdream 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_13953', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13953' AND b."id" = 'zl_22225'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13953' AND y."productId" = 'zl_22225') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22225' WHERE "productId" = 'bs_13953' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13953');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13953' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13953') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22225');
UPDATE "CartItem" SET "productId" = 'zl_22225' WHERE "productId" = 'bs_13953' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13953');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22225' AND a."id" = 'bs_13953' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13953');
DELETE FROM "Product" WHERE "id" = 'bs_13953' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13953');

-- Пакеты для мусора Lemonmoon 10 dona APT.LT6016S → Пакеты для мусора Lemon Moon 10 dona APT.LT6016S
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_13738', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13738' AND b."id" = 'zl_21994'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13738' AND y."productId" = 'zl_21994') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21994' WHERE "productId" = 'bs_13738' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13738');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13738' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13738') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21994');
UPDATE "CartItem" SET "productId" = 'zl_21994' WHERE "productId" = 'bs_13738' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13738');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21994' AND a."id" = 'bs_13738' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13738');
DELETE FROM "Product" WHERE "id" = 'bs_13738' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13738');

-- Pepsi, пэт бутылка 2,25 l → Pepsi FS пэт бутилка 2,25 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_12624', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12624' AND b."id" = 'zl_22927'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12624' AND y."productId" = 'zl_22927') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22927' WHERE "productId" = 'bs_12624' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12624');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12624' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12624') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22927');
UPDATE "CartItem" SET "productId" = 'zl_22927' WHERE "productId" = 'bs_12624' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12624');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22927' AND a."id" = 'bs_12624' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12624');
DELETE FROM "Product" WHERE "id" = 'bs_12624' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12624');

-- Сода пищевая 500 g → Soda 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_12065', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12065' AND b."id" = 'zl_22432'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12065' AND y."productId" = 'zl_22432') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22432' WHERE "productId" = 'bs_12065' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12065');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12065' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12065') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22432');
UPDATE "CartItem" SET "productId" = 'zl_22432' WHERE "productId" = 'bs_12065' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12065');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22432' AND a."id" = 'bs_12065' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12065');
DELETE FROM "Product" WHERE "id" = 'bs_12065' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12065');

-- Chococream, пластик челак 400 g → Chococream 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_11729', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11729' AND b."id" = 'zl_19917'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11729' AND y."productId" = 'zl_19917') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19917' WHERE "productId" = 'bs_11729' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11729');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11729' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11729') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19917');
UPDATE "CartItem" SET "productId" = 'zl_19917' WHERE "productId" = 'bs_11729' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11729');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19917' AND a."id" = 'bs_11729' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11729');
DELETE FROM "Product" WHERE "id" = 'bs_11729' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11729');

-- Nestle Nestogen 3 300 g → Nestogen 3 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_24277', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_24277' AND b."id" = 'zl_22976'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_24277' AND y."productId" = 'zl_22976') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22976' WHERE "productId" = 'an_24277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_24277');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_24277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_24277') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22976');
UPDATE "CartItem" SET "productId" = 'zl_22976' WHERE "productId" = 'an_24277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_24277');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22976' AND a."id" = 'an_24277' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_24277');
DELETE FROM "Product" WHERE "id" = 'an_24277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_24277');

-- Svalya eritilgan pishloq, doira shaklida 125 g → Сваля Сливочный плавленый сыр 125 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_23309', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23309' AND b."id" = 'zl_21682'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23309' AND y."productId" = 'zl_21682') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21682' WHERE "productId" = 'an_23309' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23309');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23309' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23309') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21682');
UPDATE "CartItem" SET "productId" = 'zl_21682' WHERE "productId" = 'an_23309' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23309');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21682' AND a."id" = 'an_23309' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23309');
DELETE FROM "Product" WHERE "id" = 'an_23309' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23309');

-- Nestle Coffee Mate 400 g → Coffee mate quruq sut 400 g Nestle
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_20053', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_20053' AND b."id" = 'bs_11141'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_20053' AND y."productId" = 'bs_11141') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11141' WHERE "productId" = 'an_20053' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_20053');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_20053' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_20053') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11141');
UPDATE "CartItem" SET "productId" = 'bs_11141' WHERE "productId" = 'an_20053' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_20053');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11141' AND a."id" = 'an_20053' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_20053');
DELETE FROM "Product" WHERE "id" = 'an_20053' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_20053');

-- Kinder Surprise Maxi Miraculous 100 g → Kinder Шоколад Kinder Surpriсe Maxi 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_19795', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19795' AND b."id" = 'zl_22921'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19795' AND y."productId" = 'zl_22921') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22921' WHERE "productId" = 'an_19795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19795');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19795') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22921');
UPDATE "CartItem" SET "productId" = 'zl_22921' WHERE "productId" = 'an_19795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19795');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22921' AND a."id" = 'an_19795' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19795');
DELETE FROM "Product" WHERE "id" = 'an_19795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19795');

-- Shukrona Praga torti, banan va o'rikli → Прага Торт Shukrona с Начинкой Абрикоса
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_19682', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19682' AND b."id" = 'bs_13550'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19682' AND y."productId" = 'bs_13550') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13550' WHERE "productId" = 'an_19682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19682');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19682') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13550');
UPDATE "CartItem" SET "productId" = 'bs_13550' WHERE "productId" = 'an_19682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19682');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13550' AND a."id" = 'an_19682' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19682');
DELETE FROM "Product" WHERE "id" = 'an_19682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19682');

-- Yashkino olma ichlikli mini Gollandiya pirogi 360 g → Яшкино мини-пай голландский с яблочной начинкой 12 dona 360 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_19652', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19652' AND b."id" = 'zl_20794'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19652' AND y."productId" = 'zl_20794') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20794' WHERE "productId" = 'an_19652' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19652');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19652' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19652') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20794');
UPDATE "CartItem" SET "productId" = 'zl_20794' WHERE "productId" = 'an_19652' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19652');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20794' AND a."id" = 'an_19652' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19652');
DELETE FROM "Product" WHERE "id" = 'an_19652' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19652');

-- Riga Gold shprot, yog'da 240 g → Кылка в Масле Riga Gold 240 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_19570', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19570' AND b."id" = 'bs_11236'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19570' AND y."productId" = 'bs_11236') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11236' WHERE "productId" = 'an_19570' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19570');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19570' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19570') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11236');
UPDATE "CartItem" SET "productId" = 'bs_11236' WHERE "productId" = 'an_19570' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19570');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11236' AND a."id" = 'an_19570' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19570');
DELETE FROM "Product" WHERE "id" = 'an_19570' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19570');

-- Bavi 3 kg → Bavi poroshok 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_18862', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_18862' AND b."id" = 'zl_22747'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_18862' AND y."productId" = 'zl_22747') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22747' WHERE "productId" = 'an_18862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18862');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_18862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18862') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22747');
UPDATE "CartItem" SET "productId" = 'zl_22747' WHERE "productId" = 'an_18862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18862');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22747' AND a."id" = 'an_18862' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18862');
DELETE FROM "Product" WHERE "id" = 'an_18862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18862');

-- Senator Parliament arabika qahvasi 90 g → Senator Parliament Arabica kofe 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_18038', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_18038' AND b."id" = 'zl_20507'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_18038' AND y."productId" = 'zl_20507') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20507' WHERE "productId" = 'an_18038' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18038');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_18038' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18038') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20507');
UPDATE "CartItem" SET "productId" = 'zl_20507' WHERE "productId" = 'an_18038' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18038');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20507' AND a."id" = 'an_18038' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18038');
DELETE FROM "Product" WHERE "id" = 'an_18038' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_18038');

-- Aroma kir yuvish kukuni 1,5 kg → Aroma 1.5 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_17504', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_17504' AND b."id" = 'zl_22298'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_17504' AND y."productId" = 'zl_22298') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22298' WHERE "productId" = 'an_17504' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17504');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_17504' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17504') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22298');
UPDATE "CartItem" SET "productId" = 'zl_22298' WHERE "productId" = 'an_17504' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17504');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22298' AND a."id" = 'an_17504' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17504');
DELETE FROM "Product" WHERE "id" = 'an_17504' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17504');

-- Aroma kir yuvish kukuni 3 kg → Aroma 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_17503', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_17503' AND b."id" = 'zl_22299'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_17503' AND y."productId" = 'zl_22299') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22299' WHERE "productId" = 'an_17503' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17503');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_17503' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17503') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22299');
UPDATE "CartItem" SET "productId" = 'zl_22299' WHERE "productId" = 'an_17503' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17503');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22299' AND a."id" = 'an_17503' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17503');
DELETE FROM "Product" WHERE "id" = 'an_17503' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_17503');

-- Пакеты для мусора Galaktika 70* 90 20 dona → Пакеты для мусора - Galaktika - 70x90 20 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_20882', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_20882' AND b."id" = 'zl_21749'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_20882' AND y."productId" = 'zl_21749') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21749' WHERE "productId" = 'bs_20882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20882');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_20882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20882') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21749');
UPDATE "CartItem" SET "productId" = 'zl_21749' WHERE "productId" = 'bs_20882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20882');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21749' AND a."id" = 'bs_20882' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20882');
DELETE FROM "Product" WHERE "id" = 'bs_20882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20882');

-- Tanho кетчуп томатный сладкый 460 g → Tanho ketchup 460 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_20676', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_20676' AND b."id" = 'zl_22742'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_20676' AND y."productId" = 'zl_22742') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22742' WHERE "productId" = 'bs_20676' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20676');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_20676' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20676') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22742');
UPDATE "CartItem" SET "productId" = 'zl_22742' WHERE "productId" = 'bs_20676' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20676');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22742' AND a."id" = 'bs_20676' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20676');
DELETE FROM "Product" WHERE "id" = 'bs_20676' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_20676');

-- Imkon Plyus Doda qaymoqli vanilli muzqaymoq, malina jemli, vafli konusda 140 g → Қадоқланган музқаймоқ Imkon Plyus Doda қаймоқли ваниль таъмли олчали жем билан вафлили конусда Полипропилен пакет 140 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_22383', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_22383' AND b."id" = 'zl_19385'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_22383' AND y."productId" = 'zl_19385') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19385' WHERE "productId" = 'an_22383' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22383');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_22383' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22383') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19385');
UPDATE "CartItem" SET "productId" = 'zl_19385' WHERE "productId" = 'an_22383' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22383');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19385' AND a."id" = 'an_22383' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22383');
DELETE FROM "Product" WHERE "id" = 'an_22383' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22383');

-- Lactel sariyog' 82,5% 200 g → Lactel maslo 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_13110', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_13110' AND b."id" = 'zl_22870'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_13110' AND y."productId" = 'zl_22870') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22870' WHERE "productId" = 'an_13110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_13110');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_13110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_13110') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22870');
UPDATE "CartItem" SET "productId" = 'zl_22870' WHERE "productId" = 'an_13110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_13110');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22870' AND a."id" = 'an_13110' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_13110');
DELETE FROM "Product" WHERE "id" = 'an_13110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_13110');

-- Coca-Cola gazlangan ichimlik 2 L → Coca-Cola, ПЭТ бутилка 2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_11716', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11716' AND b."id" = 'zl_11351'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11716' AND y."productId" = 'zl_11351') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11351' WHERE "productId" = 'an_11716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11716');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11716') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11351');
UPDATE "CartItem" SET "productId" = 'zl_11351' WHERE "productId" = 'an_11716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11716');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11351' AND a."id" = 'an_11716' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11716');
DELETE FROM "Product" WHERE "id" = 'an_11716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11716');

-- Ermak tuzlangan pista mag'zi 55 g → Ermak, тузланган, Полиэтилен пакет 55 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_10168', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_10168' AND b."id" = 'zl_13743'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_10168' AND y."productId" = 'zl_13743') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13743' WHERE "productId" = 'an_10168' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_10168');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_10168' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_10168') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13743');
UPDATE "CartItem" SET "productId" = 'zl_13743' WHERE "productId" = 'an_10168' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_10168');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13743' AND a."id" = 'an_10168' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_10168');
DELETE FROM "Product" WHERE "id" = 'an_10168' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_10168');

-- Colgate, зиг заг ўртача қаттиқ кўмир пушти, 1 dona → Colgate, зиг заг ўртача қаттиқ кўмир
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_10609', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10609' AND b."id" = 'zl_11643'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10609' AND y."productId" = 'zl_11643') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11643' WHERE "productId" = 'bs_10609' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10609');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10609' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10609') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11643');
UPDATE "CartItem" SET "productId" = 'zl_11643' WHERE "productId" = 'bs_10609' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10609');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11643' AND a."id" = 'bs_10609' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10609');
DELETE FROM "Product" WHERE "id" = 'bs_10609' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10609');

-- Затея 1,8лт → Масло Подсолнечное Затея 1,8 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_zn_r5426', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r5426' AND b."id" = 'zl_12747'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r5426' AND y."productId" = 'zl_12747') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12747' WHERE "productId" = 'zn_r5426' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r5426');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r5426' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r5426') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12747');
UPDATE "CartItem" SET "productId" = 'zl_12747' WHERE "productId" = 'zn_r5426' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r5426');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12747' AND a."id" = 'zn_r5426' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r5426');
DELETE FROM "Product" WHERE "id" = 'zn_r5426' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_zn_r5426');

-- Perla vlaj. salfetka 15+2 dona assorti → Perla Vlajnie. Salfetka 15+2 dona Assorti
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_21708', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_21708' AND b."id" = 'zl_22615'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_21708' AND y."productId" = 'zl_22615') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22615' WHERE "productId" = 'bs_21708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21708');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_21708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21708') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22615');
UPDATE "CartItem" SET "productId" = 'zl_22615' WHERE "productId" = 'bs_21708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21708');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22615' AND a."id" = 'bs_21708' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21708');
DELETE FROM "Product" WHERE "id" = 'bs_21708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21708');

-- Cleo parashok 3 kg → Cleo Poroshok 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_21701', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_21701' AND b."id" = 'zl_19501'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_21701' AND y."productId" = 'zl_19501') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19501' WHERE "productId" = 'bs_21701' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21701');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_21701' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21701') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19501');
UPDATE "CartItem" SET "productId" = 'zl_19501' WHERE "productId" = 'bs_21701' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21701');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19501' AND a."id" = 'bs_21701' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21701');
DELETE FROM "Product" WHERE "id" = 'bs_21701' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21701');

-- Momiq tualetnaya bumaga 6 dona → Bumaga "Momiq
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_21367', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_21367' AND b."id" = 'zl_14754'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_21367' AND y."productId" = 'zl_14754') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14754' WHERE "productId" = 'bs_21367' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21367');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_21367' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21367') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14754');
UPDATE "CartItem" SET "productId" = 'zl_14754' WHERE "productId" = 'bs_21367' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21367');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14754' AND a."id" = 'bs_21367' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21367');
DELETE FROM "Product" WHERE "id" = 'bs_21367' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_21367');

-- Dunyo Marojnoe 60 g → Dunyo Muzqaymoq 60 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_13930', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13930' AND b."id" = 'zl_14673'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13930' AND y."productId" = 'zl_14673') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14673' WHERE "productId" = 'bs_13930' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13930');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13930' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13930') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14673');
UPDATE "CartItem" SET "productId" = 'zl_14673' WHERE "productId" = 'bs_13930' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13930');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14673' AND a."id" = 'bs_13930' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13930');
DELETE FROM "Product" WHERE "id" = 'bs_13930' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13930');

-- Sadaf sut, айрон ёғлилиги 2,5%, пластик бутилка 1 l → Sadaf ayron 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_13151', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13151' AND b."id" = 'zl_22761'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13151' AND y."productId" = 'zl_22761') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22761' WHERE "productId" = 'bs_13151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13151');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13151') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22761');
UPDATE "CartItem" SET "productId" = 'zl_22761' WHERE "productId" = 'bs_13151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13151');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22761' AND a."id" = 'bs_13151' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13151');
DELETE FROM "Product" WHERE "id" = 'bs_13151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_13151');

-- Rash Milk saryog' kg → Rash Milk Maslo Kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_12920', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12920' AND b."id" = 'zl_21521'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12920' AND y."productId" = 'zl_21521') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21521' WHERE "productId" = 'bs_12920' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12920');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12920' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12920') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21521');
UPDATE "CartItem" SET "productId" = 'zl_21521' WHERE "productId" = 'bs_12920' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12920');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21521' AND a."id" = 'bs_12920' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12920');
DELETE FROM "Product" WHERE "id" = 'bs_12920' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_12920');

-- Хрутка duo готовый шоколадный завтрак 460 g → Xrutka Дуо 460 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_11103', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11103' AND b."id" = 'zl_10024'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11103' AND y."productId" = 'zl_10024') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10024' WHERE "productId" = 'bs_11103' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11103');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11103' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11103') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10024');
UPDATE "CartItem" SET "productId" = 'zl_10024' WHERE "productId" = 'bs_11103' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11103');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10024' AND a."id" = 'bs_11103' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11103');
DELETE FROM "Product" WHERE "id" = 'bs_11103' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_11103');

-- Duru Hydro pure Aloe Vera 106 g → Tualetnoe milo aloe vera Duru 106 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_10648', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10648' AND b."id" = 'zl_20848'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10648' AND y."productId" = 'zl_20848') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20848' WHERE "productId" = 'bs_10648' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10648');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10648' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10648') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20848');
UPDATE "CartItem" SET "productId" = 'zl_20848' WHERE "productId" = 'bs_10648' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10648');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20848' AND a."id" = 'bs_10648' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10648');
DELETE FROM "Product" WHERE "id" = 'bs_10648' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10648');

-- NAN каша детский 1*2= 600 g → НАН каша детиски 1x2= 600 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_bs_10567', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10567' AND b."id" = 'zl_10257'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10567' AND y."productId" = 'zl_10257') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10257' WHERE "productId" = 'bs_10567' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10567');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10567' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10567') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10257');
UPDATE "CartItem" SET "productId" = 'zl_10257' WHERE "productId" = 'bs_10567' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10567');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10257' AND a."id" = 'bs_10567' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10567');
DELETE FROM "Product" WHERE "id" = 'bs_10567' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_bs_10567');

-- Hayat o'simlik yog'i 5 L → Xayat yog' 5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_23958', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23958' AND b."id" = 'zl_12733'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23958' AND y."productId" = 'zl_12733') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12733' WHERE "productId" = 'an_23958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23958');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23958') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12733');
UPDATE "CartItem" SET "productId" = 'zl_12733' WHERE "productId" = 'an_23958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23958');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12733' AND a."id" = 'an_23958' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23958');
DELETE FROM "Product" WHERE "id" = 'an_23958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23958');

-- Elma Premium Aroma hojatxona qog'ozi, 8 rulon → Туалетная бумага 3х слойная aroma Elma 8
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_23246', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23246' AND b."id" = 'bs_13282'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23246' AND y."productId" = 'bs_13282') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13282' WHERE "productId" = 'an_23246' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23246');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23246' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23246') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13282');
UPDATE "CartItem" SET "productId" = 'bs_13282' WHERE "productId" = 'an_23246' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23246');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13282' AND a."id" = 'an_23246' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23246');
DELETE FROM "Product" WHERE "id" = 'an_23246' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_23246');

-- Kovis Kataloniya vanilli olchali biskvit pirog 400 g → Пирог Бисквитный Kovis Каталонскийванильный малина со сливочным кремом 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_22868', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_22868' AND b."id" = 'bs_21629'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_22868' AND y."productId" = 'bs_21629') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21629' WHERE "productId" = 'an_22868' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22868');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_22868' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22868') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21629');
UPDATE "CartItem" SET "productId" = 'bs_21629' WHERE "productId" = 'an_22868' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22868');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21629' AND a."id" = 'an_22868' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22868');
DELETE FROM "Product" WHERE "id" = 'an_22868' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_22868');

-- Namooro gel 500 ml → Namooro гель для мытья посуды 500 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_21759', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_21759' AND b."id" = 'bs_10317'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_21759' AND y."productId" = 'bs_10317') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10317' WHERE "productId" = 'an_21759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21759');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_21759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21759') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10317');
UPDATE "CartItem" SET "productId" = 'bs_10317' WHERE "productId" = 'an_21759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21759');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10317' AND a."id" = 'an_21759' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21759');
DELETE FROM "Product" WHERE "id" = 'an_21759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21759');

-- Tan gazlangan sutli ichimlik 1 L → Тан Кисломолочный напиток 1 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_21010', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_21010' AND b."id" = 'bs_20323'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_21010' AND y."productId" = 'bs_20323') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20323' WHERE "productId" = 'an_21010' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21010');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_21010' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21010') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20323');
UPDATE "CartItem" SET "productId" = 'bs_20323' WHERE "productId" = 'an_21010' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21010');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20323' AND a."id" = 'an_21010' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21010');
DELETE FROM "Product" WHERE "id" = 'an_21010' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_21010');

-- KitKat Chunky shokolad 41,5 g → Nestle, KitKat 41,5 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_19572', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19572' AND b."id" = 'zl_13929'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19572' AND y."productId" = 'zl_13929') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13929' WHERE "productId" = 'an_19572' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19572');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19572' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19572') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13929');
UPDATE "CartItem" SET "productId" = 'zl_13929' WHERE "productId" = 'an_19572' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19572');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13929' AND a."id" = 'an_19572' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19572');
DELETE FROM "Product" WHERE "id" = 'an_19572' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_19572');

-- Vim avtomat gel 1 L → Vim 1 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_16800', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_16800' AND b."id" = 'bs_10141'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_16800' AND y."productId" = 'bs_10141') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10141' WHERE "productId" = 'an_16800' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_16800');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_16800' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_16800') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10141');
UPDATE "CartItem" SET "productId" = 'bs_10141' WHERE "productId" = 'an_16800' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_16800');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10141' AND a."id" = 'an_16800' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_16800');
DELETE FROM "Product" WHERE "id" = 'an_16800' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_16800');

-- Dobriy Derevenskiye Yablochki sharbat 2 L → Добрый, "Деревенские яблочки" қуйқали олма нектари 2 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_14183', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_14183' AND b."id" = 'bs_10846'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_14183' AND y."productId" = 'bs_10846') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10846' WHERE "productId" = 'an_14183' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14183');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_14183' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14183') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10846');
UPDATE "CartItem" SET "productId" = 'bs_10846' WHERE "productId" = 'an_14183' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14183');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10846' AND a."id" = 'an_14183' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14183');
DELETE FROM "Product" WHERE "id" = 'an_14183' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14183');

-- Bakerdream tez ta'sir qiluvchi xamirturush 500 g → Bakerdream 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_14174', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_14174' AND b."id" = 'zl_22225'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_14174' AND y."productId" = 'zl_22225') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22225' WHERE "productId" = 'an_14174' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14174');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_14174' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14174') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22225');
UPDATE "CartItem" SET "productId" = 'zl_22225' WHERE "productId" = 'an_14174' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14174');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22225' AND a."id" = 'an_14174' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14174');
DELETE FROM "Product" WHERE "id" = 'an_14174' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14174');

-- Kinder Surprise Maxi 100 g → Kinder Шоколад Kinder Surpriсe Maxi 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_14075', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_14075' AND b."id" = 'zl_22921'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_14075' AND y."productId" = 'zl_22921') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22921' WHERE "productId" = 'an_14075' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14075');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_14075' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14075') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22921');
UPDATE "CartItem" SET "productId" = 'zl_22921' WHERE "productId" = 'an_14075' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14075');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22921' AND a."id" = 'an_14075' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14075');
DELETE FROM "Product" WHERE "id" = 'an_14075' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_14075');

-- Dulana pista, yirik → Delona pista yirik
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_12925', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_12925' AND b."id" = 'zl_21299'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_12925' AND y."productId" = 'zl_21299') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21299' WHERE "productId" = 'an_12925' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_12925');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_12925' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_12925') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21299');
UPDATE "CartItem" SET "productId" = 'zl_21299' WHERE "productId" = 'an_12925' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_12925');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21299' AND a."id" = 'an_12925' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_12925');
DELETE FROM "Product" WHERE "id" = 'an_12925' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_12925');

-- Rizq ko'k choy 71, 400 g → Rizq кук чой 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_11747', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11747' AND b."id" = 'zl_10576'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11747' AND y."productId" = 'zl_10576') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10576' WHERE "productId" = 'an_11747' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11747');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11747' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11747') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10576');
UPDATE "CartItem" SET "productId" = 'zl_10576' WHERE "productId" = 'an_11747' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11747');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10576' AND a."id" = 'an_11747' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11747');
DELETE FROM "Product" WHERE "id" = 'an_11747' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11747');

-- ChocoCream shokoladli pasta 300 g → Chococream, 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg7_an_11080', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11080' AND b."id" = 'zl_10011'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11080' AND y."productId" = 'zl_10011') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10011' WHERE "productId" = 'an_11080' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11080');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11080' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11080') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10011');
UPDATE "CartItem" SET "productId" = 'zl_10011' WHERE "productId" = 'an_11080' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11080');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10011' AND a."id" = 'an_11080' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11080');
DELETE FROM "Product" WHERE "id" = 'an_11080' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg7_an_11080');
