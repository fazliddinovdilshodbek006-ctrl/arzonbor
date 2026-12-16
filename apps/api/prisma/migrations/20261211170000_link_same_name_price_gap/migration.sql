-- Same product, same name in two stores, kept apart only because the prices differ by more than 40%.
-- Checked by hand: these are the same item (the price gap is the stores' own pricing).

-- equal: Colgate Optic White Purple Reveal tish pastasi 75 ml → Colgate optic white purple reveal 75 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_an_23711', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23711' AND b."id" = 'bs_21830'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23711' AND y."productId" = 'bs_21830') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21830' WHERE "productId" = 'an_23711' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_23711');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23711' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_23711') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21830');
UPDATE "CartItem" SET "productId" = 'bs_21830' WHERE "productId" = 'an_23711' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_23711');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21830' AND a."id" = 'an_23711' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_23711');
DELETE FROM "Product" WHERE "id" = 'an_23711' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_23711');

-- equal: Tuz 1 kg → Tuz 1 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_an_20964', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_20964' AND b."id" = 'bs_20781'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_20964' AND y."productId" = 'bs_20781') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20781' WHERE "productId" = 'an_20964' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20964');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_20964' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20964') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20781');
UPDATE "CartItem" SET "productId" = 'bs_20781' WHERE "productId" = 'an_20964' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20964');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20781' AND a."id" = 'an_20964' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20964');
DELETE FROM "Product" WHERE "id" = 'an_20964' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20964');

-- equal: Nestle KitKat Festive Friends 65 g → Nestle Kit-Kat Festive Friends 65 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_an_20662', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_20662' AND b."id" = 'zl_22989'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_20662' AND y."productId" = 'zl_22989') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22989' WHERE "productId" = 'an_20662' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20662');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_20662' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20662') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22989');
UPDATE "CartItem" SET "productId" = 'zl_22989' WHERE "productId" = 'an_20662' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20662');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22989' AND a."id" = 'an_20662' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20662');
DELETE FROM "Product" WHERE "id" = 'an_20662' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_20662');

-- equal: Chig'atoy achchiq sous, plastik butilkada 285 g → Кетчуп Chig'atoy Аччиқ Полимер бутилка 285 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_an_19645', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_19645' AND b."id" = 'bs_20138'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_19645' AND y."productId" = 'bs_20138') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20138' WHERE "productId" = 'an_19645' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_19645');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_19645' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_19645') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20138');
UPDATE "CartItem" SET "productId" = 'bs_20138' WHERE "productId" = 'an_19645' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_19645');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20138' AND a."id" = 'an_19645' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_19645');
DELETE FROM "Product" WHERE "id" = 'an_19645' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_19645');

-- equal: Grass Azelit qozon uchun yog'ga qarshi vosita 600 ml → Grass Антижир Азелит Azelit Казан для кухни бытовая химия анти жир 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_an_12478', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_12478' AND b."id" = 'zl_12166'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_12478' AND y."productId" = 'zl_12166') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12166' WHERE "productId" = 'an_12478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_12478');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_12478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_12478') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12166');
UPDATE "CartItem" SET "productId" = 'zl_12166' WHERE "productId" = 'an_12478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_12478');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12166' AND a."id" = 'an_12478' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_12478');
DELETE FROM "Product" WHERE "id" = 'an_12478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_an_12478');

-- equal: Крем-мыло Красота и уход Dove 100 g → Крем-мыло Красота и уход Dove 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_21823', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_21823' AND b."id" = 'zn_r3228'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_21823' AND y."productId" = 'zn_r3228') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3228' WHERE "productId" = 'bs_21823' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_21823');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_21823' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_21823') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3228');
UPDATE "CartItem" SET "productId" = 'zn_r3228' WHERE "productId" = 'bs_21823' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_21823');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3228' AND a."id" = 'bs_21823' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_21823');
DELETE FROM "Product" WHERE "id" = 'bs_21823' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_21823');

-- equal: Viko, Экзотик, Тетра пак 1 l → Viko, eksotik 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_13732', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13732' AND b."id" = 'zn_r2040'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13732' AND y."productId" = 'zn_r2040') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2040' WHERE "productId" = 'bs_13732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_13732');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_13732') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2040');
UPDATE "CartItem" SET "productId" = 'zn_r2040' WHERE "productId" = 'bs_13732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_13732');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2040' AND a."id" = 'bs_13732' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_13732');
DELETE FROM "Product" WHERE "id" = 'bs_13732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_13732');

-- equal: Квас, Очаковский алюминий банка 0,5 l → Квас Очаковский 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_12566', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12566' AND b."id" = 'zn_r998'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12566' AND y."productId" = 'zn_r998') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r998' WHERE "productId" = 'bs_12566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_12566');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_12566') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r998');
UPDATE "CartItem" SET "productId" = 'zn_r998' WHERE "productId" = 'bs_12566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_12566');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r998' AND a."id" = 'bs_12566' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_12566');
DELETE FROM "Product" WHERE "id" = 'bs_12566' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_12566');

-- equal: Сменный блок таблеток от комаров Mosquitall 1 dona → Сменный блок таблеток от комаров MOSQUITALL 1 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_11958', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11958' AND b."id" = 'zn_r4668'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11958' AND y."productId" = 'zn_r4668') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4668' WHERE "productId" = 'bs_11958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11958');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11958') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4668');
UPDATE "CartItem" SET "productId" = 'zn_r4668' WHERE "productId" = 'bs_11958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11958');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4668' AND a."id" = 'bs_11958' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11958');
DELETE FROM "Product" WHERE "id" = 'bs_11958' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11958');

-- equal: Milky Way/Twix/Bounty Crispy 22 g → Milky Way/Twix/Bounty Crispy 22 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_11616', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11616' AND b."id" = 'zn_r7738'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11616' AND y."productId" = 'zn_r7738') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7738' WHERE "productId" = 'bs_11616' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11616');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11616' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11616') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7738');
UPDATE "CartItem" SET "productId" = 'zn_r7738' WHERE "productId" = 'bs_11616' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11616');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7738' AND a."id" = 'bs_11616' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11616');
DELETE FROM "Product" WHERE "id" = 'bs_11616' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11616');

-- equal: Шпроты в масле риж.зол 160 g → Шпроты в масле риж.зол 160 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_11239', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11239' AND b."id" = 'zn_r3259'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11239' AND y."productId" = 'zn_r3259') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3259' WHERE "productId" = 'bs_11239' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11239');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11239' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11239') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3259');
UPDATE "CartItem" SET "productId" = 'zn_r3259' WHERE "productId" = 'bs_11239' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11239');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3259' AND a."id" = 'bs_11239' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11239');
DELETE FROM "Product" WHERE "id" = 'bs_11239' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11239');

-- equal: Вареная Домашный ассорти 430 g с/б → Вареная Домашный ассорти 430 g с/б
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg6_bs_11198', a."id", b."id", a."name", b."name", 'equal', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11198' AND b."id" = 'zn_r3485'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11198' AND y."productId" = 'zn_r3485') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3485' WHERE "productId" = 'bs_11198' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11198');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11198' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11198') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3485');
UPDATE "CartItem" SET "productId" = 'zn_r3485' WHERE "productId" = 'bs_11198' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11198');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3485' AND a."id" = 'bs_11198' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11198');
DELETE FROM "Product" WHERE "id" = 'bs_11198' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg6_bs_11198');
