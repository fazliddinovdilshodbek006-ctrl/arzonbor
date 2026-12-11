-- Bir xil mahsulot, boshqa-boshqa do'konda alohida turgan kartochkalar birlashtiriladi.
-- Ro'yxat Chat A topgan 114 juftdan qo'lda tanlangan: nomi, brendi, hajmi va narxi mos kelganlari.
-- Bir do'konda ikkalasi ham bor juftlar va narxi 2 barobardan ko'p farq qilganlari olinmadi.
-- Har biri "ProductMerge" da yoziladi (admin "Birlashtirilganlar" sahifasidan ajratsa bo'ladi).

-- Panda Bonito oq vafli → Bonito vafli panda
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_16110', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_16110' AND b."id" = 'zl_22292'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_16110' AND y."productId" = 'zl_22292') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22292' WHERE "productId" = 'an_16110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_16110');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_16110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_16110') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22292');
UPDATE "CartItem" SET "productId" = 'zl_22292' WHERE "productId" = 'an_16110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_16110');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22292' AND a."id" = 'an_16110' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_16110');
DELETE FROM "Product" WHERE "id" = 'an_16110' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_16110');

-- Средство для умывания очищ. экстракт лимона для мужчин Хималая, 100 ml → Средство для умывания очищ. экстракт лимона для мужчин Хималая, 100 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_11058', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11058' AND b."id" = 'zn_r6971'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11058' AND y."productId" = 'zn_r6971') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6971' WHERE "productId" = 'bs_11058' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11058');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11058' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11058') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6971');
UPDATE "CartItem" SET "productId" = 'zn_r6971' WHERE "productId" = 'bs_11058' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11058');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6971' AND a."id" = 'bs_11058' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11058');
DELETE FROM "Product" WHERE "id" = 'bs_11058' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11058');

-- Лапша быстрого приготовления Samyang 120г8801073115088 → Лапша быстрого приготовления Samyang 120 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_11635', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11635' AND b."id" = 'zn_r2074'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11635' AND y."productId" = 'zn_r2074') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2074' WHERE "productId" = 'bs_11635' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11635');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11635' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11635') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2074');
UPDATE "CartItem" SET "productId" = 'zn_r2074' WHERE "productId" = 'bs_11635' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11635');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2074' AND a."id" = 'bs_11635' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11635');
DELETE FROM "Product" WHERE "id" = 'bs_11635' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11635');

-- TripleAction 50 ml → Colgate, TripleAction, 50 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r5405', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r5405' AND b."id" = 'zl_11626'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r5405' AND y."productId" = 'zl_11626') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11626' WHERE "productId" = 'zn_r5405' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5405');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r5405' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5405') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11626');
UPDATE "CartItem" SET "productId" = 'zl_11626' WHERE "productId" = 'zn_r5405' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5405');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11626' AND a."id" = 'zn_r5405' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5405');
DELETE FROM "Product" WHERE "id" = 'zn_r5405' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5405');

-- Donna 82% → Donna sariyog' 82%
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r6679', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r6679' AND b."id" = 'an_13519'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r6679' AND y."productId" = 'an_13519') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13519' WHERE "productId" = 'zn_r6679' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6679');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r6679' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6679') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13519');
UPDATE "CartItem" SET "productId" = 'an_13519' WHERE "productId" = 'zn_r6679' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6679');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13519' AND a."id" = 'zn_r6679' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6679');
DELETE FROM "Product" WHERE "id" = 'zn_r6679' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6679');

-- Finland, 82,5%, 200 g → Finland sariyog' 82,5% 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r6685', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r6685' AND b."id" = 'an_14005'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r6685' AND y."productId" = 'an_14005') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14005' WHERE "productId" = 'zn_r6685' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6685');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r6685' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6685') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14005');
UPDATE "CartItem" SET "productId" = 'an_14005' WHERE "productId" = 'zn_r6685' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6685');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14005' AND a."id" = 'zn_r6685' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6685');
DELETE FROM "Product" WHERE "id" = 'zn_r6685' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6685');

-- Пряники Яшкино Классические 350 g → Пряники Яшкино Классические 350гр4607015235388
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r7154', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r7154' AND b."id" = 'zl_22435'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r7154' AND y."productId" = 'zl_22435') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22435' WHERE "productId" = 'zn_r7154' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7154');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r7154' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7154') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22435');
UPDATE "CartItem" SET "productId" = 'zl_22435' WHERE "productId" = 'zn_r7154' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7154');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22435' AND a."id" = 'zn_r7154' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7154');
DELETE FROM "Product" WHERE "id" = 'zn_r7154' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7154');

-- Nescafe 3v1, 14,5 g → Nescafe 3/1 14,5 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r7463', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r7463' AND b."id" = 'zl_22722'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r7463' AND y."productId" = 'zl_22722') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22722' WHERE "productId" = 'zn_r7463' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7463');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r7463' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7463') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22722');
UPDATE "CartItem" SET "productId" = 'zl_22722' WHERE "productId" = 'zn_r7463' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7463');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22722' AND a."id" = 'zn_r7463' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7463');
DELETE FROM "Product" WHERE "id" = 'zn_r7463' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7463');

-- Сухие сливки ЛЕДИ 500 g - Каури Товары → 8801814000703 сухие сливки Леди 500 g Каури Товары
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r7900', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r7900' AND b."id" = 'bs_11135'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r7900' AND y."productId" = 'bs_11135') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11135' WHERE "productId" = 'zn_r7900' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7900');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r7900' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7900') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11135');
UPDATE "CartItem" SET "productId" = 'bs_11135' WHERE "productId" = 'zn_r7900' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7900');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11135' AND a."id" = 'zn_r7900' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7900');
DELETE FROM "Product" WHERE "id" = 'zn_r7900' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7900');

-- Nutrilak Premium Comfort смесь сухая специализированная 12*350 g → Nutrilak Premium Комфорт смесь сухая специализированная 12x350 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_10686', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10686' AND b."id" = 'zl_18215'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10686' AND y."productId" = 'zl_18215') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18215' WHERE "productId" = 'bs_10686' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10686');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10686' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10686') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18215');
UPDATE "CartItem" SET "productId" = 'zl_18215' WHERE "productId" = 'bs_10686' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10686');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18215' AND a."id" = 'bs_10686' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10686');
DELETE FROM "Product" WHERE "id" = 'bs_10686' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10686');

-- Novasweet, Ошхона 39 g фл → Шакар ўрнини босувчи маҳсулот Novasweet Ошхона 39 g фл
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zl_10067', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zl_10067' AND b."id" = 'bs_20155'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zl_10067' AND y."productId" = 'bs_20155') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20155' WHERE "productId" = 'zl_10067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10067');
DELETE FROM "CartItem" c WHERE c."productId" = 'zl_10067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10067') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20155');
UPDATE "CartItem" SET "productId" = 'bs_20155' WHERE "productId" = 'zl_10067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10067');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20155' AND a."id" = 'zl_10067' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10067');
DELETE FROM "Product" WHERE "id" = 'zl_10067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10067');

-- SH/ Doctor Fresh 1100 ml → Шампунь Doctor Fresh 1100 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r6067', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r6067' AND b."id" = 'bs_10424'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r6067' AND y."productId" = 'bs_10424') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10424' WHERE "productId" = 'zn_r6067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6067');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r6067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6067') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10424');
UPDATE "CartItem" SET "productId" = 'bs_10424' WHERE "productId" = 'zn_r6067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6067');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10424' AND a."id" = 'zn_r6067' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6067');
DELETE FROM "Product" WHERE "id" = 'zn_r6067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6067');

-- Hayat антибактериал океан софлиги Hayat полимер бутилка 550 g → Суюқ совун Hayat антибактериал океан софлиги hayat полимер бутилка 550 g.4780010570477
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r601', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r601' AND b."id" = 'bs_20486'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r601' AND y."productId" = 'bs_20486') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20486' WHERE "productId" = 'zn_r601' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r601');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r601' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r601') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20486');
UPDATE "CartItem" SET "productId" = 'bs_20486' WHERE "productId" = 'zn_r601' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r601');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20486' AND a."id" = 'zn_r601' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r601');
DELETE FROM "Product" WHERE "id" = 'zn_r601' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r601');

-- Печенье Милка Чоко Вафер 150 g 1 dona → Milka Чоко Вафер 150 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r9' AND b."id" = 'zl_13490'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r9' AND y."productId" = 'zl_13490') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13490' WHERE "productId" = 'zn_r9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r9');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13490');
UPDATE "CartItem" SET "productId" = 'zl_13490' WHERE "productId" = 'zn_r9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13490' AND a."id" = 'zn_r9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r9');
DELETE FROM "Product" WHERE "id" = 'zn_r9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r9');

-- Nutrilak 1 смесь молочная сухая адаптированная начальная12x300 g → Nutrilak 1 смесь молочная сухая адаптированная начальная12*300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zl_10281', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zl_10281' AND b."id" = 'bs_10715'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zl_10281' AND y."productId" = 'bs_10715') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10715' WHERE "productId" = 'zl_10281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10281');
DELETE FROM "CartItem" c WHERE c."productId" = 'zl_10281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10281') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10715');
UPDATE "CartItem" SET "productId" = 'bs_10715' WHERE "productId" = 'zl_10281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10281');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10715' AND a."id" = 'zl_10281' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10281');
DELETE FROM "Product" WHERE "id" = 'zl_10281' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_10281');

-- МИФ, 3 таси 1 да "Янги ранг", пакет 2 kg → Mif 3 in 1 yangi rang, avtomat kir yuvish kukuni 2 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r4452', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r4452' AND b."id" = 'an_12765'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r4452' AND y."productId" = 'an_12765') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12765' WHERE "productId" = 'zn_r4452' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r4452');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r4452' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r4452') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12765');
UPDATE "CartItem" SET "productId" = 'an_12765' WHERE "productId" = 'zn_r4452' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r4452');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12765' AND a."id" = 'zn_r4452' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r4452');
DELETE FROM "Product" WHERE "id" = 'zn_r4452' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r4452');

-- President nordon qaymoqli sariyog' 82%, tuzsiz 200 g → President, 82% нордон сутли тузланмаган 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_12882', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_12882' AND b."id" = 'zl_15198'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_12882' AND y."productId" = 'zl_15198') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15198' WHERE "productId" = 'an_12882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12882');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_12882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12882') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15198');
UPDATE "CartItem" SET "productId" = 'zl_15198' WHERE "productId" = 'an_12882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12882');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15198' AND a."id" = 'an_12882' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12882');
DELETE FROM "Product" WHERE "id" = 'an_12882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12882');

-- Agro Bravo 825% 200 g → Agro Bravo sariyog' 82,5% 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r7112', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r7112' AND b."id" = 'an_12894'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r7112' AND y."productId" = 'an_12894') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12894' WHERE "productId" = 'zn_r7112' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7112');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r7112' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7112') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12894');
UPDATE "CartItem" SET "productId" = 'an_12894' WHERE "productId" = 'zn_r7112' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7112');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12894' AND a."id" = 'zn_r7112' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7112');
DELETE FROM "Product" WHERE "id" = 'zn_r7112' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7112');

-- Anchor sariyog' 82,9% 500 g → Anchor масло 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_20197', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_20197' AND b."id" = 'zn_r734'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_20197' AND y."productId" = 'zn_r734') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r734' WHERE "productId" = 'an_20197' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20197');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_20197' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20197') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r734');
UPDATE "CartItem" SET "productId" = 'zn_r734' WHERE "productId" = 'an_20197' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20197');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r734' AND a."id" = 'an_20197' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20197');
DELETE FROM "Product" WHERE "id" = 'an_20197' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20197');

-- Maselko Lakomka quyultirilgan sut 8,5% 550 g → Лакомка, 8,5% 550 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_12322', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_12322' AND b."id" = 'zn_r6621'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_12322' AND y."productId" = 'zn_r6621') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6621' WHERE "productId" = 'an_12322' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12322');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_12322' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12322') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6621');
UPDATE "CartItem" SET "productId" = 'zn_r6621' WHERE "productId" = 'an_12322' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12322');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6621' AND a."id" = 'an_12322' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12322');
DELETE FROM "Product" WHERE "id" = 'an_12322' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12322');

-- Nescafe Barista bankada 6 x 85 g → Nescafe Barista банка 6x85 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_20051', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_20051' AND b."id" = 'zl_22987'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_20051' AND y."productId" = 'zl_22987') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22987' WHERE "productId" = 'an_20051' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20051');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_20051' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20051') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22987');
UPDATE "CartItem" SET "productId" = 'zl_22987' WHERE "productId" = 'an_20051' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20051');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22987' AND a."id" = 'an_20051' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20051');
DELETE FROM "Product" WHERE "id" = 'an_20051' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20051');

-- Tik-Tak atirli bolalar sovuni 150 ml → ТИК-ТАК, атирли, 150 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_17564', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_17564' AND b."id" = 'zn_r2398'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_17564' AND y."productId" = 'zn_r2398') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2398' WHERE "productId" = 'an_17564' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17564');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_17564' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17564') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2398');
UPDATE "CartItem" SET "productId" = 'zn_r2398' WHERE "productId" = 'an_17564' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17564');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2398' AND a."id" = 'an_17564' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17564');
DELETE FROM "Product" WHERE "id" = 'an_17564' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17564');

-- Lactel sariyog' 82,5% 400 g → Lactel maslo 400 g 82.5%
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_23973', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23973' AND b."id" = 'zl_22389'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23973' AND y."productId" = 'zl_22389') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22389' WHERE "productId" = 'an_23973' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23973');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23973' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23973') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22389');
UPDATE "CartItem" SET "productId" = 'zl_22389' WHERE "productId" = 'an_23973' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23973');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22389' AND a."id" = 'an_23973' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23973');
DELETE FROM "Product" WHERE "id" = 'an_23973' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23973');

-- Garnier , Fructis SOS қайта тикловчи, 700 ml → Garnier Fructis SOS tiklovchi shampun 700 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r7630', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r7630' AND b."id" = 'an_11959'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r7630' AND y."productId" = 'an_11959') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11959' WHERE "productId" = 'zn_r7630' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7630');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r7630' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7630') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11959');
UPDATE "CartItem" SET "productId" = 'an_11959' WHERE "productId" = 'zn_r7630' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7630');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11959' AND a."id" = 'zn_r7630' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7630');
DELETE FROM "Product" WHERE "id" = 'zn_r7630' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7630');

-- Шоколадли батончик M&M's драже ёнғоқ билан 145 g → M&M'S драже ёнғоқ билан 145 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r1085', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r1085' AND b."id" = 'zl_21625'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r1085' AND y."productId" = 'zl_21625') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21625' WHERE "productId" = 'zn_r1085' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1085');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r1085' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1085') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21625');
UPDATE "CartItem" SET "productId" = 'zl_21625' WHERE "productId" = 'zn_r1085' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1085');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21625' AND a."id" = 'zn_r1085' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1085');
DELETE FROM "Product" WHERE "id" = 'zn_r1085' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1085');

-- Bonduelle shirin makkajo'xori donlari 340 g → Bonduelle, ширин 340 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_11938', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11938' AND b."id" = 'zn_r6504'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11938' AND y."productId" = 'zn_r6504') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6504' WHERE "productId" = 'an_11938' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11938');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11938' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11938') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6504');
UPDATE "CartItem" SET "productId" = 'zn_r6504' WHERE "productId" = 'an_11938' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11938');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6504' AND a."id" = 'an_11938' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11938');
DELETE FROM "Product" WHERE "id" = 'an_11938' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11938');

-- Доширак,mol 90 g → Doshirak,idish, говядина, 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r5386', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r5386' AND b."id" = 'zl_10481'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r5386' AND y."productId" = 'zl_10481') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10481' WHERE "productId" = 'zn_r5386' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5386');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r5386' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5386') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10481');
UPDATE "CartItem" SET "productId" = 'zl_10481' WHERE "productId" = 'zn_r5386' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5386');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10481' AND a."id" = 'zn_r5386' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5386');
DELETE FROM "Product" WHERE "id" = 'zn_r5386' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5386');

-- Muza somsa uchun qatlamli xamir 500 g → Муза, Сомса учун, Полипропилен пакет 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_13188', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_13188' AND b."id" = 'zn_r5126'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_13188' AND y."productId" = 'zn_r5126') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5126' WHERE "productId" = 'an_13188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_13188');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_13188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_13188') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5126');
UPDATE "CartItem" SET "productId" = 'zn_r5126' WHERE "productId" = 'an_13188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_13188');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5126' AND a."id" = 'an_13188' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_13188');
DELETE FROM "Product" WHERE "id" = 'an_13188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_13188');

-- Nuppi Gold 3 sut aralashmasi, 12 oylikdan 300 g → Nuppi, gold 3 12 + 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_11896', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11896' AND b."id" = 'zl_10286'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11896' AND y."productId" = 'zl_10286') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10286' WHERE "productId" = 'an_11896' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11896');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11896' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11896') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10286');
UPDATE "CartItem" SET "productId" = 'zl_10286' WHERE "productId" = 'an_11896' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11896');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10286' AND a."id" = 'an_11896' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11896');
DELETE FROM "Product" WHERE "id" = 'an_11896' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11896');

-- Choco-pie 30 g → Orion, choco pie 30 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_11289', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11289' AND b."id" = 'zn_r2451'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11289' AND y."productId" = 'zn_r2451') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2451' WHERE "productId" = 'bs_11289' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11289');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11289' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11289') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2451');
UPDATE "CartItem" SET "productId" = 'zn_r2451' WHERE "productId" = 'bs_11289' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11289');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2451' AND a."id" = 'bs_11289' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11289');
DELETE FROM "Product" WHERE "id" = 'bs_11289' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11289');

-- Strech 30/50 → Stretch plyonka 30 sm x 50 m
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zl_22008', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zl_22008' AND b."id" = 'an_15765'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zl_22008' AND y."productId" = 'an_15765') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15765' WHERE "productId" = 'zl_22008' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_22008');
DELETE FROM "CartItem" c WHERE c."productId" = 'zl_22008' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_22008') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15765');
UPDATE "CartItem" SET "productId" = 'an_15765' WHERE "productId" = 'zl_22008' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_22008');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15765' AND a."id" = 'zl_22008' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_22008');
DELETE FROM "Product" WHERE "id" = 'zl_22008' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_22008');

-- Alpen gold Max fun в ассар.150 g → Alpen Gold Max Fun shokolad plitkasi 150 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r2459', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r2459' AND b."id" = 'an_12162'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r2459' AND y."productId" = 'an_12162') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12162' WHERE "productId" = 'zn_r2459' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2459');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r2459' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2459') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12162');
UPDATE "CartItem" SET "productId" = 'an_12162' WHERE "productId" = 'zn_r2459' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2459');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12162' AND a."id" = 'zn_r2459' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2459');
DELETE FROM "Product" WHERE "id" = 'zn_r2459' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2459');

-- Fanta duty → Fanta call of duty
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zl_21427', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zl_21427' AND b."id" = 'bs_21532'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zl_21427' AND y."productId" = 'bs_21532') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21532' WHERE "productId" = 'zl_21427' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21427');
DELETE FROM "CartItem" c WHERE c."productId" = 'zl_21427' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21427') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21532');
UPDATE "CartItem" SET "productId" = 'bs_21532' WHERE "productId" = 'zl_21427' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21427');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21532' AND a."id" = 'zl_21427' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21427');
DELETE FROM "Product" WHERE "id" = 'zl_21427' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21427');

-- Ukrainskoye sariyog' 200 g → Украинское 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_17732', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_17732' AND b."id" = 'zl_21227'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_17732' AND y."productId" = 'zl_21227') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21227' WHERE "productId" = 'an_17732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17732');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_17732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17732') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21227');
UPDATE "CartItem" SET "productId" = 'zl_21227' WHERE "productId" = 'an_17732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17732');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21227' AND a."id" = 'an_17732' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17732');
DELETE FROM "Product" WHERE "id" = 'an_17732' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_17732');

-- Fuse Tea Ice Tea, Шафтоли қора чой 1,0 L → Fuse Tea shaftolili qora sovuq choy 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r5478', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r5478' AND b."id" = 'an_11698'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r5478' AND y."productId" = 'an_11698') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11698' WHERE "productId" = 'zn_r5478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5478');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r5478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5478') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11698');
UPDATE "CartItem" SET "productId" = 'an_11698' WHERE "productId" = 'zn_r5478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5478');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11698' AND a."id" = 'zn_r5478' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5478');
DELETE FROM "Product" WHERE "id" = 'zn_r5478' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r5478');

-- Jacobs Barista 1,8 g 30/ → Jacobs Barista editions 1,8 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r2625', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r2625' AND b."id" = 'zl_20940'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r2625' AND y."productId" = 'zl_20940') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20940' WHERE "productId" = 'zn_r2625' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2625');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r2625' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2625') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20940');
UPDATE "CartItem" SET "productId" = 'zl_20940' WHERE "productId" = 'zn_r2625' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2625');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20940' AND a."id" = 'zn_r2625' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2625');
DELETE FROM "Product" WHERE "id" = 'zn_r2625' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2625');

-- Chyornaya Karta Exclusive Brasilia qahva 95 g → Exclusive Brasilia 95 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_10995', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_10995' AND b."id" = 'zn_r6508'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_10995' AND y."productId" = 'zn_r6508') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6508' WHERE "productId" = 'an_10995' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10995');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_10995' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10995') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6508');
UPDATE "CartItem" SET "productId" = 'zn_r6508' WHERE "productId" = 'an_10995' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10995');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6508' AND a."id" = 'an_10995' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10995');
DELETE FROM "Product" WHERE "id" = 'an_10995' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10995');

-- Nestle DAMAK inci STIK MILK 30 g → Nestle damak stik milk 30 g / chocolate
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r8011', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r8011' AND b."id" = 'bs_21676'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r8011' AND y."productId" = 'bs_21676') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21676' WHERE "productId" = 'zn_r8011' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r8011');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r8011' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r8011') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21676');
UPDATE "CartItem" SET "productId" = 'bs_21676' WHERE "productId" = 'zn_r8011' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r8011');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21676' AND a."id" = 'zn_r8011' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r8011');
DELETE FROM "Product" WHERE "id" = 'zn_r8011' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r8011');

-- Mirinda 300 ml → Mirinda Original 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r1619', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r1619' AND b."id" = 'zl_21168'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r1619' AND y."productId" = 'zl_21168') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21168' WHERE "productId" = 'zn_r1619' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1619');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r1619' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1619') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21168');
UPDATE "CartItem" SET "productId" = 'zl_21168' WHERE "productId" = 'zn_r1619' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1619');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21168' AND a."id" = 'zn_r1619' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1619');
DELETE FROM "Product" WHERE "id" = 'zn_r1619' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r1619');

-- Bonaqua gazsiz mineral suv, PET butilkada 0,5 L → Bonaqua 0,5 лBEZGAZ
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_11691', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11691' AND b."id" = 'zn_r5452'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11691' AND y."productId" = 'zn_r5452') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5452' WHERE "productId" = 'an_11691' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11691');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11691' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11691') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5452');
UPDATE "CartItem" SET "productId" = 'zn_r5452' WHERE "productId" = 'an_11691' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11691');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5452' AND a."id" = 'an_11691' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11691');
DELETE FROM "Product" WHERE "id" = 'an_11691' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11691');

-- Fanta, Apelsin Vitamin C пэт бутилка 2. л → Fanta Orange, ПЭТ бутилка 2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_12657', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12657' AND b."id" = 'zl_11352'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12657' AND y."productId" = 'zl_11352') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11352' WHERE "productId" = 'bs_12657' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12657');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12657' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12657') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11352');
UPDATE "CartItem" SET "productId" = 'zl_11352' WHERE "productId" = 'bs_12657' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12657');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11352' AND a."id" = 'bs_12657' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12657');
DELETE FROM "Product" WHERE "id" = 'bs_12657' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12657');

-- Nestle Nuts XXL shokolad → Nestle Nuts XXl plitka
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_20054', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_20054' AND b."id" = 'bs_10355'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_20054' AND y."productId" = 'bs_10355') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10355' WHERE "productId" = 'an_20054' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20054');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_20054' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20054') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10355');
UPDATE "CartItem" SET "productId" = 'bs_10355' WHERE "productId" = 'an_20054' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20054');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10355' AND a."id" = 'an_20054' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20054');
DELETE FROM "Product" WHERE "id" = 'an_20054' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_20054');

-- Imkon Plyus Doda қаймоқли ваниль таъмли қулупнайли жем билан вафлили конусда Полипропилен пакет 140 g.4780011052668 → Қадоқланган музқаймоқ Imkon Plyus Doda қаймоқли ваниль таъмли олчали жем билан вафлили конусда Полипропилен пакет 140 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_20844', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_20844' AND b."id" = 'zl_19385'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_20844' AND y."productId" = 'zl_19385') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19385' WHERE "productId" = 'bs_20844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20844');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_20844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20844') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19385');
UPDATE "CartItem" SET "productId" = 'zl_19385' WHERE "productId" = 'bs_20844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20844');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19385' AND a."id" = 'bs_20844' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20844');
DELETE FROM "Product" WHERE "id" = 'bs_20844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20844');

-- Talisman bargli qora choy 100 g → Talisman choy 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_18828', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_18828' AND b."id" = 'zl_22077'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_18828' AND y."productId" = 'zl_22077') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22077' WHERE "productId" = 'an_18828' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_18828');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_18828' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_18828') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22077');
UPDATE "CartItem" SET "productId" = 'zl_22077' WHERE "productId" = 'an_18828' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_18828');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22077' AND a."id" = 'an_18828' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_18828');
DELETE FROM "Product" WHERE "id" = 'an_18828' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_18828');

-- Зайка, 8,5% 900 g → Maselko Zayka quyultirilgan sut 8,5%, chelakda 900 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r6623', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r6623' AND b."id" = 'an_12319'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r6623' AND y."productId" = 'an_12319') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12319' WHERE "productId" = 'zn_r6623' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6623');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r6623' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6623') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12319');
UPDATE "CartItem" SET "productId" = 'an_12319' WHERE "productId" = 'zn_r6623' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6623');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12319' AND a."id" = 'zn_r6623' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6623');
DELETE FROM "Product" WHERE "id" = 'zn_r6623' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6623');

-- Lemonmoon губки для посуды лимон 6 dona → Lemon Moon губки для посуды лимон 6 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_10838', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10838' AND b."id" = 'zl_12881'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10838' AND y."productId" = 'zl_12881') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12881' WHERE "productId" = 'bs_10838' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10838');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10838' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10838') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12881');
UPDATE "CartItem" SET "productId" = 'zl_12881' WHERE "productId" = 'bs_10838' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10838');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12881' AND a."id" = 'bs_10838' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10838');
DELETE FROM "Product" WHERE "id" = 'bs_10838' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10838');

-- Котлеты муза 50 g → Котлеты Musa 50 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_12725', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12725' AND b."id" = 'zl_14481'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12725' AND y."productId" = 'zl_14481') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14481' WHERE "productId" = 'bs_12725' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12725');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12725' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12725') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14481');
UPDATE "CartItem" SET "productId" = 'zl_14481' WHERE "productId" = 'bs_12725' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12725');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14481' AND a."id" = 'bs_12725' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12725');
DELETE FROM "Product" WHERE "id" = 'bs_12725' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12725');

-- R/z molochnaya → Ro'zmetov molochnaya kolbasa
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r3576', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r3576' AND b."id" = 'an_13911'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r3576' AND y."productId" = 'an_13911') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13911' WHERE "productId" = 'zn_r3576' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3576');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r3576' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3576') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13911');
UPDATE "CartItem" SET "productId" = 'an_13911' WHERE "productId" = 'zn_r3576' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3576');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13911' AND a."id" = 'zn_r3576' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3576');
DELETE FROM "Product" WHERE "id" = 'zn_r3576' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3576');

-- Кофе Jacobs Caramel Latte 3в1 12 g → Jacobs Caramel Latte 3в1 12 g 24/
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_10750', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10750' AND b."id" = 'zn_r2623'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10750' AND y."productId" = 'zn_r2623') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2623' WHERE "productId" = 'bs_10750' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10750');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10750' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10750') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2623');
UPDATE "CartItem" SET "productId" = 'zn_r2623' WHERE "productId" = 'bs_10750' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10750');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2623' AND a."id" = 'bs_10750' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10750');
DELETE FROM "Product" WHERE "id" = 'bs_10750' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10750');

-- Gillette FUSION 5 станок → Gillette Fusion5
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r6235', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r6235' AND b."id" = 'an_23364'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r6235' AND y."productId" = 'an_23364') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23364' WHERE "productId" = 'zn_r6235' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6235');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r6235' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6235') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23364');
UPDATE "CartItem" SET "productId" = 'an_23364' WHERE "productId" = 'zn_r6235' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6235');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23364' AND a."id" = 'zn_r6235' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6235');
DELETE FROM "Product" WHERE "id" = 'zn_r6235' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r6235');

-- PureMilky, қаймоқ ёғлилиги 45%, полипропилен стакан 180±5 g → PureMilky қаймоқ 45% 180 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r2620', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r2620' AND b."id" = 'zl_22650'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r2620' AND y."productId" = 'zl_22650') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22650' WHERE "productId" = 'zn_r2620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2620');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r2620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2620') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22650');
UPDATE "CartItem" SET "productId" = 'zl_22650' WHERE "productId" = 'zn_r2620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2620');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22650' AND a."id" = 'zn_r2620' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2620');
DELETE FROM "Product" WHERE "id" = 'zn_r2620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2620');

-- Bamboozy vlajniy salfetka 80 dona → Bamboozy nam salfeka 80
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zl_21768', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zl_21768' AND b."id" = 'zn_r1325'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zl_21768' AND y."productId" = 'zn_r1325') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1325' WHERE "productId" = 'zl_21768' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21768');
DELETE FROM "CartItem" c WHERE c."productId" = 'zl_21768' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21768') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1325');
UPDATE "CartItem" SET "productId" = 'zn_r1325' WHERE "productId" = 'zl_21768' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21768');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1325' AND a."id" = 'zl_21768' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21768');
DELETE FROM "Product" WHERE "id" = 'zl_21768' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zl_21768');

-- IL PRIMO, қайта тикланган ананас шиша бутилка 0.2 L → Primo ananas sharbati 200 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r3959', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r3959' AND b."id" = 'an_19995'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r3959' AND y."productId" = 'an_19995') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19995' WHERE "productId" = 'zn_r3959' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3959');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r3959' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3959') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19995');
UPDATE "CartItem" SET "productId" = 'an_19995' WHERE "productId" = 'zn_r3959' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3959');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19995' AND a."id" = 'zn_r3959' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3959');
DELETE FROM "Product" WHERE "id" = 'zn_r3959' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3959');

-- Jacobs Intense 12 g Кофе Штучный → Jacobs Intense 12 g 24/
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_10736', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_10736' AND b."id" = 'zn_r2349'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_10736' AND y."productId" = 'zn_r2349') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2349' WHERE "productId" = 'bs_10736' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10736');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_10736' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10736') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2349');
UPDATE "CartItem" SET "productId" = 'zn_r2349' WHERE "productId" = 'bs_10736' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10736');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2349' AND a."id" = 'bs_10736' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10736');
DELETE FROM "Product" WHERE "id" = 'bs_10736' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_10736');

-- Azelit анти-жир для стеклокерамики и плит, 600 ml → Azelit Grass Анти-жир Для Стеклокерамики 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_13441', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_13441' AND b."id" = 'zn_r3453'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_13441' AND y."productId" = 'zn_r3453') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3453' WHERE "productId" = 'bs_13441' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_13441');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_13441' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_13441') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3453');
UPDATE "CartItem" SET "productId" = 'zn_r3453' WHERE "productId" = 'bs_13441' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_13441');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3453' AND a."id" = 'bs_13441' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_13441');
DELETE FROM "Product" WHERE "id" = 'bs_13441' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_13441');

-- Mavis mevali marmelad, aralash 400 g → Mavis, мармелад 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_14302', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_14302' AND b."id" = 'zn_r6363'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_14302' AND y."productId" = 'zn_r6363') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6363' WHERE "productId" = 'an_14302' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_14302');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_14302' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_14302') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6363');
UPDATE "CartItem" SET "productId" = 'zn_r6363' WHERE "productId" = 'an_14302' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_14302');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6363' AND a."id" = 'an_14302' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_14302');
DELETE FROM "Product" WHERE "id" = 'an_14302' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_14302');

-- Grass Azelit plita, duxovka va gril uchun yog'ga qarshi vosita 600 ml → АНТИ-ЖИР Azelit для плит,духовок,грилей 218600 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_12479', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_12479' AND b."id" = 'zn_r6909'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_12479' AND y."productId" = 'zn_r6909') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6909' WHERE "productId" = 'an_12479' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12479');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_12479' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12479') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6909');
UPDATE "CartItem" SET "productId" = 'zn_r6909' WHERE "productId" = 'an_12479' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12479');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6909' AND a."id" = 'an_12479' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12479');
DELETE FROM "Product" WHERE "id" = 'an_12479' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_12479');

-- Jardin, deep dark эрувчан 95 g → Jardin Deep Dark sublimatsiyalangan qahva, shisha bankada 95 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r3436', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r3436' AND b."id" = 'an_14234'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r3436' AND y."productId" = 'an_14234') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14234' WHERE "productId" = 'zn_r3436' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3436');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r3436' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3436') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14234');
UPDATE "CartItem" SET "productId" = 'an_14234' WHERE "productId" = 'zn_r3436' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3436');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14234' AND a."id" = 'zn_r3436' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3436');
DELETE FROM "Product" WHERE "id" = 'zn_r3436' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r3436');

-- Nescafe, Classic 12х95 g й19 az → Nescafe, Classic 12x95 g az
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_12125', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_12125' AND b."id" = 'zl_10129'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_12125' AND y."productId" = 'zl_10129') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10129' WHERE "productId" = 'bs_12125' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12125');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_12125' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12125') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10129');
UPDATE "CartItem" SET "productId" = 'zl_10129' WHERE "productId" = 'bs_12125' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12125');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10129' AND a."id" = 'bs_12125' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12125');
DELETE FROM "Product" WHERE "id" = 'bs_12125' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_12125');

-- Rollton uy usulidagi lapsha, mol go'shti ta'mli 85 g → Лапша "Rollton" c говядиной по-домашнему Пакет 85 g х 40 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_23460', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_23460' AND b."id" = 'zl_17224'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_23460' AND y."productId" = 'zl_17224') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17224' WHERE "productId" = 'an_23460' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23460');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_23460' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23460') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17224');
UPDATE "CartItem" SET "productId" = 'zl_17224' WHERE "productId" = 'an_23460' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23460');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17224' AND a."id" = 'an_23460' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23460');
DELETE FROM "Product" WHERE "id" = 'an_23460' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_23460');

-- Arko sezgir teri uchun soqol olish kremi 65 g → Arko men sensitive крем для бритья для чувствительной кожи 65 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_11525', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11525' AND b."id" = 'zn_r6047'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11525' AND y."productId" = 'zn_r6047') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6047' WHERE "productId" = 'an_11525' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11525');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11525' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11525') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6047');
UPDATE "CartItem" SET "productId" = 'zn_r6047' WHERE "productId" = 'an_11525' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11525');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6047' AND a."id" = 'an_11525' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11525');
DELETE FROM "Product" WHERE "id" = 'an_11525' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_11525');

-- Nejinskoye tozalangan o'simlik yog'i 1 L → Nejinskoe Maslo 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_22820', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_22820' AND b."id" = 'zn_r1044'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_22820' AND y."productId" = 'zn_r1044') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1044' WHERE "productId" = 'an_22820' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_22820');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_22820' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_22820') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1044');
UPDATE "CartItem" SET "productId" = 'zn_r1044' WHERE "productId" = 'an_22820' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_22820');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1044' AND a."id" = 'an_22820' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_22820');
DELETE FROM "Product" WHERE "id" = 'an_22820' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_22820');

-- Flash energetik ichimlik 450 ml → Flash, Темир банка 0,45 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_an_10506', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_10506' AND b."id" = 'bs_10369'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_10506' AND y."productId" = 'bs_10369') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10369' WHERE "productId" = 'an_10506' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10506');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_10506' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10506') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10369');
UPDATE "CartItem" SET "productId" = 'bs_10369' WHERE "productId" = 'an_10506' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10506');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10369' AND a."id" = 'an_10506' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10506');
DELETE FROM "Product" WHERE "id" = 'an_10506' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_an_10506');

-- Қадоқланган музқаймоқ Snickers сутли 48 g → Snickers сутли 48 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_20446', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_20446' AND b."id" = 'zl_21984'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_20446' AND y."productId" = 'zl_21984') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21984' WHERE "productId" = 'bs_20446' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20446');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_20446' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20446') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21984');
UPDATE "CartItem" SET "productId" = 'zl_21984' WHERE "productId" = 'bs_20446' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20446');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21984' AND a."id" = 'bs_20446' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20446');
DELETE FROM "Product" WHERE "id" = 'bs_20446' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_20446');

-- Makfa тариқ 800 g → Makfa silliqlangan tariq yormasi 800 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r7308', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r7308' AND b."id" = 'an_11207'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r7308' AND y."productId" = 'an_11207') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11207' WHERE "productId" = 'zn_r7308' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7308');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r7308' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7308') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11207');
UPDATE "CartItem" SET "productId" = 'an_11207' WHERE "productId" = 'zn_r7308' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7308');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11207' AND a."id" = 'zn_r7308' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7308');
DELETE FROM "Product" WHERE "id" = 'zn_r7308' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r7308');

-- Салфетки влажные парфюмированные Excite Dafna / 120 шт4780065643102 → Dafna Excite atirli nam salfetka, 120 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_21123', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_21123' AND b."id" = 'an_20346'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_21123' AND y."productId" = 'an_20346') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20346' WHERE "productId" = 'bs_21123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_21123');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_21123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_21123') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20346');
UPDATE "CartItem" SET "productId" = 'an_20346' WHERE "productId" = 'bs_21123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_21123');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20346' AND a."id" = 'bs_21123' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_21123');
DELETE FROM "Product" WHERE "id" = 'bs_21123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_21123');

-- Jacobs original 12 g 24/ → Кофе однораз. 3в1 Jacobs оригинал, 12 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_zn_r2350', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'zn_r2350' AND b."id" = 'bs_10732'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'zn_r2350' AND y."productId" = 'bs_10732') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10732' WHERE "productId" = 'zn_r2350' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2350');
DELETE FROM "CartItem" c WHERE c."productId" = 'zn_r2350' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2350') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10732');
UPDATE "CartItem" SET "productId" = 'bs_10732' WHERE "productId" = 'zn_r2350' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2350');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10732' AND a."id" = 'zn_r2350' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2350');
DELETE FROM "Product" WHERE "id" = 'zn_r2350' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_zn_r2350');

-- Nescafe, Gold пакет 8х75 g локал 20 uz → Nescafe Gold 75 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg3_bs_11809', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11809' AND b."id" = 'zn_r7454'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11809' AND y."productId" = 'zn_r7454') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7454' WHERE "productId" = 'bs_11809' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11809');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11809' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11809') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7454');
UPDATE "CartItem" SET "productId" = 'zn_r7454' WHERE "productId" = 'bs_11809' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11809');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7454' AND a."id" = 'bs_11809' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11809');
DELETE FROM "Product" WHERE "id" = 'bs_11809' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg3_bs_11809');
