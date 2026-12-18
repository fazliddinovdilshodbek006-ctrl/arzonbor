-- Vodiy Market, fifth pass (18 Dec 2026).
-- The 221 pairs the fourth pass left for the owner. The owner marked the first 30 on the
-- review page (28 same, 2 different); the rest were judged one by one under his rule:
-- same brand, flavour and size at a close price is one product, even when the words differ.
-- Pairs with a named flavour or line that differs, or a price far apart, are not here.
-- cross: Vodiy's price and its history move to the existing card (ProductMerge 'detail').
-- instore: the existing card already has a Vodiy price (Vodiy wrote the product twice);
--   the extra Vodiy card is folded in and its price row, history and card are kept in
--   ProductMerge ('instore') so it can be split back.

-- Pairs: 195

-- [cross, owner] Abs gel dlya stirki 3 l → ABC Темной стирки 3 L Гель для Стирки белья
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_efcdccbeede1463f9250', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_efcdccbeede1463f9250' AND b."id" = 'zn_r2277'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_efcdccbeede1463f9250' AND y."productId" = 'zn_r2277') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2277' WHERE "productId" = 'p_efcdccbeede1463f9250' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250');
UPDATE "PriceHistory" SET "productId" = 'zn_r2277' WHERE "productId" = 'p_efcdccbeede1463f9250' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2277', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_efcdccbeede1463f9250' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_efcdccbeede1463f9250' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2277');
UPDATE "CartItem" SET "productId" = 'zn_r2277' WHERE "productId" = 'p_efcdccbeede1463f9250' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2277' AND a."id" = 'p_efcdccbeede1463f9250' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250');
DELETE FROM "Product" WHERE "id" = 'p_efcdccbeede1463f9250' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_efcdccbeede1463f9250');

-- [cross, owner] Abs oqartirgich 750 ml → Средство для чистки кух.рак.ванн АБС, 750 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_01bdb3863d93410bb9c0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_01bdb3863d93410bb9c0' AND b."id" = 'bs_10231'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_01bdb3863d93410bb9c0' AND y."productId" = 'bs_10231') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10231' WHERE "productId" = 'p_01bdb3863d93410bb9c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0');
UPDATE "PriceHistory" SET "productId" = 'bs_10231' WHERE "productId" = 'p_01bdb3863d93410bb9c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10231', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_01bdb3863d93410bb9c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_01bdb3863d93410bb9c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10231');
UPDATE "CartItem" SET "productId" = 'bs_10231' WHERE "productId" = 'p_01bdb3863d93410bb9c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10231' AND a."id" = 'p_01bdb3863d93410bb9c0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0');
DELETE FROM "Product" WHERE "id" = 'p_01bdb3863d93410bb9c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_01bdb3863d93410bb9c0');

-- [cross, owner] Ahmad Tea tea blaks tea 100 g → Ahmad English Tea Класичний Чорний листовий 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_fb1a2484f6414e618d05', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fb1a2484f6414e618d05' AND b."id" = 'zn_r6691'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fb1a2484f6414e618d05' AND y."productId" = 'zn_r6691') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6691' WHERE "productId" = 'p_fb1a2484f6414e618d05' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05');
UPDATE "PriceHistory" SET "productId" = 'zn_r6691' WHERE "productId" = 'p_fb1a2484f6414e618d05' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6691', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fb1a2484f6414e618d05' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fb1a2484f6414e618d05' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6691');
UPDATE "CartItem" SET "productId" = 'zn_r6691' WHERE "productId" = 'p_fb1a2484f6414e618d05' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6691' AND a."id" = 'p_fb1a2484f6414e618d05' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05');
DELETE FROM "Product" WHERE "id" = 'p_fb1a2484f6414e618d05' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb1a2484f6414e618d05');

-- [cross, owner] Akbar choy 80 g → Чай черный Акбар роял голд биг лайф, 80 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_b3a9bad3a32a4e799e83', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b3a9bad3a32a4e799e83' AND b."id" = 'zn_r6646'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b3a9bad3a32a4e799e83' AND y."productId" = 'zn_r6646') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6646' WHERE "productId" = 'p_b3a9bad3a32a4e799e83' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83');
UPDATE "PriceHistory" SET "productId" = 'zn_r6646' WHERE "productId" = 'p_b3a9bad3a32a4e799e83' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6646', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b3a9bad3a32a4e799e83' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b3a9bad3a32a4e799e83' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6646');
UPDATE "CartItem" SET "productId" = 'zn_r6646' WHERE "productId" = 'p_b3a9bad3a32a4e799e83' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6646' AND a."id" = 'p_b3a9bad3a32a4e799e83' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83');
DELETE FROM "Product" WHERE "id" = 'p_b3a9bad3a32a4e799e83' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b3a9bad3a32a4e799e83');

-- [cross, owner] Alenka 165 plitka → Аленка фундук 165.г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_49fde22761544f479092', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_49fde22761544f479092' AND b."id" = 'zn_r8102'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_49fde22761544f479092' AND y."productId" = 'zn_r8102') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r8102' WHERE "productId" = 'p_49fde22761544f479092' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092');
UPDATE "PriceHistory" SET "productId" = 'zn_r8102' WHERE "productId" = 'p_49fde22761544f479092' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r8102', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_49fde22761544f479092' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_49fde22761544f479092' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r8102');
UPDATE "CartItem" SET "productId" = 'zn_r8102' WHERE "productId" = 'p_49fde22761544f479092' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r8102' AND a."id" = 'p_49fde22761544f479092' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092');
DELETE FROM "Product" WHERE "id" = 'p_49fde22761544f479092' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_49fde22761544f479092');

-- [cross, owner] Ameliya → Ameliya Klassik prokladka
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2f647ecd343b4f39970a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2f647ecd343b4f39970a' AND b."id" = 'an_11299'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2f647ecd343b4f39970a' AND y."productId" = 'an_11299') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11299' WHERE "productId" = 'p_2f647ecd343b4f39970a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a');
UPDATE "PriceHistory" SET "productId" = 'an_11299' WHERE "productId" = 'p_2f647ecd343b4f39970a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_11299', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2f647ecd343b4f39970a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2f647ecd343b4f39970a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11299');
UPDATE "CartItem" SET "productId" = 'an_11299' WHERE "productId" = 'p_2f647ecd343b4f39970a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11299' AND a."id" = 'p_2f647ecd343b4f39970a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a');
DELETE FROM "Product" WHERE "id" = 'p_2f647ecd343b4f39970a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f647ecd343b4f39970a');

-- [cross, owner] Anjan atabay muzqaymoq 100 g → Anjan original muzqaymoq
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_42eb8050a55a4d98a327', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_42eb8050a55a4d98a327' AND b."id" = 'an_18130'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_42eb8050a55a4d98a327' AND y."productId" = 'an_18130') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18130' WHERE "productId" = 'p_42eb8050a55a4d98a327' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327');
UPDATE "PriceHistory" SET "productId" = 'an_18130' WHERE "productId" = 'p_42eb8050a55a4d98a327' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18130', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_42eb8050a55a4d98a327' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_42eb8050a55a4d98a327' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18130');
UPDATE "CartItem" SET "productId" = 'an_18130' WHERE "productId" = 'p_42eb8050a55a4d98a327' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18130' AND a."id" = 'p_42eb8050a55a4d98a327' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327');
DELETE FROM "Product" WHERE "id" = 'p_42eb8050a55a4d98a327' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_42eb8050a55a4d98a327');

-- [cross, owner] Anjan muzqaymoq qimmat 100 g → Anjan vanilla 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d342d7bdb9944ad5980b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d342d7bdb9944ad5980b' AND b."id" = 'zn_r4178'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d342d7bdb9944ad5980b' AND y."productId" = 'zn_r4178') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4178' WHERE "productId" = 'p_d342d7bdb9944ad5980b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b');
UPDATE "PriceHistory" SET "productId" = 'zn_r4178' WHERE "productId" = 'p_d342d7bdb9944ad5980b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4178', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d342d7bdb9944ad5980b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d342d7bdb9944ad5980b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4178');
UPDATE "CartItem" SET "productId" = 'zn_r4178' WHERE "productId" = 'p_d342d7bdb9944ad5980b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4178' AND a."id" = 'p_d342d7bdb9944ad5980b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b');
DELETE FROM "Product" WHERE "id" = 'p_d342d7bdb9944ad5980b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d342d7bdb9944ad5980b');

-- [cross, owner] Ariel 6 kg → Ariel, color&style, пакет 6 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_722a16eefc90449491df', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_722a16eefc90449491df' AND b."id" = 'bs_13881'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_722a16eefc90449491df' AND y."productId" = 'bs_13881') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13881' WHERE "productId" = 'p_722a16eefc90449491df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df');
UPDATE "PriceHistory" SET "productId" = 'bs_13881' WHERE "productId" = 'p_722a16eefc90449491df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13881', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_722a16eefc90449491df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_722a16eefc90449491df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13881');
UPDATE "CartItem" SET "productId" = 'bs_13881' WHERE "productId" = 'p_722a16eefc90449491df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13881' AND a."id" = 'p_722a16eefc90449491df' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df');
DELETE FROM "Product" WHERE "id" = 'p_722a16eefc90449491df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_722a16eefc90449491df');

-- [cross, owner] Ava 1 l → Yeti AVA Lemonade Citron пэт бутилка 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_9a33bf607f94406394aa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9a33bf607f94406394aa' AND b."id" = 'zl_22410'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9a33bf607f94406394aa' AND y."productId" = 'zl_22410') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22410' WHERE "productId" = 'p_9a33bf607f94406394aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa');
UPDATE "PriceHistory" SET "productId" = 'zl_22410' WHERE "productId" = 'p_9a33bf607f94406394aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22410', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9a33bf607f94406394aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9a33bf607f94406394aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22410');
UPDATE "CartItem" SET "productId" = 'zl_22410' WHERE "productId" = 'p_9a33bf607f94406394aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22410' AND a."id" = 'p_9a33bf607f94406394aa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa');
DELETE FROM "Product" WHERE "id" = 'p_9a33bf607f94406394aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9a33bf607f94406394aa');

-- [cross, owner] Axe dezdorant 150 ml → Дезодорант AXE аромат кедра и мускатного шалфея 150 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2fd4d9490c534f598456', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2fd4d9490c534f598456' AND b."id" = 'zn_r3712'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2fd4d9490c534f598456' AND y."productId" = 'zn_r3712') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3712' WHERE "productId" = 'p_2fd4d9490c534f598456' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456');
UPDATE "PriceHistory" SET "productId" = 'zn_r3712' WHERE "productId" = 'p_2fd4d9490c534f598456' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3712', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2fd4d9490c534f598456' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2fd4d9490c534f598456' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3712');
UPDATE "CartItem" SET "productId" = 'zn_r3712' WHERE "productId" = 'p_2fd4d9490c534f598456' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3712' AND a."id" = 'p_2fd4d9490c534f598456' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456');
DELETE FROM "Product" WHERE "id" = 'p_2fd4d9490c534f598456' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fd4d9490c534f598456');

-- [cross, owner] Ays choy 0,5 l → Ays choy mango ramashka 0.5
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_887b2d1fc15b428da0fe', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_887b2d1fc15b428da0fe' AND b."id" = 'zn_r2399'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_887b2d1fc15b428da0fe' AND y."productId" = 'zn_r2399') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2399' WHERE "productId" = 'p_887b2d1fc15b428da0fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe');
UPDATE "PriceHistory" SET "productId" = 'zn_r2399' WHERE "productId" = 'p_887b2d1fc15b428da0fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2399', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_887b2d1fc15b428da0fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_887b2d1fc15b428da0fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2399');
UPDATE "CartItem" SET "productId" = 'zn_r2399' WHERE "productId" = 'p_887b2d1fc15b428da0fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2399' AND a."id" = 'p_887b2d1fc15b428da0fe' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe');
DELETE FROM "Product" WHERE "id" = 'p_887b2d1fc15b428da0fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_887b2d1fc15b428da0fe');

-- [cross, owner] Ays choy 1.25 → Ays choy mango ramashka 1,25
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_cbe0eebd90274d8ea09b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_cbe0eebd90274d8ea09b' AND b."id" = 'zn_r2361'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_cbe0eebd90274d8ea09b' AND y."productId" = 'zn_r2361') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2361' WHERE "productId" = 'p_cbe0eebd90274d8ea09b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b');
UPDATE "PriceHistory" SET "productId" = 'zn_r2361' WHERE "productId" = 'p_cbe0eebd90274d8ea09b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2361', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_cbe0eebd90274d8ea09b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_cbe0eebd90274d8ea09b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2361');
UPDATE "CartItem" SET "productId" = 'zn_r2361' WHERE "productId" = 'p_cbe0eebd90274d8ea09b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2361' AND a."id" = 'p_cbe0eebd90274d8ea09b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b');
DELETE FROM "Product" WHERE "id" = 'p_cbe0eebd90274d8ea09b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_cbe0eebd90274d8ea09b');

-- [cross, owner] Azelit antijir kmnya 600 ml → Grass Azelit gold антижир 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8e946340422a4a669a25', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8e946340422a4a669a25' AND b."id" = 'zl_20857'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8e946340422a4a669a25' AND y."productId" = 'zl_20857') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20857' WHERE "productId" = 'p_8e946340422a4a669a25' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25');
UPDATE "PriceHistory" SET "productId" = 'zl_20857' WHERE "productId" = 'p_8e946340422a4a669a25' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20857', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8e946340422a4a669a25' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8e946340422a4a669a25' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20857');
UPDATE "CartItem" SET "productId" = 'zl_20857' WHERE "productId" = 'p_8e946340422a4a669a25' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20857' AND a."id" = 'p_8e946340422a4a669a25' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25');
DELETE FROM "Product" WHERE "id" = 'p_8e946340422a4a669a25' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e946340422a4a669a25');

-- [cross, owner] Baget 60 g → Flint baget suxariklari, smetana va ko'katli 60 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_97a56e75c84045188bb4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_97a56e75c84045188bb4' AND b."id" = 'an_19038'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_97a56e75c84045188bb4' AND y."productId" = 'an_19038') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19038' WHERE "productId" = 'p_97a56e75c84045188bb4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4');
UPDATE "PriceHistory" SET "productId" = 'an_19038' WHERE "productId" = 'p_97a56e75c84045188bb4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19038', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_97a56e75c84045188bb4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_97a56e75c84045188bb4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19038');
UPDATE "CartItem" SET "productId" = 'an_19038' WHERE "productId" = 'p_97a56e75c84045188bb4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19038' AND a."id" = 'p_97a56e75c84045188bb4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4');
DELETE FROM "Product" WHERE "id" = 'p_97a56e75c84045188bb4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a56e75c84045188bb4');

-- [cross, owner] Barni donali 30 g → Пирожное Бисквитное с шоколадной начинкой "Медвежонок Барни" 30 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d04fb33edcd649c8835c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d04fb33edcd649c8835c' AND b."id" = 'zn_r609'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d04fb33edcd649c8835c' AND y."productId" = 'zn_r609') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r609' WHERE "productId" = 'p_d04fb33edcd649c8835c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c');
UPDATE "PriceHistory" SET "productId" = 'zn_r609' WHERE "productId" = 'p_d04fb33edcd649c8835c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r609', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d04fb33edcd649c8835c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d04fb33edcd649c8835c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r609');
UPDATE "CartItem" SET "productId" = 'zn_r609' WHERE "productId" = 'p_d04fb33edcd649c8835c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r609' AND a."id" = 'p_d04fb33edcd649c8835c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c');
DELETE FROM "Product" WHERE "id" = 'p_d04fb33edcd649c8835c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d04fb33edcd649c8835c');

-- [cross, owner] Baton Roshen s mindalem 38 g → Батончик Roshen 38 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_7fe02e7db4db4771bff1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7fe02e7db4db4771bff1' AND b."id" = 'zl_16835'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7fe02e7db4db4771bff1' AND y."productId" = 'zl_16835') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16835' WHERE "productId" = 'p_7fe02e7db4db4771bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1');
UPDATE "PriceHistory" SET "productId" = 'zl_16835' WHERE "productId" = 'p_7fe02e7db4db4771bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16835', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7fe02e7db4db4771bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7fe02e7db4db4771bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16835');
UPDATE "CartItem" SET "productId" = 'zl_16835' WHERE "productId" = 'p_7fe02e7db4db4771bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16835' AND a."id" = 'p_7fe02e7db4db4771bff1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1');
DELETE FROM "Product" WHERE "id" = 'p_7fe02e7db4db4771bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7fe02e7db4db4771bff1');

-- [cross, owner] Bayche choy 100 tali → Чай зелен Байжэ финест, 100 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_caa89ea9c26645e9bac1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_caa89ea9c26645e9bac1' AND b."id" = 'zn_r6653'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_caa89ea9c26645e9bac1' AND y."productId" = 'zn_r6653') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6653' WHERE "productId" = 'p_caa89ea9c26645e9bac1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1');
UPDATE "PriceHistory" SET "productId" = 'zn_r6653' WHERE "productId" = 'p_caa89ea9c26645e9bac1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6653', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_caa89ea9c26645e9bac1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_caa89ea9c26645e9bac1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6653');
UPDATE "CartItem" SET "productId" = 'zn_r6653' WHERE "productId" = 'p_caa89ea9c26645e9bac1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6653' AND a."id" = 'p_caa89ea9c26645e9bac1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1');
DELETE FROM "Product" WHERE "id" = 'p_caa89ea9c26645e9bac1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caa89ea9c26645e9bac1');

-- [cross, owner] Big lanch 90 g → Big Lanch lapsha, mol go'shtli achchiq sousda, stakanda 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_edcde032fbe64f178822', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_edcde032fbe64f178822' AND b."id" = 'an_10940'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_edcde032fbe64f178822' AND y."productId" = 'an_10940') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_10940' WHERE "productId" = 'p_edcde032fbe64f178822' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822');
UPDATE "PriceHistory" SET "productId" = 'an_10940' WHERE "productId" = 'p_edcde032fbe64f178822' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_10940', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_edcde032fbe64f178822' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_edcde032fbe64f178822' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_10940');
UPDATE "CartItem" SET "productId" = 'an_10940' WHERE "productId" = 'p_edcde032fbe64f178822' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_10940' AND a."id" = 'p_edcde032fbe64f178822' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822');
DELETE FROM "Product" WHERE "id" = 'p_edcde032fbe64f178822' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_edcde032fbe64f178822');

-- [cross, owner] Bigbon lapsha 75 g → Лапша "BIGBON Говядина Томатный соус базиликом" пакет 75 g х 48 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3896f447209b423bb43b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3896f447209b423bb43b' AND b."id" = 'zn_r4256'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3896f447209b423bb43b' AND y."productId" = 'zn_r4256') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4256' WHERE "productId" = 'p_3896f447209b423bb43b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b');
UPDATE "PriceHistory" SET "productId" = 'zn_r4256' WHERE "productId" = 'p_3896f447209b423bb43b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4256', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3896f447209b423bb43b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3896f447209b423bb43b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4256');
UPDATE "CartItem" SET "productId" = 'zn_r4256' WHERE "productId" = 'p_3896f447209b423bb43b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4256' AND a."id" = 'p_3896f447209b423bb43b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b');
DELETE FROM "Product" WHERE "id" = 'p_3896f447209b423bb43b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3896f447209b423bb43b');

-- [cross, owner] Bimaks 3 kg → BIMAX, қор-оқ чўққилар, пакет 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8aaa35813ada4e6fa365', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8aaa35813ada4e6fa365' AND b."id" = 'zn_r3639'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8aaa35813ada4e6fa365' AND y."productId" = 'zn_r3639') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3639' WHERE "productId" = 'p_8aaa35813ada4e6fa365' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365');
UPDATE "PriceHistory" SET "productId" = 'zn_r3639' WHERE "productId" = 'p_8aaa35813ada4e6fa365' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3639', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8aaa35813ada4e6fa365' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8aaa35813ada4e6fa365' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3639');
UPDATE "CartItem" SET "productId" = 'zn_r3639' WHERE "productId" = 'p_8aaa35813ada4e6fa365' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3639' AND a."id" = 'p_8aaa35813ada4e6fa365' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365');
DELETE FROM "Product" WHERE "id" = 'p_8aaa35813ada4e6fa365' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8aaa35813ada4e6fa365');

-- [cross, owner] Bimaks 400 g → Порошок стираль. Бимакс сила цвета автомат, 400 g к/у
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_eb460c9a8c2f4e2394f5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_eb460c9a8c2f4e2394f5' AND b."id" = 'zn_r911'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_eb460c9a8c2f4e2394f5' AND y."productId" = 'zn_r911') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r911' WHERE "productId" = 'p_eb460c9a8c2f4e2394f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5');
UPDATE "PriceHistory" SET "productId" = 'zn_r911' WHERE "productId" = 'p_eb460c9a8c2f4e2394f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r911', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_eb460c9a8c2f4e2394f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_eb460c9a8c2f4e2394f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r911');
UPDATE "CartItem" SET "productId" = 'zn_r911' WHERE "productId" = 'p_eb460c9a8c2f4e2394f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r911' AND a."id" = 'p_eb460c9a8c2f4e2394f5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5');
DELETE FROM "Product" WHERE "id" = 'p_eb460c9a8c2f4e2394f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eb460c9a8c2f4e2394f5');

-- [cross, owner] Bingo gel 3000 g → Bingo siyah black 50yikama 3 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e400ab31695d46b9bd6d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e400ab31695d46b9bd6d' AND b."id" = 'zn_r1725'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e400ab31695d46b9bd6d' AND y."productId" = 'zn_r1725') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1725' WHERE "productId" = 'p_e400ab31695d46b9bd6d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d');
UPDATE "PriceHistory" SET "productId" = 'zn_r1725' WHERE "productId" = 'p_e400ab31695d46b9bd6d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1725', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e400ab31695d46b9bd6d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e400ab31695d46b9bd6d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1725');
UPDATE "CartItem" SET "productId" = 'zn_r1725' WHERE "productId" = 'p_e400ab31695d46b9bd6d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1725' AND a."id" = 'p_e400ab31695d46b9bd6d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d');
DELETE FROM "Product" WHERE "id" = 'p_e400ab31695d46b9bd6d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e400ab31695d46b9bd6d');

-- [cross, owner] Bliss 1 l kim → Bliss SOK 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_124161b53753403595e9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_124161b53753403595e9' AND b."id" = 'zn_r639'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_124161b53753403595e9' AND y."productId" = 'zn_r639') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r639' WHERE "productId" = 'p_124161b53753403595e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9');
UPDATE "PriceHistory" SET "productId" = 'zn_r639' WHERE "productId" = 'p_124161b53753403595e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r639', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_124161b53753403595e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_124161b53753403595e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r639');
UPDATE "CartItem" SET "productId" = 'zn_r639' WHERE "productId" = 'p_124161b53753403595e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r639' AND a."id" = 'p_124161b53753403595e9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9');
DELETE FROM "Product" WHERE "id" = 'p_124161b53753403595e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_124161b53753403595e9');

-- [cross, checked] Bo'tqa Malyutka 350 g → Малютка Gold 350 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0bf24fd4c37e426fb9ff', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0bf24fd4c37e426fb9ff' AND b."id" = 'zn_r5571'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0bf24fd4c37e426fb9ff' AND y."productId" = 'zn_r5571') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5571' WHERE "productId" = 'p_0bf24fd4c37e426fb9ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff');
UPDATE "PriceHistory" SET "productId" = 'zn_r5571' WHERE "productId" = 'p_0bf24fd4c37e426fb9ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5571', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0bf24fd4c37e426fb9ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0bf24fd4c37e426fb9ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5571');
UPDATE "CartItem" SET "productId" = 'zn_r5571' WHERE "productId" = 'p_0bf24fd4c37e426fb9ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5571' AND a."id" = 'p_0bf24fd4c37e426fb9ff' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff');
DELETE FROM "Product" WHERE "id" = 'p_0bf24fd4c37e426fb9ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0bf24fd4c37e426fb9ff');

-- [cross, checked] Bo'tqa Nestle 200 g → Nestle kasha ris 200gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_b83ac5c19a674f2aa0e7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b83ac5c19a674f2aa0e7' AND b."id" = 'an_18136'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b83ac5c19a674f2aa0e7' AND y."productId" = 'an_18136') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18136' WHERE "productId" = 'p_b83ac5c19a674f2aa0e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7');
UPDATE "PriceHistory" SET "productId" = 'an_18136' WHERE "productId" = 'p_b83ac5c19a674f2aa0e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18136', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b83ac5c19a674f2aa0e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b83ac5c19a674f2aa0e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18136');
UPDATE "CartItem" SET "productId" = 'an_18136' WHERE "productId" = 'p_b83ac5c19a674f2aa0e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18136' AND a."id" = 'p_b83ac5c19a674f2aa0e7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7');
DELETE FROM "Product" WHERE "id" = 'p_b83ac5c19a674f2aa0e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b83ac5c19a674f2aa0e7');

-- [cross, checked] Bo'tqa Vinni 200 g → Винни, гуручли, 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_801b5a50ceeb4fda97ac', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_801b5a50ceeb4fda97ac' AND b."id" = 'zl_10466'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_801b5a50ceeb4fda97ac' AND y."productId" = 'zl_10466') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10466' WHERE "productId" = 'p_801b5a50ceeb4fda97ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac');
UPDATE "PriceHistory" SET "productId" = 'zl_10466' WHERE "productId" = 'p_801b5a50ceeb4fda97ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10466', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_801b5a50ceeb4fda97ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_801b5a50ceeb4fda97ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10466');
UPDATE "CartItem" SET "productId" = 'zl_10466' WHERE "productId" = 'p_801b5a50ceeb4fda97ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10466' AND a."id" = 'p_801b5a50ceeb4fda97ac' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac');
DELETE FROM "Product" WHERE "id" = 'p_801b5a50ceeb4fda97ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_801b5a50ceeb4fda97ac');

-- [cross, checked] Bondi pryure 90 g → Bondi pyure, olma va nok 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0b886e0ea8cf4153a91b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0b886e0ea8cf4153a91b' AND b."id" = 'an_18581'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0b886e0ea8cf4153a91b' AND y."productId" = 'an_18581') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18581' WHERE "productId" = 'p_0b886e0ea8cf4153a91b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b');
UPDATE "PriceHistory" SET "productId" = 'an_18581' WHERE "productId" = 'p_0b886e0ea8cf4153a91b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18581', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0b886e0ea8cf4153a91b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0b886e0ea8cf4153a91b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18581');
UPDATE "CartItem" SET "productId" = 'an_18581' WHERE "productId" = 'p_0b886e0ea8cf4153a91b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18581' AND a."id" = 'p_0b886e0ea8cf4153a91b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b');
DELETE FROM "Product" WHERE "id" = 'p_0b886e0ea8cf4153a91b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0b886e0ea8cf4153a91b');

-- [cross, checked] Bonpari 100 g → БонПари, мармелад яккашохлар шаҳарчаси 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5fdb8e5004a9448e9faa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5fdb8e5004a9448e9faa' AND b."id" = 'zn_r3210'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5fdb8e5004a9448e9faa' AND y."productId" = 'zn_r3210') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3210' WHERE "productId" = 'p_5fdb8e5004a9448e9faa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa');
UPDATE "PriceHistory" SET "productId" = 'zn_r3210' WHERE "productId" = 'p_5fdb8e5004a9448e9faa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3210', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5fdb8e5004a9448e9faa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5fdb8e5004a9448e9faa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3210');
UPDATE "CartItem" SET "productId" = 'zn_r3210' WHERE "productId" = 'p_5fdb8e5004a9448e9faa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3210' AND a."id" = 'p_5fdb8e5004a9448e9faa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa');
DELETE FROM "Product" WHERE "id" = 'p_5fdb8e5004a9448e9faa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fdb8e5004a9448e9faa');

-- [cross, checked] Brando tayoqchalar chokolat → Brundo 009 tayoqcha
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e394611496c445abb96c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e394611496c445abb96c' AND b."id" = 'zl_22741'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e394611496c445abb96c' AND y."productId" = 'zl_22741') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22741' WHERE "productId" = 'p_e394611496c445abb96c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c');
UPDATE "PriceHistory" SET "productId" = 'zl_22741' WHERE "productId" = 'p_e394611496c445abb96c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22741', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e394611496c445abb96c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e394611496c445abb96c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22741');
UPDATE "CartItem" SET "productId" = 'zl_22741' WHERE "productId" = 'p_e394611496c445abb96c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22741' AND a."id" = 'p_e394611496c445abb96c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c');
DELETE FROM "Product" WHERE "id" = 'p_e394611496c445abb96c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e394611496c445abb96c');

-- [cross, checked] Chernogolovka shisha 0,5 l → Черноголовка, 0,5 L BURATINO
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5c4ef483a6414292b12d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5c4ef483a6414292b12d' AND b."id" = 'zn_r5370'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5c4ef483a6414292b12d' AND y."productId" = 'zn_r5370') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5370' WHERE "productId" = 'p_5c4ef483a6414292b12d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d');
UPDATE "PriceHistory" SET "productId" = 'zn_r5370' WHERE "productId" = 'p_5c4ef483a6414292b12d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5370', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5c4ef483a6414292b12d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5c4ef483a6414292b12d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5370');
UPDATE "CartItem" SET "productId" = 'zn_r5370' WHERE "productId" = 'p_5c4ef483a6414292b12d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5370' AND a."id" = 'p_5c4ef483a6414292b12d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d');
DELETE FROM "Product" WHERE "id" = 'p_5c4ef483a6414292b12d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5c4ef483a6414292b12d');

-- [cross, checked] Chetos 45 g → Снеки кукурузные Чиитос (сыр,кетчуп) 45 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6adfbcfaf7fa4d578186', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6adfbcfaf7fa4d578186' AND b."id" = 'zl_18392'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6adfbcfaf7fa4d578186' AND y."productId" = 'zl_18392') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18392' WHERE "productId" = 'p_6adfbcfaf7fa4d578186' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186');
UPDATE "PriceHistory" SET "productId" = 'zl_18392' WHERE "productId" = 'p_6adfbcfaf7fa4d578186' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18392', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6adfbcfaf7fa4d578186' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6adfbcfaf7fa4d578186' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18392');
UPDATE "CartItem" SET "productId" = 'zl_18392' WHERE "productId" = 'p_6adfbcfaf7fa4d578186' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18392' AND a."id" = 'p_6adfbcfaf7fa4d578186' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186');
DELETE FROM "Product" WHERE "id" = 'p_6adfbcfaf7fa4d578186' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6adfbcfaf7fa4d578186');

-- [cross, checked] Chips Cheers 210 g → Картофельные чипсы "CHEERS" со вкусом "Сыр" 210 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f676d15904b34e27b1e0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f676d15904b34e27b1e0' AND b."id" = 'zn_r4274'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f676d15904b34e27b1e0' AND y."productId" = 'zn_r4274') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4274' WHERE "productId" = 'p_f676d15904b34e27b1e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0');
UPDATE "PriceHistory" SET "productId" = 'zn_r4274' WHERE "productId" = 'p_f676d15904b34e27b1e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4274', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f676d15904b34e27b1e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f676d15904b34e27b1e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4274');
UPDATE "CartItem" SET "productId" = 'zn_r4274' WHERE "productId" = 'p_f676d15904b34e27b1e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4274' AND a."id" = 'p_f676d15904b34e27b1e0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0');
DELETE FROM "Product" WHERE "id" = 'p_f676d15904b34e27b1e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f676d15904b34e27b1e0');

-- [cross, checked] Chips Cheers 70 g → Картофельные чипсы "CHEERS" cо вкусом "Cметана и зелень" 70 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8e93ed709ef742f2a779', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8e93ed709ef742f2a779' AND b."id" = 'zn_r5331'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8e93ed709ef742f2a779' AND y."productId" = 'zn_r5331') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5331' WHERE "productId" = 'p_8e93ed709ef742f2a779' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779');
UPDATE "PriceHistory" SET "productId" = 'zn_r5331' WHERE "productId" = 'p_8e93ed709ef742f2a779' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5331', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8e93ed709ef742f2a779' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8e93ed709ef742f2a779' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5331');
UPDATE "CartItem" SET "productId" = 'zn_r5331' WHERE "productId" = 'p_8e93ed709ef742f2a779' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5331' AND a."id" = 'p_8e93ed709ef742f2a779' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779');
DELETE FROM "Product" WHERE "id" = 'p_8e93ed709ef742f2a779' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e93ed709ef742f2a779');

-- [cross, checked] Chokokrem → Chococream с Орехами 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_20164400ca004c7091ba', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_20164400ca004c7091ba' AND b."id" = 'zl_10010'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_20164400ca004c7091ba' AND y."productId" = 'zl_10010') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10010' WHERE "productId" = 'p_20164400ca004c7091ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba');
UPDATE "PriceHistory" SET "productId" = 'zl_10010' WHERE "productId" = 'p_20164400ca004c7091ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10010', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_20164400ca004c7091ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_20164400ca004c7091ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10010');
UPDATE "CartItem" SET "productId" = 'zl_10010' WHERE "productId" = 'p_20164400ca004c7091ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10010' AND a."id" = 'p_20164400ca004c7091ba' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba');
DELETE FROM "Product" WHERE "id" = 'p_20164400ca004c7091ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20164400ca004c7091ba');

-- [cross, checked] Chortog 05 premium → Chortoq, Premium шиша бутилка 0.5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_9927b033c4364d4cb0bf', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9927b033c4364d4cb0bf' AND b."id" = 'zn_r1914'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9927b033c4364d4cb0bf' AND y."productId" = 'zn_r1914') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1914' WHERE "productId" = 'p_9927b033c4364d4cb0bf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf');
UPDATE "PriceHistory" SET "productId" = 'zn_r1914' WHERE "productId" = 'p_9927b033c4364d4cb0bf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1914', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9927b033c4364d4cb0bf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9927b033c4364d4cb0bf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1914');
UPDATE "CartItem" SET "productId" = 'zn_r1914' WHERE "productId" = 'p_9927b033c4364d4cb0bf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1914' AND a."id" = 'p_9927b033c4364d4cb0bf' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf');
DELETE FROM "Product" WHERE "id" = 'p_9927b033c4364d4cb0bf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9927b033c4364d4cb0bf');

-- [cross, checked] Choy best ifor 25 → Бест теа чай черн яблоко 25 пакет
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6f824aeacc364e909ea7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6f824aeacc364e909ea7' AND b."id" = 'zn_r6657'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6f824aeacc364e909ea7' AND y."productId" = 'zn_r6657') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6657' WHERE "productId" = 'p_6f824aeacc364e909ea7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7');
UPDATE "PriceHistory" SET "productId" = 'zn_r6657' WHERE "productId" = 'p_6f824aeacc364e909ea7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6657', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6f824aeacc364e909ea7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6f824aeacc364e909ea7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6657');
UPDATE "CartItem" SET "productId" = 'zn_r6657' WHERE "productId" = 'p_6f824aeacc364e909ea7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6657' AND a."id" = 'p_6f824aeacc364e909ea7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7');
DELETE FROM "Product" WHERE "id" = 'p_6f824aeacc364e909ea7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6f824aeacc364e909ea7');

-- [cross, checked] Choy Fuse Tea 1 l → Fuse Tea 1 L YALPIZ
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_444b0a6e49374ad8b1da', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_444b0a6e49374ad8b1da' AND b."id" = 'zn_r5474'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_444b0a6e49374ad8b1da' AND y."productId" = 'zn_r5474') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5474' WHERE "productId" = 'p_444b0a6e49374ad8b1da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da');
UPDATE "PriceHistory" SET "productId" = 'zn_r5474' WHERE "productId" = 'p_444b0a6e49374ad8b1da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5474', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_444b0a6e49374ad8b1da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_444b0a6e49374ad8b1da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5474');
UPDATE "CartItem" SET "productId" = 'zn_r5474' WHERE "productId" = 'p_444b0a6e49374ad8b1da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5474' AND a."id" = 'p_444b0a6e49374ad8b1da' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da');
DELETE FROM "Product" WHERE "id" = 'p_444b0a6e49374ad8b1da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_444b0a6e49374ad8b1da');

-- [cross, checked] Choy piala 1 l → Piala Ice Tea limonli ko'k choy 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_fec5aff271b240d3b6f0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fec5aff271b240d3b6f0' AND b."id" = 'an_22385'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fec5aff271b240d3b6f0' AND y."productId" = 'an_22385') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22385' WHERE "productId" = 'p_fec5aff271b240d3b6f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0');
UPDATE "PriceHistory" SET "productId" = 'an_22385' WHERE "productId" = 'p_fec5aff271b240d3b6f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22385', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fec5aff271b240d3b6f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fec5aff271b240d3b6f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22385');
UPDATE "CartItem" SET "productId" = 'an_22385' WHERE "productId" = 'p_fec5aff271b240d3b6f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22385' AND a."id" = 'p_fec5aff271b240d3b6f0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0');
DELETE FROM "Product" WHERE "id" = 'p_fec5aff271b240d3b6f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fec5aff271b240d3b6f0');

-- [cross, checked] Choy Tudor 100 g → Тудор Чай Английский Завтрак 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_76756e460a9146fcbdc3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_76756e460a9146fcbdc3' AND b."id" = 'zl_10642'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_76756e460a9146fcbdc3' AND y."productId" = 'zl_10642') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10642' WHERE "productId" = 'p_76756e460a9146fcbdc3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3');
UPDATE "PriceHistory" SET "productId" = 'zl_10642' WHERE "productId" = 'p_76756e460a9146fcbdc3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10642', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_76756e460a9146fcbdc3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_76756e460a9146fcbdc3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10642');
UPDATE "CartItem" SET "productId" = 'zl_10642' WHERE "productId" = 'p_76756e460a9146fcbdc3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10642' AND a."id" = 'p_76756e460a9146fcbdc3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3');
DELETE FROM "Product" WHERE "id" = 'p_76756e460a9146fcbdc3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_76756e460a9146fcbdc3');

-- [cross, checked] Cola germani 330 ml → Coca-Cola, 0.33 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_21e28cc89cee4ccd86c8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_21e28cc89cee4ccd86c8' AND b."id" = 'zl_11114'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_21e28cc89cee4ccd86c8' AND y."productId" = 'zl_11114') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11114' WHERE "productId" = 'p_21e28cc89cee4ccd86c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8');
UPDATE "PriceHistory" SET "productId" = 'zl_11114' WHERE "productId" = 'p_21e28cc89cee4ccd86c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11114', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_21e28cc89cee4ccd86c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_21e28cc89cee4ccd86c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11114');
UPDATE "CartItem" SET "productId" = 'zl_11114' WHERE "productId" = 'p_21e28cc89cee4ccd86c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11114' AND a."id" = 'p_21e28cc89cee4ccd86c8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8');
DELETE FROM "Product" WHERE "id" = 'p_21e28cc89cee4ccd86c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21e28cc89cee4ccd86c8');

-- [cross, checked] Colgate 50 ml → Colgate, TripleAction, 50 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_dbd6d9cb1f6f4aea93a1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dbd6d9cb1f6f4aea93a1' AND b."id" = 'zl_11626'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dbd6d9cb1f6f4aea93a1' AND y."productId" = 'zl_11626') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11626' WHERE "productId" = 'p_dbd6d9cb1f6f4aea93a1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1');
UPDATE "PriceHistory" SET "productId" = 'zl_11626' WHERE "productId" = 'p_dbd6d9cb1f6f4aea93a1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11626', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dbd6d9cb1f6f4aea93a1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dbd6d9cb1f6f4aea93a1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11626');
UPDATE "CartItem" SET "productId" = 'zl_11626' WHERE "productId" = 'p_dbd6d9cb1f6f4aea93a1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11626' AND a."id" = 'p_dbd6d9cb1f6f4aea93a1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1');
DELETE FROM "Product" WHERE "id" = 'p_dbd6d9cb1f6f4aea93a1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6d9cb1f6f4aea93a1');

-- [cross, checked] Da Da 200 ml → Da Da, Тропик Tetra Pak 0,2 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_59700441c80a4cebad5a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_59700441c80a4cebad5a' AND b."id" = 'bs_10759'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_59700441c80a4cebad5a' AND y."productId" = 'bs_10759') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10759' WHERE "productId" = 'p_59700441c80a4cebad5a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a');
UPDATE "PriceHistory" SET "productId" = 'bs_10759' WHERE "productId" = 'p_59700441c80a4cebad5a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10759', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_59700441c80a4cebad5a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_59700441c80a4cebad5a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10759');
UPDATE "CartItem" SET "productId" = 'bs_10759' WHERE "productId" = 'p_59700441c80a4cebad5a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10759' AND a."id" = 'p_59700441c80a4cebad5a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a');
DELETE FROM "Product" WHERE "id" = 'p_59700441c80a4cebad5a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_59700441c80a4cebad5a');

-- [cross, checked] Da Da leto 0,5 l kim → Da Da, L’eto нок-киви пэт бутилка 0,5 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_c05273ed100c438a80b0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c05273ed100c438a80b0' AND b."id" = 'bs_12587'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c05273ed100c438a80b0' AND y."productId" = 'bs_12587') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12587' WHERE "productId" = 'p_c05273ed100c438a80b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0');
UPDATE "PriceHistory" SET "productId" = 'bs_12587' WHERE "productId" = 'p_c05273ed100c438a80b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12587', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c05273ed100c438a80b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c05273ed100c438a80b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12587');
UPDATE "CartItem" SET "productId" = 'bs_12587' WHERE "productId" = 'p_c05273ed100c438a80b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12587' AND a."id" = 'p_c05273ed100c438a80b0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0');
DELETE FROM "Product" WHERE "id" = 'p_c05273ed100c438a80b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c05273ed100c438a80b0');

-- [cross, checked] Da Da leto 1 l → Da Da L'eto nok va kivi, PET butilkada 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_557a56d57da24495b4c4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_557a56d57da24495b4c4' AND b."id" = 'an_21608'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_557a56d57da24495b4c4' AND y."productId" = 'an_21608') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21608' WHERE "productId" = 'p_557a56d57da24495b4c4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4');
UPDATE "PriceHistory" SET "productId" = 'an_21608' WHERE "productId" = 'p_557a56d57da24495b4c4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21608', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_557a56d57da24495b4c4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_557a56d57da24495b4c4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21608');
UPDATE "CartItem" SET "productId" = 'an_21608' WHERE "productId" = 'p_557a56d57da24495b4c4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21608' AND a."id" = 'p_557a56d57da24495b4c4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4');
DELETE FROM "Product" WHERE "id" = 'p_557a56d57da24495b4c4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_557a56d57da24495b4c4');

-- [cross, checked] Da Da sok 0,95 l → Da Da Олмадан тинитилган нектар Tetra Pak 0,95 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_052f2870fb1b4d7e8277', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_052f2870fb1b4d7e8277' AND b."id" = 'zn_r532'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_052f2870fb1b4d7e8277' AND y."productId" = 'zn_r532') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r532' WHERE "productId" = 'p_052f2870fb1b4d7e8277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277');
UPDATE "PriceHistory" SET "productId" = 'zn_r532' WHERE "productId" = 'p_052f2870fb1b4d7e8277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r532', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_052f2870fb1b4d7e8277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_052f2870fb1b4d7e8277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r532');
UPDATE "CartItem" SET "productId" = 'zn_r532' WHERE "productId" = 'p_052f2870fb1b4d7e8277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r532' AND a."id" = 'p_052f2870fb1b4d7e8277' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277');
DELETE FROM "Product" WHERE "id" = 'p_052f2870fb1b4d7e8277' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_052f2870fb1b4d7e8277');

-- [cross, checked] Danone yogurt 270 g → Danone живой йогурт банан 270 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_fc5c2d6a95964c4cac2a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fc5c2d6a95964c4cac2a' AND b."id" = 'bs_13452'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fc5c2d6a95964c4cac2a' AND y."productId" = 'bs_13452') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13452' WHERE "productId" = 'p_fc5c2d6a95964c4cac2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a');
UPDATE "PriceHistory" SET "productId" = 'bs_13452' WHERE "productId" = 'p_fc5c2d6a95964c4cac2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13452', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fc5c2d6a95964c4cac2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fc5c2d6a95964c4cac2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13452');
UPDATE "CartItem" SET "productId" = 'bs_13452' WHERE "productId" = 'p_fc5c2d6a95964c4cac2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13452' AND a."id" = 'p_fc5c2d6a95964c4cac2a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a');
DELETE FROM "Product" WHERE "id" = 'p_fc5c2d6a95964c4cac2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fc5c2d6a95964c4cac2a');

-- [cross, checked] Dena sok 0,33 l → Dena, олмалар 0,33 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5e4ed919e2b64af4952d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5e4ed919e2b64af4952d' AND b."id" = 'zn_r7019'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5e4ed919e2b64af4952d' AND y."productId" = 'zn_r7019') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7019' WHERE "productId" = 'p_5e4ed919e2b64af4952d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d');
UPDATE "PriceHistory" SET "productId" = 'zn_r7019' WHERE "productId" = 'p_5e4ed919e2b64af4952d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7019', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5e4ed919e2b64af4952d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5e4ed919e2b64af4952d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7019');
UPDATE "CartItem" SET "productId" = 'zn_r7019' WHERE "productId" = 'p_5e4ed919e2b64af4952d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7019' AND a."id" = 'p_5e4ed919e2b64af4952d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d');
DELETE FROM "Product" WHERE "id" = 'p_5e4ed919e2b64af4952d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5e4ed919e2b64af4952d');

-- [cross, checked] Denazavrik → Denazavrik, мультимева, 0,2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3da227fe19954f9b8718', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3da227fe19954f9b8718' AND b."id" = 'zn_r7018'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3da227fe19954f9b8718' AND y."productId" = 'zn_r7018') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7018' WHERE "productId" = 'p_3da227fe19954f9b8718' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718');
UPDATE "PriceHistory" SET "productId" = 'zn_r7018' WHERE "productId" = 'p_3da227fe19954f9b8718' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7018', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3da227fe19954f9b8718' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3da227fe19954f9b8718' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7018');
UPDATE "CartItem" SET "productId" = 'zn_r7018' WHERE "productId" = 'p_3da227fe19954f9b8718' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7018' AND a."id" = 'p_3da227fe19954f9b8718' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718');
DELETE FROM "Product" WHERE "id" = 'p_3da227fe19954f9b8718' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3da227fe19954f9b8718');

-- [cross, checked] Desert faretti 400 g → Faretti trufel torti 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d76983830afb4906821f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d76983830afb4906821f' AND b."id" = 'an_20513'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d76983830afb4906821f' AND y."productId" = 'an_20513') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20513' WHERE "productId" = 'p_d76983830afb4906821f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f');
UPDATE "PriceHistory" SET "productId" = 'an_20513' WHERE "productId" = 'p_d76983830afb4906821f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20513', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d76983830afb4906821f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d76983830afb4906821f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20513');
UPDATE "CartItem" SET "productId" = 'an_20513' WHERE "productId" = 'p_d76983830afb4906821f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20513' AND a."id" = 'p_d76983830afb4906821f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f');
DELETE FROM "Product" WHERE "id" = 'p_d76983830afb4906821f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d76983830afb4906821f');

-- [cross, checked] Dizzy 0.33 → Dizzy, Энерджи Original шиша бутилка 0,33 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_bf2fbd1875f242d08943', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bf2fbd1875f242d08943' AND b."id" = 'zl_11276'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bf2fbd1875f242d08943' AND y."productId" = 'zl_11276') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11276' WHERE "productId" = 'p_bf2fbd1875f242d08943' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943');
UPDATE "PriceHistory" SET "productId" = 'zl_11276' WHERE "productId" = 'p_bf2fbd1875f242d08943' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11276', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bf2fbd1875f242d08943' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bf2fbd1875f242d08943' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11276');
UPDATE "CartItem" SET "productId" = 'zl_11276' WHERE "productId" = 'p_bf2fbd1875f242d08943' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11276' AND a."id" = 'p_bf2fbd1875f242d08943' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943');
DELETE FROM "Product" WHERE "id" = 'p_bf2fbd1875f242d08943' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bf2fbd1875f242d08943');

-- [cross, checked] Dobriy sok 2000 g → Добрый, Олма нектарли тетра пак 2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_ae8b39a3dccc4f2d80f6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ae8b39a3dccc4f2d80f6' AND b."id" = 'zn_r5876'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ae8b39a3dccc4f2d80f6' AND y."productId" = 'zn_r5876') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5876' WHERE "productId" = 'p_ae8b39a3dccc4f2d80f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6');
UPDATE "PriceHistory" SET "productId" = 'zn_r5876' WHERE "productId" = 'p_ae8b39a3dccc4f2d80f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5876', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ae8b39a3dccc4f2d80f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ae8b39a3dccc4f2d80f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5876');
UPDATE "CartItem" SET "productId" = 'zn_r5876' WHERE "productId" = 'p_ae8b39a3dccc4f2d80f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5876' AND a."id" = 'p_ae8b39a3dccc4f2d80f6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6');
DELETE FROM "Product" WHERE "id" = 'p_ae8b39a3dccc4f2d80f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ae8b39a3dccc4f2d80f6');

-- [cross, checked] Doshirak 90 g → Доширак,tovuq 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8ee5b9c7ff3c48ffb9c3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8ee5b9c7ff3c48ffb9c3' AND b."id" = 'zn_r5385'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8ee5b9c7ff3c48ffb9c3' AND y."productId" = 'zn_r5385') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5385' WHERE "productId" = 'p_8ee5b9c7ff3c48ffb9c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3');
UPDATE "PriceHistory" SET "productId" = 'zn_r5385' WHERE "productId" = 'p_8ee5b9c7ff3c48ffb9c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5385', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8ee5b9c7ff3c48ffb9c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8ee5b9c7ff3c48ffb9c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5385');
UPDATE "CartItem" SET "productId" = 'zn_r5385' WHERE "productId" = 'p_8ee5b9c7ff3c48ffb9c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5385' AND a."id" = 'p_8ee5b9c7ff3c48ffb9c3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3');
DELETE FROM "Product" WHERE "id" = 'p_8ee5b9c7ff3c48ffb9c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8ee5b9c7ff3c48ffb9c3');

-- [cross, checked] Draje tiktak 16 g → Tic Tac, Апелтсинли драже 16 g қути
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a58652bb901847eeb25f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a58652bb901847eeb25f' AND b."id" = 'zl_13659'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a58652bb901847eeb25f' AND y."productId" = 'zl_13659') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13659' WHERE "productId" = 'p_a58652bb901847eeb25f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f');
UPDATE "PriceHistory" SET "productId" = 'zl_13659' WHERE "productId" = 'p_a58652bb901847eeb25f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13659', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a58652bb901847eeb25f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a58652bb901847eeb25f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13659');
UPDATE "CartItem" SET "productId" = 'zl_13659' WHERE "productId" = 'p_a58652bb901847eeb25f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13659' AND a."id" = 'p_a58652bb901847eeb25f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f');
DELETE FROM "Product" WHERE "id" = 'p_a58652bb901847eeb25f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a58652bb901847eeb25f');

-- [cross, checked] Dubay choy 95 1 kg → 95 choy kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1f42525dba804b718977', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1f42525dba804b718977' AND b."id" = 'zl_20116'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1f42525dba804b718977' AND y."productId" = 'zl_20116') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20116' WHERE "productId" = 'p_1f42525dba804b718977' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977');
UPDATE "PriceHistory" SET "productId" = 'zl_20116' WHERE "productId" = 'p_1f42525dba804b718977' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20116', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1f42525dba804b718977' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1f42525dba804b718977' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20116');
UPDATE "CartItem" SET "productId" = 'zl_20116' WHERE "productId" = 'p_1f42525dba804b718977' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20116' AND a."id" = 'p_1f42525dba804b718977' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977');
DELETE FROM "Product" WHERE "id" = 'p_1f42525dba804b718977' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1f42525dba804b718977');

-- [cross, checked] Duru 106 → Дуру сакура 106 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6ce15ab2ec5443d18f69', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6ce15ab2ec5443d18f69' AND b."id" = 'zn_r6951'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6ce15ab2ec5443d18f69' AND y."productId" = 'zn_r6951') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6951' WHERE "productId" = 'p_6ce15ab2ec5443d18f69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69');
UPDATE "PriceHistory" SET "productId" = 'zn_r6951' WHERE "productId" = 'p_6ce15ab2ec5443d18f69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6951', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6ce15ab2ec5443d18f69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6ce15ab2ec5443d18f69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6951');
UPDATE "CartItem" SET "productId" = 'zn_r6951' WHERE "productId" = 'p_6ce15ab2ec5443d18f69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6951' AND a."id" = 'p_6ce15ab2ec5443d18f69' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69');
DELETE FROM "Product" WHERE "id" = 'p_6ce15ab2ec5443d18f69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce15ab2ec5443d18f69');

-- [cross, checked] Duru 400 g → Duru Nem Bombasi Shampun 400 ml Mix
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2db869c9ad3a4ab2afe8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2db869c9ad3a4ab2afe8' AND b."id" = 'zl_20032'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2db869c9ad3a4ab2afe8' AND y."productId" = 'zl_20032') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20032' WHERE "productId" = 'p_2db869c9ad3a4ab2afe8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8');
UPDATE "PriceHistory" SET "productId" = 'zl_20032' WHERE "productId" = 'p_2db869c9ad3a4ab2afe8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20032', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2db869c9ad3a4ab2afe8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2db869c9ad3a4ab2afe8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20032');
UPDATE "CartItem" SET "productId" = 'zl_20032' WHERE "productId" = 'p_2db869c9ad3a4ab2afe8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20032' AND a."id" = 'p_2db869c9ad3a4ab2afe8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8');
DELETE FROM "Product" WHERE "id" = 'p_2db869c9ad3a4ab2afe8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db869c9ad3a4ab2afe8');

-- [cross, checked] Duru sovun 165 g → Duru jasmin мыло 165 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_628d1a7d468944f49846', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_628d1a7d468944f49846' AND b."id" = 'zn_r4449'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_628d1a7d468944f49846' AND y."productId" = 'zn_r4449') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4449' WHERE "productId" = 'p_628d1a7d468944f49846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846');
UPDATE "PriceHistory" SET "productId" = 'zn_r4449' WHERE "productId" = 'p_628d1a7d468944f49846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4449', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_628d1a7d468944f49846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_628d1a7d468944f49846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4449');
UPDATE "CartItem" SET "productId" = 'zn_r4449' WHERE "productId" = 'p_628d1a7d468944f49846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4449' AND a."id" = 'p_628d1a7d468944f49846' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846');
DELETE FROM "Product" WHERE "id" = 'p_628d1a7d468944f49846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_628d1a7d468944f49846');

-- [cross, checked] Elseve 200 ml → Elseve, орзу узунлиги, 200 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_ec572d577e88419b80af', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ec572d577e88419b80af' AND b."id" = 'zn_r7608'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ec572d577e88419b80af' AND y."productId" = 'zn_r7608') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7608' WHERE "productId" = 'p_ec572d577e88419b80af' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af');
UPDATE "PriceHistory" SET "productId" = 'zn_r7608' WHERE "productId" = 'p_ec572d577e88419b80af' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7608', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ec572d577e88419b80af' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ec572d577e88419b80af' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7608');
UPDATE "CartItem" SET "productId" = 'zn_r7608' WHERE "productId" = 'p_ec572d577e88419b80af' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7608' AND a."id" = 'p_ec572d577e88419b80af' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af');
DELETE FROM "Product" WHERE "id" = 'p_ec572d577e88419b80af' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ec572d577e88419b80af');

-- [cross, checked] Fagottini puffitto125 g → Yashkino olma jemli fagottini 125 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_7a75d3f181124138a8fb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7a75d3f181124138a8fb' AND b."id" = 'an_22895'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7a75d3f181124138a8fb' AND y."productId" = 'an_22895') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22895' WHERE "productId" = 'p_7a75d3f181124138a8fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb');
UPDATE "PriceHistory" SET "productId" = 'an_22895' WHERE "productId" = 'p_7a75d3f181124138a8fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22895', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7a75d3f181124138a8fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7a75d3f181124138a8fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22895');
UPDATE "CartItem" SET "productId" = 'an_22895' WHERE "productId" = 'p_7a75d3f181124138a8fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22895' AND a."id" = 'p_7a75d3f181124138a8fb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb');
DELETE FROM "Product" WHERE "id" = 'p_7a75d3f181124138a8fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7a75d3f181124138a8fb');

-- [cross, checked] Fella sok 125 → Fella yashil olma ta'mli sovutilgan choy, tetra pakda 0,125 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5ce1d07dad074e79ba1a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5ce1d07dad074e79ba1a' AND b."id" = 'an_17849'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5ce1d07dad074e79ba1a' AND y."productId" = 'an_17849') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17849' WHERE "productId" = 'p_5ce1d07dad074e79ba1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a');
UPDATE "PriceHistory" SET "productId" = 'an_17849' WHERE "productId" = 'p_5ce1d07dad074e79ba1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17849', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5ce1d07dad074e79ba1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5ce1d07dad074e79ba1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17849');
UPDATE "CartItem" SET "productId" = 'an_17849' WHERE "productId" = 'p_5ce1d07dad074e79ba1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17849' AND a."id" = 'p_5ce1d07dad074e79ba1a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a');
DELETE FROM "Product" WHERE "id" = 'p_5ce1d07dad074e79ba1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ce1d07dad074e79ba1a');

-- [cross, checked] Ferrero Rocher 75 g → Ферреро, сутли шоколадли қарсилдоқ 75 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_c52129b4fabd4363aece', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c52129b4fabd4363aece' AND b."id" = 'zl_13650'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c52129b4fabd4363aece' AND y."productId" = 'zl_13650') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13650' WHERE "productId" = 'p_c52129b4fabd4363aece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece');
UPDATE "PriceHistory" SET "productId" = 'zl_13650' WHERE "productId" = 'p_c52129b4fabd4363aece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13650', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c52129b4fabd4363aece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c52129b4fabd4363aece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13650');
UPDATE "CartItem" SET "productId" = 'zl_13650' WHERE "productId" = 'p_c52129b4fabd4363aece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13650' AND a."id" = 'p_c52129b4fabd4363aece' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece');
DELETE FROM "Product" WHERE "id" = 'p_c52129b4fabd4363aece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c52129b4fabd4363aece');

-- [cross, checked] Flint → Flint grenki 27 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2fc2c5772cc4420f8413', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2fc2c5772cc4420f8413' AND b."id" = 'an_21974'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2fc2c5772cc4420f8413' AND y."productId" = 'an_21974') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21974' WHERE "productId" = 'p_2fc2c5772cc4420f8413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413');
UPDATE "PriceHistory" SET "productId" = 'an_21974' WHERE "productId" = 'p_2fc2c5772cc4420f8413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21974', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2fc2c5772cc4420f8413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2fc2c5772cc4420f8413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21974');
UPDATE "CartItem" SET "productId" = 'an_21974' WHERE "productId" = 'p_2fc2c5772cc4420f8413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21974' AND a."id" = 'p_2fc2c5772cc4420f8413' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413');
DELETE FROM "Product" WHERE "id" = 'p_2fc2c5772cc4420f8413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2fc2c5772cc4420f8413');

-- [cross, checked] Flint kireshki 60 g → Flint pishloq ta'mli 60 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2ab447d6c0214bd7b7b9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2ab447d6c0214bd7b7b9' AND b."id" = 'an_17379'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2ab447d6c0214bd7b7b9' AND y."productId" = 'an_17379') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17379' WHERE "productId" = 'p_2ab447d6c0214bd7b7b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9');
UPDATE "PriceHistory" SET "productId" = 'an_17379' WHERE "productId" = 'p_2ab447d6c0214bd7b7b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17379', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2ab447d6c0214bd7b7b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2ab447d6c0214bd7b7b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17379');
UPDATE "CartItem" SET "productId" = 'an_17379' WHERE "productId" = 'p_2ab447d6c0214bd7b7b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17379' AND a."id" = 'p_2ab447d6c0214bd7b7b9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9');
DELETE FROM "Product" WHERE "id" = 'p_2ab447d6c0214bd7b7b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2ab447d6c0214bd7b7b9');

-- [cross, checked] Frez mix shisha 275 ml → Freez, Grenadine MIX 0.275 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5ae62f76bc5e48efbd61', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5ae62f76bc5e48efbd61' AND b."id" = 'zl_11039'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5ae62f76bc5e48efbd61' AND y."productId" = 'zl_11039') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11039' WHERE "productId" = 'p_5ae62f76bc5e48efbd61' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61');
UPDATE "PriceHistory" SET "productId" = 'zl_11039' WHERE "productId" = 'p_5ae62f76bc5e48efbd61' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11039', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5ae62f76bc5e48efbd61' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5ae62f76bc5e48efbd61' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11039');
UPDATE "CartItem" SET "productId" = 'zl_11039' WHERE "productId" = 'p_5ae62f76bc5e48efbd61' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11039' AND a."id" = 'p_5ae62f76bc5e48efbd61' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61');
DELETE FROM "Product" WHERE "id" = 'p_5ae62f76bc5e48efbd61' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5ae62f76bc5e48efbd61');

-- [cross, checked] Gel tala 700 g → Tala, шафтоли ифорли, полиэтилен челак 700 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d0377a3a56a14a92ba4f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d0377a3a56a14a92ba4f' AND b."id" = 'zn_r2763'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d0377a3a56a14a92ba4f' AND y."productId" = 'zn_r2763') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2763' WHERE "productId" = 'p_d0377a3a56a14a92ba4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f');
UPDATE "PriceHistory" SET "productId" = 'zn_r2763' WHERE "productId" = 'p_d0377a3a56a14a92ba4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2763', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d0377a3a56a14a92ba4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d0377a3a56a14a92ba4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2763');
UPDATE "CartItem" SET "productId" = 'zn_r2763' WHERE "productId" = 'p_d0377a3a56a14a92ba4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2763' AND a."id" = 'p_d0377a3a56a14a92ba4f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f');
DELETE FROM "Product" WHERE "id" = 'p_d0377a3a56a14a92ba4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d0377a3a56a14a92ba4f');

-- [cross, checked] Glade 300 g → Glade японский сад освежитель 300 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_b67573ed87d144bfa0b5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b67573ed87d144bfa0b5' AND b."id" = 'zn_r1544'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b67573ed87d144bfa0b5' AND y."productId" = 'zn_r1544') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1544' WHERE "productId" = 'p_b67573ed87d144bfa0b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5');
UPDATE "PriceHistory" SET "productId" = 'zn_r1544' WHERE "productId" = 'p_b67573ed87d144bfa0b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1544', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b67573ed87d144bfa0b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b67573ed87d144bfa0b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1544');
UPDATE "CartItem" SET "productId" = 'zn_r1544' WHERE "productId" = 'p_b67573ed87d144bfa0b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1544' AND a."id" = 'p_b67573ed87d144bfa0b5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5');
DELETE FROM "Product" WHERE "id" = 'p_b67573ed87d144bfa0b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b67573ed87d144bfa0b5');

-- [cross, checked] Grenki 100 g → Flint grenki 100 g, assorti
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a7ee7cf635544d2aae62', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a7ee7cf635544d2aae62' AND b."id" = 'an_23808'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a7ee7cf635544d2aae62' AND y."productId" = 'an_23808') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23808' WHERE "productId" = 'p_a7ee7cf635544d2aae62' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62');
UPDATE "PriceHistory" SET "productId" = 'an_23808' WHERE "productId" = 'p_a7ee7cf635544d2aae62' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23808', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a7ee7cf635544d2aae62' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a7ee7cf635544d2aae62' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23808');
UPDATE "CartItem" SET "productId" = 'an_23808' WHERE "productId" = 'p_a7ee7cf635544d2aae62' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23808' AND a."id" = 'p_a7ee7cf635544d2aae62' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62');
DELETE FROM "Product" WHERE "id" = 'p_a7ee7cf635544d2aae62' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7ee7cf635544d2aae62');

-- [cross, checked] Grizzli 110 g → Grizzly tobasko 110 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_179a30d323c04e05a744', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_179a30d323c04e05a744' AND b."id" = 'zn_r2467'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_179a30d323c04e05a744' AND y."productId" = 'zn_r2467') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2467' WHERE "productId" = 'p_179a30d323c04e05a744' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744');
UPDATE "PriceHistory" SET "productId" = 'zn_r2467' WHERE "productId" = 'p_179a30d323c04e05a744' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2467', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_179a30d323c04e05a744' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_179a30d323c04e05a744' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2467');
UPDATE "CartItem" SET "productId" = 'zn_r2467' WHERE "productId" = 'p_179a30d323c04e05a744' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2467' AND a."id" = 'p_179a30d323c04e05a744' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744');
DELETE FROM "Product" WHERE "id" = 'p_179a30d323c04e05a744' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_179a30d323c04e05a744');

-- [cross, checked] Haribo 30 g → Haribo Goldbears chaynaladigan marmelad 30 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8629e54dec404387bd33', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8629e54dec404387bd33' AND b."id" = 'an_20540'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8629e54dec404387bd33' AND y."productId" = 'an_20540') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20540' WHERE "productId" = 'p_8629e54dec404387bd33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33');
UPDATE "PriceHistory" SET "productId" = 'an_20540' WHERE "productId" = 'p_8629e54dec404387bd33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20540', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8629e54dec404387bd33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8629e54dec404387bd33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20540');
UPDATE "CartItem" SET "productId" = 'an_20540' WHERE "productId" = 'p_8629e54dec404387bd33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20540' AND a."id" = 'p_8629e54dec404387bd33' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33');
DELETE FROM "Product" WHERE "id" = 'p_8629e54dec404387bd33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8629e54dec404387bd33');

-- [cross, checked] Head & Shoulders detoks 400 ml → Head & Shoulders shampun, Saudiya Arabistoni 400 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d4f9f55a218e4091b3b6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d4f9f55a218e4091b3b6' AND b."id" = 'an_23735'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d4f9f55a218e4091b3b6' AND y."productId" = 'an_23735') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23735' WHERE "productId" = 'p_d4f9f55a218e4091b3b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6');
UPDATE "PriceHistory" SET "productId" = 'an_23735' WHERE "productId" = 'p_d4f9f55a218e4091b3b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23735', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d4f9f55a218e4091b3b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d4f9f55a218e4091b3b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23735');
UPDATE "CartItem" SET "productId" = 'an_23735' WHERE "productId" = 'p_d4f9f55a218e4091b3b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23735' AND a."id" = 'p_d4f9f55a218e4091b3b6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6');
DELETE FROM "Product" WHERE "id" = 'p_d4f9f55a218e4091b3b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d4f9f55a218e4091b3b6');

-- [cross, checked] Hochland plavniy pishloq 200 g → Hochland Чизбургер плавленый сыр 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_dbd6c74c179a4165a7db', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dbd6c74c179a4165a7db' AND b."id" = 'bs_20151'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dbd6c74c179a4165a7db' AND y."productId" = 'bs_20151') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20151' WHERE "productId" = 'p_dbd6c74c179a4165a7db' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db');
UPDATE "PriceHistory" SET "productId" = 'bs_20151' WHERE "productId" = 'p_dbd6c74c179a4165a7db' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20151', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dbd6c74c179a4165a7db' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dbd6c74c179a4165a7db' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20151');
UPDATE "CartItem" SET "productId" = 'bs_20151' WHERE "productId" = 'p_dbd6c74c179a4165a7db' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20151' AND a."id" = 'p_dbd6c74c179a4165a7db' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db');
DELETE FROM "Product" WHERE "id" = 'p_dbd6c74c179a4165a7db' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dbd6c74c179a4165a7db');

-- [cross, checked] Huggies 4 tursikli → Huggies classic "4"
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a6e6993f70284ca7a3d9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a6e6993f70284ca7a3d9' AND b."id" = 'zl_12559'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a6e6993f70284ca7a3d9' AND y."productId" = 'zl_12559') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12559' WHERE "productId" = 'p_a6e6993f70284ca7a3d9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9');
UPDATE "PriceHistory" SET "productId" = 'zl_12559' WHERE "productId" = 'p_a6e6993f70284ca7a3d9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12559', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a6e6993f70284ca7a3d9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a6e6993f70284ca7a3d9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12559');
UPDATE "CartItem" SET "productId" = 'zl_12559' WHERE "productId" = 'p_a6e6993f70284ca7a3d9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12559' AND a."id" = 'p_a6e6993f70284ca7a3d9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9');
DELETE FROM "Product" WHERE "id" = 'p_a6e6993f70284ca7a3d9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a6e6993f70284ca7a3d9');

-- [cross, checked] Huggies elit soft → Huggies Elite Soft 5, 17 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_466fed0ab3b840d1b8d1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_466fed0ab3b840d1b8d1' AND b."id" = 'zl_12544'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_466fed0ab3b840d1b8d1' AND y."productId" = 'zl_12544') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12544' WHERE "productId" = 'p_466fed0ab3b840d1b8d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1');
UPDATE "PriceHistory" SET "productId" = 'zl_12544' WHERE "productId" = 'p_466fed0ab3b840d1b8d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12544', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_466fed0ab3b840d1b8d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_466fed0ab3b840d1b8d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12544');
UPDATE "CartItem" SET "productId" = 'zl_12544' WHERE "productId" = 'p_466fed0ab3b840d1b8d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12544' AND a."id" = 'p_466fed0ab3b840d1b8d1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1');
DELETE FROM "Product" WHERE "id" = 'p_466fed0ab3b840d1b8d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_466fed0ab3b840d1b8d1');

-- [cross, checked] Impra 25 dona → Impra Шри-Ланка 25 пакет қути
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_9d064dc0130a4b5cb1b3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9d064dc0130a4b5cb1b3' AND b."id" = 'bs_21648'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9d064dc0130a4b5cb1b3' AND y."productId" = 'bs_21648') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21648' WHERE "productId" = 'p_9d064dc0130a4b5cb1b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3');
UPDATE "PriceHistory" SET "productId" = 'bs_21648' WHERE "productId" = 'p_9d064dc0130a4b5cb1b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21648', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9d064dc0130a4b5cb1b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9d064dc0130a4b5cb1b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21648');
UPDATE "CartItem" SET "productId" = 'bs_21648' WHERE "productId" = 'p_9d064dc0130a4b5cb1b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21648' AND a."id" = 'p_9d064dc0130a4b5cb1b3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3');
DELETE FROM "Product" WHERE "id" = 'p_9d064dc0130a4b5cb1b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9d064dc0130a4b5cb1b3');

-- [cross, checked] Iris milki splesh 1 kg → Roshen Milky Splash jele 1 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_32272680d0aa4346a15b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_32272680d0aa4346a15b' AND b."id" = 'an_22688'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_32272680d0aa4346a15b' AND y."productId" = 'an_22688') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22688' WHERE "productId" = 'p_32272680d0aa4346a15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b');
UPDATE "PriceHistory" SET "productId" = 'an_22688' WHERE "productId" = 'p_32272680d0aa4346a15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22688', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_32272680d0aa4346a15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_32272680d0aa4346a15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22688');
UPDATE "CartItem" SET "productId" = 'an_22688' WHERE "productId" = 'p_32272680d0aa4346a15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22688' AND a."id" = 'p_32272680d0aa4346a15b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b');
DELETE FROM "Product" WHERE "id" = 'p_32272680d0aa4346a15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_32272680d0aa4346a15b');

-- [cross, checked] Jovi 180 → Jovi qulubnay jeleli glazurlangan kakaoli keks 180 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_7deb3832717a4a1eb844', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7deb3832717a4a1eb844' AND b."id" = 'bs_12882'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7deb3832717a4a1eb844' AND y."productId" = 'bs_12882') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12882' WHERE "productId" = 'p_7deb3832717a4a1eb844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844');
UPDATE "PriceHistory" SET "productId" = 'bs_12882' WHERE "productId" = 'p_7deb3832717a4a1eb844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12882', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7deb3832717a4a1eb844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7deb3832717a4a1eb844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12882');
UPDATE "CartItem" SET "productId" = 'bs_12882' WHERE "productId" = 'p_7deb3832717a4a1eb844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12882' AND a."id" = 'p_7deb3832717a4a1eb844' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844');
DELETE FROM "Product" WHERE "id" = 'p_7deb3832717a4a1eb844' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7deb3832717a4a1eb844');

-- [cross, checked] Kapri sun 200 ml → Capri Sun, Mystic Dragon флоу пак 200 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_836b77fcb8e74ccd8556', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_836b77fcb8e74ccd8556' AND b."id" = 'zn_r3353'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_836b77fcb8e74ccd8556' AND y."productId" = 'zn_r3353') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3353' WHERE "productId" = 'p_836b77fcb8e74ccd8556' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556');
UPDATE "PriceHistory" SET "productId" = 'zn_r3353' WHERE "productId" = 'p_836b77fcb8e74ccd8556' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3353', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_836b77fcb8e74ccd8556' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_836b77fcb8e74ccd8556' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3353');
UPDATE "CartItem" SET "productId" = 'zn_r3353' WHERE "productId" = 'p_836b77fcb8e74ccd8556' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3353' AND a."id" = 'p_836b77fcb8e74ccd8556' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556');
DELETE FROM "Product" WHERE "id" = 'p_836b77fcb8e74ccd8556' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_836b77fcb8e74ccd8556');

-- [cross, checked] Kapri sun sok200 ml → Capri-Sun Safari Fruits дой-пак пакет 0,2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2d3b08a2163a4728b27e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2d3b08a2163a4728b27e' AND b."id" = 'zl_20976'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2d3b08a2163a4728b27e' AND y."productId" = 'zl_20976') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20976' WHERE "productId" = 'p_2d3b08a2163a4728b27e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e');
UPDATE "PriceHistory" SET "productId" = 'zl_20976' WHERE "productId" = 'p_2d3b08a2163a4728b27e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20976', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2d3b08a2163a4728b27e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2d3b08a2163a4728b27e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20976');
UPDATE "CartItem" SET "productId" = 'zl_20976' WHERE "productId" = 'p_2d3b08a2163a4728b27e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20976' AND a."id" = 'p_2d3b08a2163a4728b27e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e');
DELETE FROM "Product" WHERE "id" = 'p_2d3b08a2163a4728b27e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d3b08a2163a4728b27e');

-- [cross, checked] Karbon 2000 ml → Шампунь Carbon Fruttis 2000 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f05d2521fedf43ae985a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f05d2521fedf43ae985a' AND b."id" = 'zl_12053'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f05d2521fedf43ae985a' AND y."productId" = 'zl_12053') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12053' WHERE "productId" = 'p_f05d2521fedf43ae985a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a');
UPDATE "PriceHistory" SET "productId" = 'zl_12053' WHERE "productId" = 'p_f05d2521fedf43ae985a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12053', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f05d2521fedf43ae985a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f05d2521fedf43ae985a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12053');
UPDATE "CartItem" SET "productId" = 'zl_12053' WHERE "productId" = 'p_f05d2521fedf43ae985a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12053' AND a."id" = 'p_f05d2521fedf43ae985a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a');
DELETE FROM "Product" WHERE "id" = 'p_f05d2521fedf43ae985a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f05d2521fedf43ae985a');

-- [cross, checked] Kavsar 1,5 l → Kavsar buratino ichimligi 1,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3699648b2a0446fa8a4c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3699648b2a0446fa8a4c' AND b."id" = 'an_20932'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3699648b2a0446fa8a4c' AND y."productId" = 'an_20932') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20932' WHERE "productId" = 'p_3699648b2a0446fa8a4c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c');
UPDATE "PriceHistory" SET "productId" = 'an_20932' WHERE "productId" = 'p_3699648b2a0446fa8a4c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20932', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3699648b2a0446fa8a4c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3699648b2a0446fa8a4c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20932');
UPDATE "CartItem" SET "productId" = 'an_20932' WHERE "productId" = 'p_3699648b2a0446fa8a4c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20932' AND a."id" = 'p_3699648b2a0446fa8a4c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c');
DELETE FROM "Product" WHERE "id" = 'p_3699648b2a0446fa8a4c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3699648b2a0446fa8a4c');

-- [cross, checked] Kerasys shapmun 600 g → Kerasys шампунь для волос (Repair Ampoule) 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1fed71ffe63b4475be3a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1fed71ffe63b4475be3a' AND b."id" = 'bs_21186'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1fed71ffe63b4475be3a' AND y."productId" = 'bs_21186') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21186' WHERE "productId" = 'p_1fed71ffe63b4475be3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a');
UPDATE "PriceHistory" SET "productId" = 'bs_21186' WHERE "productId" = 'p_1fed71ffe63b4475be3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21186', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1fed71ffe63b4475be3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1fed71ffe63b4475be3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21186');
UPDATE "CartItem" SET "productId" = 'bs_21186' WHERE "productId" = 'p_1fed71ffe63b4475be3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21186' AND a."id" = 'p_1fed71ffe63b4475be3a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a');
DELETE FROM "Product" WHERE "id" = 'p_1fed71ffe63b4475be3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fed71ffe63b4475be3a');

-- [cross, checked] Klear 400 ml → Clear VA shampun, tozalik energiyasi 400 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_abf23642cc2647129558', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_abf23642cc2647129558' AND b."id" = 'an_23838'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_abf23642cc2647129558' AND y."productId" = 'an_23838') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23838' WHERE "productId" = 'p_abf23642cc2647129558' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558');
UPDATE "PriceHistory" SET "productId" = 'an_23838' WHERE "productId" = 'p_abf23642cc2647129558' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23838', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_abf23642cc2647129558' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_abf23642cc2647129558' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23838');
UPDATE "CartItem" SET "productId" = 'an_23838' WHERE "productId" = 'p_abf23642cc2647129558' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23838' AND a."id" = 'p_abf23642cc2647129558' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558');
DELETE FROM "Product" WHERE "id" = 'p_abf23642cc2647129558' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_abf23642cc2647129558');

-- [cross, checked] Kolbasa doktorskaya 3 navruz → Doktorskaya 3
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_20f4ec31a4a64fa59d1b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_20f4ec31a4a64fa59d1b' AND b."id" = 'zl_21312'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_20f4ec31a4a64fa59d1b' AND y."productId" = 'zl_21312') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21312' WHERE "productId" = 'p_20f4ec31a4a64fa59d1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b');
UPDATE "PriceHistory" SET "productId" = 'zl_21312' WHERE "productId" = 'p_20f4ec31a4a64fa59d1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21312', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_20f4ec31a4a64fa59d1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_20f4ec31a4a64fa59d1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21312');
UPDATE "CartItem" SET "productId" = 'zl_21312' WHERE "productId" = 'p_20f4ec31a4a64fa59d1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21312' AND a."id" = 'p_20f4ec31a4a64fa59d1b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b');
DELETE FROM "Product" WHERE "id" = 'p_20f4ec31a4a64fa59d1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_20f4ec31a4a64fa59d1b');

-- [cross, checked] Konditsioner abs 1 l → Кондиционер-ополаскиватель для белья АВС Розы страсти 1 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_88c67be924ab4f87bfeb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_88c67be924ab4f87bfeb' AND b."id" = 'bs_10176'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_88c67be924ab4f87bfeb' AND y."productId" = 'bs_10176') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10176' WHERE "productId" = 'p_88c67be924ab4f87bfeb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb');
UPDATE "PriceHistory" SET "productId" = 'bs_10176' WHERE "productId" = 'p_88c67be924ab4f87bfeb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10176', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_88c67be924ab4f87bfeb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_88c67be924ab4f87bfeb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10176');
UPDATE "CartItem" SET "productId" = 'bs_10176' WHERE "productId" = 'p_88c67be924ab4f87bfeb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10176' AND a."id" = 'p_88c67be924ab4f87bfeb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb');
DELETE FROM "Product" WHERE "id" = 'p_88c67be924ab4f87bfeb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_88c67be924ab4f87bfeb');

-- [cross, checked] Konditsioner abs 2 l → ABC Кондиционер 2 l Лавандовый Мир
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_85f0e31d4b8543afad2c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_85f0e31d4b8543afad2c' AND b."id" = 'bs_10162'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_85f0e31d4b8543afad2c' AND y."productId" = 'bs_10162') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10162' WHERE "productId" = 'p_85f0e31d4b8543afad2c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c');
UPDATE "PriceHistory" SET "productId" = 'bs_10162' WHERE "productId" = 'p_85f0e31d4b8543afad2c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10162', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_85f0e31d4b8543afad2c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_85f0e31d4b8543afad2c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10162');
UPDATE "CartItem" SET "productId" = 'bs_10162' WHERE "productId" = 'p_85f0e31d4b8543afad2c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10162' AND a."id" = 'p_85f0e31d4b8543afad2c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c');
DELETE FROM "Product" WHERE "id" = 'p_85f0e31d4b8543afad2c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_85f0e31d4b8543afad2c');

-- [cross, checked] Korobochniye konfetlar Roshen 145 g → Конфеты Roshen шоколадные ассорти Compliment 145 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_44618181cfe748eea484', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_44618181cfe748eea484' AND b."id" = 'zn_r2520'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_44618181cfe748eea484' AND y."productId" = 'zn_r2520') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2520' WHERE "productId" = 'p_44618181cfe748eea484' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484');
UPDATE "PriceHistory" SET "productId" = 'zn_r2520' WHERE "productId" = 'p_44618181cfe748eea484' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2520', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_44618181cfe748eea484' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_44618181cfe748eea484' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2520');
UPDATE "CartItem" SET "productId" = 'zn_r2520' WHERE "productId" = 'p_44618181cfe748eea484' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2520' AND a."id" = 'p_44618181cfe748eea484' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484');
DELETE FROM "Product" WHERE "id" = 'p_44618181cfe748eea484' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_44618181cfe748eea484');

-- [cross, checked] Kotex bio kare → Kotex Bio-care 6 Ночные
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8cac1195723a4a30ab63', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8cac1195723a4a30ab63' AND b."id" = 'zn_r1921'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8cac1195723a4a30ab63' AND y."productId" = 'zn_r1921') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1921' WHERE "productId" = 'p_8cac1195723a4a30ab63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63');
UPDATE "PriceHistory" SET "productId" = 'zn_r1921' WHERE "productId" = 'p_8cac1195723a4a30ab63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1921', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8cac1195723a4a30ab63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8cac1195723a4a30ab63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1921');
UPDATE "CartItem" SET "productId" = 'zn_r1921' WHERE "productId" = 'p_8cac1195723a4a30ab63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1921' AND a."id" = 'p_8cac1195723a4a30ab63' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63');
DELETE FROM "Product" WHERE "id" = 'p_8cac1195723a4a30ab63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8cac1195723a4a30ab63');

-- [cross, checked] Krem Arko → Arko, крем Cool, 65 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1709802cd73a449c86ac', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1709802cd73a449c86ac' AND b."id" = 'zn_r3762'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1709802cd73a449c86ac' AND y."productId" = 'zn_r3762') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3762' WHERE "productId" = 'p_1709802cd73a449c86ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac');
UPDATE "PriceHistory" SET "productId" = 'zn_r3762' WHERE "productId" = 'p_1709802cd73a449c86ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3762', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1709802cd73a449c86ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1709802cd73a449c86ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3762');
UPDATE "CartItem" SET "productId" = 'zn_r3762' WHERE "productId" = 'p_1709802cd73a449c86ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3762' AND a."id" = 'p_1709802cd73a449c86ac' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac');
DELETE FROM "Product" WHERE "id" = 'p_1709802cd73a449c86ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1709802cd73a449c86ac');

-- [cross, checked] Kvas 2 l → Maxi напиток со вкусом кваса 2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3e997123d8dc473eabc6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3e997123d8dc473eabc6' AND b."id" = 'zl_21671'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3e997123d8dc473eabc6' AND y."productId" = 'zl_21671') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21671' WHERE "productId" = 'p_3e997123d8dc473eabc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6');
UPDATE "PriceHistory" SET "productId" = 'zl_21671' WHERE "productId" = 'p_3e997123d8dc473eabc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21671', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3e997123d8dc473eabc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3e997123d8dc473eabc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21671');
UPDATE "CartItem" SET "productId" = 'zl_21671' WHERE "productId" = 'p_3e997123d8dc473eabc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21671' AND a."id" = 'p_3e997123d8dc473eabc6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6');
DELETE FROM "Product" WHERE "id" = 'p_3e997123d8dc473eabc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e997123d8dc473eabc6');

-- [cross, checked] Lady speyedstik 150 ml → Lady Speed Stick, Juicy Magic Малина 150 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_56e586fd82594390996d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_56e586fd82594390996d' AND b."id" = 'bs_11001'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_56e586fd82594390996d' AND y."productId" = 'bs_11001') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11001' WHERE "productId" = 'p_56e586fd82594390996d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d');
UPDATE "PriceHistory" SET "productId" = 'bs_11001' WHERE "productId" = 'p_56e586fd82594390996d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11001', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_56e586fd82594390996d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_56e586fd82594390996d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11001');
UPDATE "CartItem" SET "productId" = 'bs_11001' WHERE "productId" = 'p_56e586fd82594390996d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11001' AND a."id" = 'p_56e586fd82594390996d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d');
DELETE FROM "Product" WHERE "id" = 'p_56e586fd82594390996d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56e586fd82594390996d');

-- [cross, checked] Lalaku 1 bez tursik → Lalaku Giga 1 taglik
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_ccb314d09d5d410da497', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ccb314d09d5d410da497' AND b."id" = 'an_15290'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ccb314d09d5d410da497' AND y."productId" = 'an_15290') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15290' WHERE "productId" = 'p_ccb314d09d5d410da497' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497');
UPDATE "PriceHistory" SET "productId" = 'an_15290' WHERE "productId" = 'p_ccb314d09d5d410da497' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15290', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ccb314d09d5d410da497' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ccb314d09d5d410da497' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15290');
UPDATE "CartItem" SET "productId" = 'an_15290' WHERE "productId" = 'p_ccb314d09d5d410da497' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15290' AND a."id" = 'p_ccb314d09d5d410da497' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497');
DELETE FROM "Product" WHERE "id" = 'p_ccb314d09d5d410da497' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ccb314d09d5d410da497');

-- [cross, checked] Lay's rifleniye 105 → Lay's to'lqinsimon chips, bratvurst kolbaschalari ta'mli 105 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_35451556a0224740a56e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_35451556a0224740a56e' AND b."id" = 'an_17985'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_35451556a0224740a56e' AND y."productId" = 'an_17985') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17985' WHERE "productId" = 'p_35451556a0224740a56e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e');
UPDATE "PriceHistory" SET "productId" = 'an_17985' WHERE "productId" = 'p_35451556a0224740a56e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17985', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_35451556a0224740a56e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_35451556a0224740a56e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17985');
UPDATE "CartItem" SET "productId" = 'an_17985' WHERE "productId" = 'p_35451556a0224740a56e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17985' AND a."id" = 'p_35451556a0224740a56e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e');
DELETE FROM "Product" WHERE "id" = 'p_35451556a0224740a56e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_35451556a0224740a56e');

-- [cross, checked] Lovita sake 168 g → Roshen Lovita olma va dolchinli pechenye 168 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_dc1de3718ffc4423a63a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dc1de3718ffc4423a63a' AND b."id" = 'an_22176'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dc1de3718ffc4423a63a' AND y."productId" = 'an_22176') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22176' WHERE "productId" = 'p_dc1de3718ffc4423a63a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a');
UPDATE "PriceHistory" SET "productId" = 'an_22176' WHERE "productId" = 'p_dc1de3718ffc4423a63a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22176', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dc1de3718ffc4423a63a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dc1de3718ffc4423a63a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22176');
UPDATE "CartItem" SET "productId" = 'an_22176' WHERE "productId" = 'p_dc1de3718ffc4423a63a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22176' AND a."id" = 'p_dc1de3718ffc4423a63a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a');
DELETE FROM "Product" WHERE "id" = 'p_dc1de3718ffc4423a63a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dc1de3718ffc4423a63a');

-- [cross, checked] Maggi pripirava 20 g → Maggi томаты базилик чеснок 20 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a2acfe52382341fabad1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a2acfe52382341fabad1' AND b."id" = 'zl_20656'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a2acfe52382341fabad1' AND y."productId" = 'zl_20656') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20656' WHERE "productId" = 'p_a2acfe52382341fabad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1');
UPDATE "PriceHistory" SET "productId" = 'zl_20656' WHERE "productId" = 'p_a2acfe52382341fabad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20656', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a2acfe52382341fabad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a2acfe52382341fabad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20656');
UPDATE "CartItem" SET "productId" = 'zl_20656' WHERE "productId" = 'p_a2acfe52382341fabad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20656' AND a."id" = 'p_a2acfe52382341fabad1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1');
DELETE FROM "Product" WHERE "id" = 'p_a2acfe52382341fabad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a2acfe52382341fabad1');

-- [cross, checked] Malyuk 3 → Malyuk Kasha Premium 3
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_c8fcedde689948afb57c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c8fcedde689948afb57c' AND b."id" = 'zl_16336'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c8fcedde689948afb57c' AND y."productId" = 'zl_16336') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16336' WHERE "productId" = 'p_c8fcedde689948afb57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c');
UPDATE "PriceHistory" SET "productId" = 'zl_16336' WHERE "productId" = 'p_c8fcedde689948afb57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16336', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c8fcedde689948afb57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c8fcedde689948afb57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16336');
UPDATE "CartItem" SET "productId" = 'zl_16336' WHERE "productId" = 'p_c8fcedde689948afb57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16336' AND a."id" = 'p_c8fcedde689948afb57c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c');
DELETE FROM "Product" WHERE "id" = 'p_c8fcedde689948afb57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c8fcedde689948afb57c');

-- [cross, checked] Marshmello 80 g → Маршмело Мелло Краферс, 80 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d61415f89a3f4d949cfb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d61415f89a3f4d949cfb' AND b."id" = 'zn_r6014'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d61415f89a3f4d949cfb' AND y."productId" = 'zn_r6014') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6014' WHERE "productId" = 'p_d61415f89a3f4d949cfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb');
UPDATE "PriceHistory" SET "productId" = 'zn_r6014' WHERE "productId" = 'p_d61415f89a3f4d949cfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6014', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d61415f89a3f4d949cfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d61415f89a3f4d949cfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6014');
UPDATE "CartItem" SET "productId" = 'zn_r6014' WHERE "productId" = 'p_d61415f89a3f4d949cfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6014' AND a."id" = 'p_d61415f89a3f4d949cfb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb');
DELETE FROM "Product" WHERE "id" = 'p_d61415f89a3f4d949cfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d61415f89a3f4d949cfb');

-- [cross, checked] Mavis tvorojnik 420 g → Mavis pechenye 420 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_97a09e34ce0e4d939473', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_97a09e34ce0e4d939473' AND b."id" = 'an_14603'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_97a09e34ce0e4d939473' AND y."productId" = 'an_14603') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14603' WHERE "productId" = 'p_97a09e34ce0e4d939473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473');
UPDATE "PriceHistory" SET "productId" = 'an_14603' WHERE "productId" = 'p_97a09e34ce0e4d939473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14603', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_97a09e34ce0e4d939473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_97a09e34ce0e4d939473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14603');
UPDATE "CartItem" SET "productId" = 'an_14603' WHERE "productId" = 'p_97a09e34ce0e4d939473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14603' AND a."id" = 'p_97a09e34ce0e4d939473' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473');
DELETE FROM "Product" WHERE "id" = 'p_97a09e34ce0e4d939473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_97a09e34ce0e4d939473');

-- [cross, checked] Maxi choy → Maxi Чай 1,2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2d940355231a436498bb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2d940355231a436498bb' AND b."id" = 'zn_r7392'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2d940355231a436498bb' AND y."productId" = 'zn_r7392') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7392' WHERE "productId" = 'p_2d940355231a436498bb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb');
UPDATE "PriceHistory" SET "productId" = 'zn_r7392' WHERE "productId" = 'p_2d940355231a436498bb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7392', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2d940355231a436498bb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2d940355231a436498bb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7392');
UPDATE "CartItem" SET "productId" = 'zn_r7392' WHERE "productId" = 'p_2d940355231a436498bb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7392' AND a."id" = 'p_2d940355231a436498bb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb');
DELETE FROM "Product" WHERE "id" = 'p_2d940355231a436498bb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2d940355231a436498bb');

-- [cross, checked] Mayonez Maheev may 190 g → Майонез Махеевъ провансаль 190 g пакет
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_fd1e9a5eb03347dd9592', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fd1e9a5eb03347dd9592' AND b."id" = 'zl_22219'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fd1e9a5eb03347dd9592' AND y."productId" = 'zl_22219') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22219' WHERE "productId" = 'p_fd1e9a5eb03347dd9592' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592');
UPDATE "PriceHistory" SET "productId" = 'zl_22219' WHERE "productId" = 'p_fd1e9a5eb03347dd9592' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22219', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fd1e9a5eb03347dd9592' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fd1e9a5eb03347dd9592' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22219');
UPDATE "CartItem" SET "productId" = 'zl_22219' WHERE "productId" = 'p_fd1e9a5eb03347dd9592' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22219' AND a."id" = 'p_fd1e9a5eb03347dd9592' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592');
DELETE FROM "Product" WHERE "id" = 'p_fd1e9a5eb03347dd9592' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fd1e9a5eb03347dd9592');

-- [cross, checked] Mayonez Maheev pere chelak 800 g → Махеевъ, Провансаль лимон шарбати билан, ПЭТ челак 800 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_22c65e4db6f4446da575', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_22c65e4db6f4446da575' AND b."id" = 'zl_10192'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_22c65e4db6f4446da575' AND y."productId" = 'zl_10192') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10192' WHERE "productId" = 'p_22c65e4db6f4446da575' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575');
UPDATE "PriceHistory" SET "productId" = 'zl_10192' WHERE "productId" = 'p_22c65e4db6f4446da575' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10192', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_22c65e4db6f4446da575' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_22c65e4db6f4446da575' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10192');
UPDATE "CartItem" SET "productId" = 'zl_10192' WHERE "productId" = 'p_22c65e4db6f4446da575' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10192' AND a."id" = 'p_22c65e4db6f4446da575' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575');
DELETE FROM "Product" WHERE "id" = 'p_22c65e4db6f4446da575' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_22c65e4db6f4446da575');

-- [cross, checked] Millennium jay joy 100 g → Шоколад молочный с молочной начинкой Jay&Joy к/у 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0476915146244a46bbc6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0476915146244a46bbc6' AND b."id" = 'zn_r1708'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0476915146244a46bbc6' AND y."productId" = 'zn_r1708') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1708' WHERE "productId" = 'p_0476915146244a46bbc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6');
UPDATE "PriceHistory" SET "productId" = 'zn_r1708' WHERE "productId" = 'p_0476915146244a46bbc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1708', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0476915146244a46bbc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0476915146244a46bbc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1708');
UPDATE "CartItem" SET "productId" = 'zn_r1708' WHERE "productId" = 'p_0476915146244a46bbc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1708' AND a."id" = 'p_0476915146244a46bbc6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6');
DELETE FROM "Product" WHERE "id" = 'p_0476915146244a46bbc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0476915146244a46bbc6');

-- [cross, checked] Mojito 1,5 l → Мохито, Лимон Лайм ва Ялпиз таъмли пэт бутилка 1,5 l
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_113d5f551d45479ab976', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_113d5f551d45479ab976' AND b."id" = 'bs_13299'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_113d5f551d45479ab976' AND y."productId" = 'bs_13299') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13299' WHERE "productId" = 'p_113d5f551d45479ab976' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976');
UPDATE "PriceHistory" SET "productId" = 'bs_13299' WHERE "productId" = 'p_113d5f551d45479ab976' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13299', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_113d5f551d45479ab976' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_113d5f551d45479ab976' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13299');
UPDATE "CartItem" SET "productId" = 'bs_13299' WHERE "productId" = 'p_113d5f551d45479ab976' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13299' AND a."id" = 'p_113d5f551d45479ab976' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976');
DELETE FROM "Product" WHERE "id" = 'p_113d5f551d45479ab976' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_113d5f551d45479ab976');

-- [cross, checked] Muzqaymoq batonchik 85 g → Мороженое Ice Gold Батончик Пломбир 85 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_036b176886504d6c9438', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_036b176886504d6c9438' AND b."id" = 'zl_21276'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_036b176886504d6c9438' AND y."productId" = 'zl_21276') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21276' WHERE "productId" = 'p_036b176886504d6c9438' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438');
UPDATE "PriceHistory" SET "productId" = 'zl_21276' WHERE "productId" = 'p_036b176886504d6c9438' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21276', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_036b176886504d6c9438' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_036b176886504d6c9438' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21276');
UPDATE "CartItem" SET "productId" = 'zl_21276' WHERE "productId" = 'p_036b176886504d6c9438' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21276' AND a."id" = 'p_036b176886504d6c9438' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438');
DELETE FROM "Product" WHERE "id" = 'p_036b176886504d6c9438' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_036b176886504d6c9438');

-- [cross, checked] Muzqaymoq Chortoq pistali 100 g → Chortoq muzqaymoq, qutida
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2f98c23064134f94a119', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2f98c23064134f94a119' AND b."id" = 'an_17533'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2f98c23064134f94a119' AND y."productId" = 'an_17533') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17533' WHERE "productId" = 'p_2f98c23064134f94a119' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119');
UPDATE "PriceHistory" SET "productId" = 'an_17533' WHERE "productId" = 'p_2f98c23064134f94a119' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17533', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2f98c23064134f94a119' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2f98c23064134f94a119' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17533');
UPDATE "CartItem" SET "productId" = 'an_17533' WHERE "productId" = 'p_2f98c23064134f94a119' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17533' AND a."id" = 'p_2f98c23064134f94a119' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119');
DELETE FROM "Product" WHERE "id" = 'p_2f98c23064134f94a119' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f98c23064134f94a119');

-- [cross, checked] Nataxtari 1 l → Натахтари, Лимонад Фейхоа 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a651705099de4a38a66f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a651705099de4a38a66f' AND b."id" = 'zn_r7798'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a651705099de4a38a66f' AND y."productId" = 'zn_r7798') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7798' WHERE "productId" = 'p_a651705099de4a38a66f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f');
UPDATE "PriceHistory" SET "productId" = 'zn_r7798' WHERE "productId" = 'p_a651705099de4a38a66f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7798', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a651705099de4a38a66f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a651705099de4a38a66f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7798');
UPDATE "CartItem" SET "productId" = 'zn_r7798' WHERE "productId" = 'p_a651705099de4a38a66f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7798' AND a."id" = 'p_a651705099de4a38a66f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f');
DELETE FROM "Product" WHERE "id" = 'p_a651705099de4a38a66f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a651705099de4a38a66f');

-- [cross, checked] Nataxtari 2 l → Натахтари, Нок пэт бутилка 2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2dafa46222964bd29856', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2dafa46222964bd29856' AND b."id" = 'zl_13555'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2dafa46222964bd29856' AND y."productId" = 'zl_13555') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13555' WHERE "productId" = 'p_2dafa46222964bd29856' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856');
UPDATE "PriceHistory" SET "productId" = 'zl_13555' WHERE "productId" = 'p_2dafa46222964bd29856' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13555', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2dafa46222964bd29856' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2dafa46222964bd29856' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13555');
UPDATE "CartItem" SET "productId" = 'zl_13555' WHERE "productId" = 'p_2dafa46222964bd29856' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13555' AND a."id" = 'p_2dafa46222964bd29856' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856');
DELETE FROM "Product" WHERE "id" = 'p_2dafa46222964bd29856' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2dafa46222964bd29856');

-- [cross, checked] Neden yumosh 1440 ml → Yumos -Hanimeli- 1440 ml Кондиционер для Стирки белья
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6a17fd385b784d789cc0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6a17fd385b784d789cc0' AND b."id" = 'zn_r6253'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6a17fd385b784d789cc0' AND y."productId" = 'zn_r6253') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6253' WHERE "productId" = 'p_6a17fd385b784d789cc0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0');
UPDATE "PriceHistory" SET "productId" = 'zn_r6253' WHERE "productId" = 'p_6a17fd385b784d789cc0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6253', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6a17fd385b784d789cc0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6a17fd385b784d789cc0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6253');
UPDATE "CartItem" SET "productId" = 'zn_r6253' WHERE "productId" = 'p_6a17fd385b784d789cc0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6253' AND a."id" = 'p_6a17fd385b784d789cc0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0');
DELETE FROM "Product" WHERE "id" = 'p_6a17fd385b784d789cc0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6a17fd385b784d789cc0');

-- [cross, checked] Nutrilak 600 g sariq → Nutrilak 1c 600 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_26987fccbe4f4f578abb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_26987fccbe4f4f578abb' AND b."id" = 'zn_r7368'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_26987fccbe4f4f578abb' AND y."productId" = 'zn_r7368') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7368' WHERE "productId" = 'p_26987fccbe4f4f578abb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb');
UPDATE "PriceHistory" SET "productId" = 'zn_r7368' WHERE "productId" = 'p_26987fccbe4f4f578abb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7368', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_26987fccbe4f4f578abb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_26987fccbe4f4f578abb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7368');
UPDATE "CartItem" SET "productId" = 'zn_r7368' WHERE "productId" = 'p_26987fccbe4f4f578abb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7368' AND a."id" = 'p_26987fccbe4f4f578abb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb');
DELETE FROM "Product" WHERE "id" = 'p_26987fccbe4f4f578abb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_26987fccbe4f4f578abb');

-- [cross, checked] Oneo saqich 60 g → Oneo Karpuz Aromali 60 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1b4d81473917496bbb9e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1b4d81473917496bbb9e' AND b."id" = 'zn_r1624'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1b4d81473917496bbb9e' AND y."productId" = 'zn_r1624') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1624' WHERE "productId" = 'p_1b4d81473917496bbb9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e');
UPDATE "PriceHistory" SET "productId" = 'zn_r1624' WHERE "productId" = 'p_1b4d81473917496bbb9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1624', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1b4d81473917496bbb9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1b4d81473917496bbb9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1624');
UPDATE "CartItem" SET "productId" = 'zn_r1624' WHERE "productId" = 'p_1b4d81473917496bbb9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1624' AND a."id" = 'p_1b4d81473917496bbb9e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e');
DELETE FROM "Product" WHERE "id" = 'p_1b4d81473917496bbb9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1b4d81473917496bbb9e');

-- [cross, checked] Pechenye shedevr 165 g → Zarqand Shedevr White sutli ichlikli, to'q glazurli 165 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_21819d98adce4cf9b324', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_21819d98adce4cf9b324' AND b."id" = 'an_21702'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_21819d98adce4cf9b324' AND y."productId" = 'an_21702') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21702' WHERE "productId" = 'p_21819d98adce4cf9b324' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324');
UPDATE "PriceHistory" SET "productId" = 'an_21702' WHERE "productId" = 'p_21819d98adce4cf9b324' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21702', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_21819d98adce4cf9b324' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_21819d98adce4cf9b324' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21702');
UPDATE "CartItem" SET "productId" = 'an_21702' WHERE "productId" = 'p_21819d98adce4cf9b324' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21702' AND a."id" = 'p_21819d98adce4cf9b324' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324');
DELETE FROM "Product" WHERE "id" = 'p_21819d98adce4cf9b324' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_21819d98adce4cf9b324');

-- [cross, checked] Plavniy pishloq President 50 g → President, қаймоқли 50 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_56085cc2cad142a88dfb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_56085cc2cad142a88dfb' AND b."id" = 'zl_15530'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_56085cc2cad142a88dfb' AND y."productId" = 'zl_15530') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15530' WHERE "productId" = 'p_56085cc2cad142a88dfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb');
UPDATE "PriceHistory" SET "productId" = 'zl_15530' WHERE "productId" = 'p_56085cc2cad142a88dfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_15530', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_56085cc2cad142a88dfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_56085cc2cad142a88dfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15530');
UPDATE "CartItem" SET "productId" = 'zl_15530' WHERE "productId" = 'p_56085cc2cad142a88dfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15530' AND a."id" = 'p_56085cc2cad142a88dfb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb');
DELETE FROM "Product" WHERE "id" = 'p_56085cc2cad142a88dfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_56085cc2cad142a88dfb');

-- [cross, checked] Plitochniy shokolad Roshen 80 g → Roshen белый 80 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_caea6fdf329a4756a903', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_caea6fdf329a4756a903' AND b."id" = 'zn_r6415'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_caea6fdf329a4756a903' AND y."productId" = 'zn_r6415') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6415' WHERE "productId" = 'p_caea6fdf329a4756a903' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903');
UPDATE "PriceHistory" SET "productId" = 'zn_r6415' WHERE "productId" = 'p_caea6fdf329a4756a903' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6415', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_caea6fdf329a4756a903' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_caea6fdf329a4756a903' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6415');
UPDATE "CartItem" SET "productId" = 'zn_r6415' WHERE "productId" = 'p_caea6fdf329a4756a903' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6415' AND a."id" = 'p_caea6fdf329a4756a903' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903');
DELETE FROM "Product" WHERE "id" = 'p_caea6fdf329a4756a903' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_caea6fdf329a4756a903');

-- [cross, checked] Pobeda 100 g bez saxara → Победа шок плитка молочныйбез добовления сахара с сельным фундуком 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_4cba5f6f915647e9a530', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4cba5f6f915647e9a530' AND b."id" = 'zn_r488'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4cba5f6f915647e9a530' AND y."productId" = 'zn_r488') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r488' WHERE "productId" = 'p_4cba5f6f915647e9a530' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530');
UPDATE "PriceHistory" SET "productId" = 'zn_r488' WHERE "productId" = 'p_4cba5f6f915647e9a530' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r488', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4cba5f6f915647e9a530' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4cba5f6f915647e9a530' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r488');
UPDATE "CartItem" SET "productId" = 'zn_r488' WHERE "productId" = 'p_4cba5f6f915647e9a530' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r488' AND a."id" = 'p_4cba5f6f915647e9a530' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530');
DELETE FROM "Product" WHERE "id" = 'p_4cba5f6f915647e9a530' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4cba5f6f915647e9a530');

-- [cross, checked] Pobeda 80 g → Шоколад Горький Победа, 80 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_da6a1145ae174298b72e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_da6a1145ae174298b72e' AND b."id" = 'zl_22451'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_da6a1145ae174298b72e' AND y."productId" = 'zl_22451') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22451' WHERE "productId" = 'p_da6a1145ae174298b72e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e');
UPDATE "PriceHistory" SET "productId" = 'zl_22451' WHERE "productId" = 'p_da6a1145ae174298b72e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22451', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_da6a1145ae174298b72e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_da6a1145ae174298b72e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22451');
UPDATE "CartItem" SET "productId" = 'zl_22451' WHERE "productId" = 'p_da6a1145ae174298b72e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22451' AND a."id" = 'p_da6a1145ae174298b72e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e');
DELETE FROM "Product" WHERE "id" = 'p_da6a1145ae174298b72e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_da6a1145ae174298b72e');

-- [cross, checked] Qahva size up 350 ml → Acafela Size-up Cafe Latte 0,35 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1019cbf6fe2c4ac48366', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1019cbf6fe2c4ac48366' AND b."id" = 'zl_21152'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1019cbf6fe2c4ac48366' AND y."productId" = 'zl_21152') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21152' WHERE "productId" = 'p_1019cbf6fe2c4ac48366' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366');
UPDATE "PriceHistory" SET "productId" = 'zl_21152' WHERE "productId" = 'p_1019cbf6fe2c4ac48366' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21152', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1019cbf6fe2c4ac48366' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1019cbf6fe2c4ac48366' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21152');
UPDATE "CartItem" SET "productId" = 'zl_21152' WHERE "productId" = 'p_1019cbf6fe2c4ac48366' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21152' AND a."id" = 'p_1019cbf6fe2c4ac48366' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366');
DELETE FROM "Product" WHERE "id" = 'p_1019cbf6fe2c4ac48366' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1019cbf6fe2c4ac48366');

-- [cross, checked] Qurut 2000 → Qurt, 2000 so'mlik
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_c394d70bba3241779a4f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c394d70bba3241779a4f' AND b."id" = 'an_18692'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c394d70bba3241779a4f' AND y."productId" = 'an_18692') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18692' WHERE "productId" = 'p_c394d70bba3241779a4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f');
UPDATE "PriceHistory" SET "productId" = 'an_18692' WHERE "productId" = 'p_c394d70bba3241779a4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18692', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c394d70bba3241779a4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c394d70bba3241779a4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18692');
UPDATE "CartItem" SET "productId" = 'an_18692' WHERE "productId" = 'p_c394d70bba3241779a4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18692' AND a."id" = 'p_c394d70bba3241779a4f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f');
DELETE FROM "Product" WHERE "id" = 'p_c394d70bba3241779a4f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_c394d70bba3241779a4f');

-- [cross, checked] Qurut Sadaf vakuum 5 g → Sadaf qurt
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6b226f0e0a3640f0b6e0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6b226f0e0a3640f0b6e0' AND b."id" = 'an_16554'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6b226f0e0a3640f0b6e0' AND y."productId" = 'an_16554') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16554' WHERE "productId" = 'p_6b226f0e0a3640f0b6e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0');
UPDATE "PriceHistory" SET "productId" = 'an_16554' WHERE "productId" = 'p_6b226f0e0a3640f0b6e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16554', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6b226f0e0a3640f0b6e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6b226f0e0a3640f0b6e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16554');
UPDATE "CartItem" SET "productId" = 'an_16554' WHERE "productId" = 'p_6b226f0e0a3640f0b6e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16554' AND a."id" = 'p_6b226f0e0a3640f0b6e0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0');
DELETE FROM "Product" WHERE "id" = 'p_6b226f0e0a3640f0b6e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6b226f0e0a3640f0b6e0');

-- [cross, checked] Rexona 50 ml → Rexona, Cobalt Men 50 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1bfe6242c4424316b906', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1bfe6242c4424316b906' AND b."id" = 'zl_11895'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1bfe6242c4424316b906' AND y."productId" = 'zl_11895') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11895' WHERE "productId" = 'p_1bfe6242c4424316b906' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906');
UPDATE "PriceHistory" SET "productId" = 'zl_11895' WHERE "productId" = 'p_1bfe6242c4424316b906' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11895', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1bfe6242c4424316b906' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1bfe6242c4424316b906' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11895');
UPDATE "CartItem" SET "productId" = 'zl_11895' WHERE "productId" = 'p_1bfe6242c4424316b906' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11895' AND a."id" = 'p_1bfe6242c4424316b906' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906');
DELETE FROM "Product" WHERE "id" = 'p_1bfe6242c4424316b906' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1bfe6242c4424316b906');

-- [cross, checked] Rojok qulupnay 120 g → Rojok an 120 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_68e30a008d8f4b119733', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_68e30a008d8f4b119733' AND b."id" = 'zn_r5299'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_68e30a008d8f4b119733' AND y."productId" = 'zn_r5299') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5299' WHERE "productId" = 'p_68e30a008d8f4b119733' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733');
UPDATE "PriceHistory" SET "productId" = 'zn_r5299' WHERE "productId" = 'p_68e30a008d8f4b119733' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5299', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_68e30a008d8f4b119733' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_68e30a008d8f4b119733' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5299');
UPDATE "CartItem" SET "productId" = 'zn_r5299' WHERE "productId" = 'p_68e30a008d8f4b119733' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5299' AND a."id" = 'p_68e30a008d8f4b119733' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733');
DELETE FROM "Product" WHERE "id" = 'p_68e30a008d8f4b119733' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_68e30a008d8f4b119733');

-- [cross, checked] Rokki kroki Krember 150 g → Krember 150 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f94ffbca1c59410999df', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f94ffbca1c59410999df' AND b."id" = 'zn_r7483'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f94ffbca1c59410999df' AND y."productId" = 'zn_r7483') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7483' WHERE "productId" = 'p_f94ffbca1c59410999df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df');
UPDATE "PriceHistory" SET "productId" = 'zn_r7483' WHERE "productId" = 'p_f94ffbca1c59410999df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7483', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f94ffbca1c59410999df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f94ffbca1c59410999df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7483');
UPDATE "CartItem" SET "productId" = 'zn_r7483' WHERE "productId" = 'p_f94ffbca1c59410999df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7483' AND a."id" = 'p_f94ffbca1c59410999df' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df');
DELETE FROM "Product" WHERE "id" = 'p_f94ffbca1c59410999df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f94ffbca1c59410999df');

-- [cross, checked] Rollton lapsha 85 g → Лапша "Rollton" c говядиной по-домашнему Пакет 85 g х 40 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_743e9e3681a34fd8bf2d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_743e9e3681a34fd8bf2d' AND b."id" = 'zl_17224'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_743e9e3681a34fd8bf2d' AND y."productId" = 'zl_17224') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17224' WHERE "productId" = 'p_743e9e3681a34fd8bf2d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d');
UPDATE "PriceHistory" SET "productId" = 'zl_17224' WHERE "productId" = 'p_743e9e3681a34fd8bf2d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_17224', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_743e9e3681a34fd8bf2d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_743e9e3681a34fd8bf2d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17224');
UPDATE "CartItem" SET "productId" = 'zl_17224' WHERE "productId" = 'p_743e9e3681a34fd8bf2d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17224' AND a."id" = 'p_743e9e3681a34fd8bf2d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d');
DELETE FROM "Product" WHERE "id" = 'p_743e9e3681a34fd8bf2d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_743e9e3681a34fd8bf2d');

-- [cross, checked] Rollton vermishel 60 g → Вермишель быстрого приготовления "РОЛЛТОН" UZ со вкусом говядины 60 g х100 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a0c2949d65034740bf2f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a0c2949d65034740bf2f' AND b."id" = 'zn_r5806'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a0c2949d65034740bf2f' AND y."productId" = 'zn_r5806') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5806' WHERE "productId" = 'p_a0c2949d65034740bf2f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f');
UPDATE "PriceHistory" SET "productId" = 'zn_r5806' WHERE "productId" = 'p_a0c2949d65034740bf2f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5806', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a0c2949d65034740bf2f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a0c2949d65034740bf2f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5806');
UPDATE "CartItem" SET "productId" = 'zn_r5806' WHERE "productId" = 'p_a0c2949d65034740bf2f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5806' AND a."id" = 'p_a0c2949d65034740bf2f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f');
DELETE FROM "Product" WHERE "id" = 'p_a0c2949d65034740bf2f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a0c2949d65034740bf2f');

-- [cross, checked] Sanfor ultra sila 750 ml → Sanfor g'ubor ketkazuvchi 750 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a7a1dbbdc1044e918002', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a7a1dbbdc1044e918002' AND b."id" = 'an_17682'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a7a1dbbdc1044e918002' AND y."productId" = 'an_17682') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17682' WHERE "productId" = 'p_a7a1dbbdc1044e918002' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002');
UPDATE "PriceHistory" SET "productId" = 'an_17682' WHERE "productId" = 'p_a7a1dbbdc1044e918002' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17682', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a7a1dbbdc1044e918002' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a7a1dbbdc1044e918002' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17682');
UPDATE "CartItem" SET "productId" = 'an_17682' WHERE "productId" = 'p_a7a1dbbdc1044e918002' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17682' AND a."id" = 'p_a7a1dbbdc1044e918002' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002');
DELETE FROM "Product" WHERE "id" = 'p_a7a1dbbdc1044e918002' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a7a1dbbdc1044e918002');

-- [cross, checked] Sersuv dolina 450 ml → SOCHNAYA DOLINA 0,45 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0c2e1da50c8e4f24a1d8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0c2e1da50c8e4f24a1d8' AND b."id" = 'zn_r1081'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0c2e1da50c8e4f24a1d8' AND y."productId" = 'zn_r1081') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1081' WHERE "productId" = 'p_0c2e1da50c8e4f24a1d8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8');
UPDATE "PriceHistory" SET "productId" = 'zn_r1081' WHERE "productId" = 'p_0c2e1da50c8e4f24a1d8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1081', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0c2e1da50c8e4f24a1d8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0c2e1da50c8e4f24a1d8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1081');
UPDATE "CartItem" SET "productId" = 'zn_r1081' WHERE "productId" = 'p_0c2e1da50c8e4f24a1d8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1081' AND a."id" = 'p_0c2e1da50c8e4f24a1d8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8');
DELETE FROM "Product" WHERE "id" = 'p_0c2e1da50c8e4f24a1d8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0c2e1da50c8e4f24a1d8');

-- [cross, checked] Shampun 700 ml Fructis → Garnier Fructis SOS tiklovchi shampun 700 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_aa734ae547954df1b979', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_aa734ae547954df1b979' AND b."id" = 'an_11959'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_aa734ae547954df1b979' AND y."productId" = 'an_11959') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11959' WHERE "productId" = 'p_aa734ae547954df1b979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979');
UPDATE "PriceHistory" SET "productId" = 'an_11959' WHERE "productId" = 'p_aa734ae547954df1b979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_11959', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_aa734ae547954df1b979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_aa734ae547954df1b979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11959');
UPDATE "CartItem" SET "productId" = 'an_11959' WHERE "productId" = 'p_aa734ae547954df1b979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11959' AND a."id" = 'p_aa734ae547954df1b979' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979');
DELETE FROM "Product" WHERE "id" = 'p_aa734ae547954df1b979' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa734ae547954df1b979');

-- [cross, checked] Shampun deonika 380 ml → Deonica микробиом уход для чувствительной кожи головы шампунь 380 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_45e8dc28e8db4212a93c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_45e8dc28e8db4212a93c' AND b."id" = 'zl_12079'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_45e8dc28e8db4212a93c' AND y."productId" = 'zl_12079') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12079' WHERE "productId" = 'p_45e8dc28e8db4212a93c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c');
UPDATE "PriceHistory" SET "productId" = 'zl_12079' WHERE "productId" = 'p_45e8dc28e8db4212a93c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12079', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_45e8dc28e8db4212a93c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_45e8dc28e8db4212a93c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12079');
UPDATE "CartItem" SET "productId" = 'zl_12079' WHERE "productId" = 'p_45e8dc28e8db4212a93c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12079' AND a."id" = 'p_45e8dc28e8db4212a93c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c');
DELETE FROM "Product" WHERE "id" = 'p_45e8dc28e8db4212a93c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_45e8dc28e8db4212a93c');

-- [cross, checked] Shchedroye leto solnsa 250 g → Сливични масло шедрое солнце 250 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_fa1ce59bee0f41d8b0da', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fa1ce59bee0f41d8b0da' AND b."id" = 'bs_11875'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fa1ce59bee0f41d8b0da' AND y."productId" = 'bs_11875') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11875' WHERE "productId" = 'p_fa1ce59bee0f41d8b0da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da');
UPDATE "PriceHistory" SET "productId" = 'bs_11875' WHERE "productId" = 'p_fa1ce59bee0f41d8b0da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11875', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fa1ce59bee0f41d8b0da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fa1ce59bee0f41d8b0da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11875');
UPDATE "CartItem" SET "productId" = 'bs_11875' WHERE "productId" = 'p_fa1ce59bee0f41d8b0da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11875' AND a."id" = 'p_fa1ce59bee0f41d8b0da' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da');
DELETE FROM "Product" WHERE "id" = 'p_fa1ce59bee0f41d8b0da' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fa1ce59bee0f41d8b0da');

-- [cross, checked] Shoff baby oil 50 ml → Shoff bolalar yog'i 50 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d1c0e2ea3a5a46b2abee', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d1c0e2ea3a5a46b2abee' AND b."id" = 'an_17425'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d1c0e2ea3a5a46b2abee' AND y."productId" = 'an_17425') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17425' WHERE "productId" = 'p_d1c0e2ea3a5a46b2abee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee');
UPDATE "PriceHistory" SET "productId" = 'an_17425' WHERE "productId" = 'p_d1c0e2ea3a5a46b2abee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17425', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d1c0e2ea3a5a46b2abee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d1c0e2ea3a5a46b2abee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17425');
UPDATE "CartItem" SET "productId" = 'an_17425' WHERE "productId" = 'p_d1c0e2ea3a5a46b2abee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17425' AND a."id" = 'p_d1c0e2ea3a5a46b2abee' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee');
DELETE FROM "Product" WHERE "id" = 'p_d1c0e2ea3a5a46b2abee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d1c0e2ea3a5a46b2abee');

-- [cross, checked] Sirka zer 500 g turkiya → Zer лимонли 500 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_86efc1ddde45468eb6f2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_86efc1ddde45468eb6f2' AND b."id" = 'zl_21412'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_86efc1ddde45468eb6f2' AND y."productId" = 'zl_21412') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21412' WHERE "productId" = 'p_86efc1ddde45468eb6f2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2');
UPDATE "PriceHistory" SET "productId" = 'zl_21412' WHERE "productId" = 'p_86efc1ddde45468eb6f2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21412', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_86efc1ddde45468eb6f2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_86efc1ddde45468eb6f2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21412');
UPDATE "CartItem" SET "productId" = 'zl_21412' WHERE "productId" = 'p_86efc1ddde45468eb6f2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21412' AND a."id" = 'p_86efc1ddde45468eb6f2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2');
DELETE FROM "Product" WHERE "id" = 'p_86efc1ddde45468eb6f2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_86efc1ddde45468eb6f2');

-- [cross, checked] Skitless95 g → Драже Skittles Кисло микс 95 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_088c357a52514425b7e4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_088c357a52514425b7e4' AND b."id" = 'zl_21934'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_088c357a52514425b7e4' AND y."productId" = 'zl_21934') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21934' WHERE "productId" = 'p_088c357a52514425b7e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4');
UPDATE "PriceHistory" SET "productId" = 'zl_21934' WHERE "productId" = 'p_088c357a52514425b7e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21934', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_088c357a52514425b7e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_088c357a52514425b7e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21934');
UPDATE "CartItem" SET "productId" = 'zl_21934' WHERE "productId" = 'p_088c357a52514425b7e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21934' AND a."id" = 'p_088c357a52514425b7e4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4');
DELETE FROM "Product" WHERE "id" = 'p_088c357a52514425b7e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_088c357a52514425b7e4');

-- [cross, checked] Slobada 400 g → Slaboda Mayonez Olivkoviy 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_dd56b457bb6c42c3b1e8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dd56b457bb6c42c3b1e8' AND b."id" = 'zn_r4679'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dd56b457bb6c42c3b1e8' AND y."productId" = 'zn_r4679') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4679' WHERE "productId" = 'p_dd56b457bb6c42c3b1e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8');
UPDATE "PriceHistory" SET "productId" = 'zn_r4679' WHERE "productId" = 'p_dd56b457bb6c42c3b1e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4679', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dd56b457bb6c42c3b1e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dd56b457bb6c42c3b1e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4679');
UPDATE "CartItem" SET "productId" = 'zn_r4679' WHERE "productId" = 'p_dd56b457bb6c42c3b1e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4679' AND a."id" = 'p_dd56b457bb6c42c3b1e8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8');
DELETE FROM "Product" WHERE "id" = 'p_dd56b457bb6c42c3b1e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_dd56b457bb6c42c3b1e8');

-- [cross, checked] Sok Dobriy 1 l qimmati → Добрый, мангодан шарбат таркибли ичимлик Tetra Pak 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_54b5d663bc9f45dca752', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_54b5d663bc9f45dca752' AND b."id" = 'zn_r5869'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_54b5d663bc9f45dca752' AND y."productId" = 'zn_r5869') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5869' WHERE "productId" = 'p_54b5d663bc9f45dca752' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752');
UPDATE "PriceHistory" SET "productId" = 'zn_r5869' WHERE "productId" = 'p_54b5d663bc9f45dca752' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5869', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_54b5d663bc9f45dca752' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_54b5d663bc9f45dca752' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5869');
UPDATE "CartItem" SET "productId" = 'zn_r5869' WHERE "productId" = 'p_54b5d663bc9f45dca752' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5869' AND a."id" = 'p_54b5d663bc9f45dca752' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752');
DELETE FROM "Product" WHERE "id" = 'p_54b5d663bc9f45dca752' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_54b5d663bc9f45dca752');

-- [cross, checked] Sok kids 200 ml → Sok Kids tropik fruit 200 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_4e079594ef0b4b01b846', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4e079594ef0b4b01b846' AND b."id" = 'zn_r3745'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4e079594ef0b4b01b846' AND y."productId" = 'zn_r3745') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3745' WHERE "productId" = 'p_4e079594ef0b4b01b846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846');
UPDATE "PriceHistory" SET "productId" = 'zn_r3745' WHERE "productId" = 'p_4e079594ef0b4b01b846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3745', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4e079594ef0b4b01b846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4e079594ef0b4b01b846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3745');
UPDATE "CartItem" SET "productId" = 'zn_r3745' WHERE "productId" = 'p_4e079594ef0b4b01b846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3745' AND a."id" = 'p_4e079594ef0b4b01b846' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846');
DELETE FROM "Product" WHERE "id" = 'p_4e079594ef0b4b01b846' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e079594ef0b4b01b846');

-- [cross, checked] Sok nash sad 0,5 l → Nash Sad nok ta'mli 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e095c2a1bda6407c9ae2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e095c2a1bda6407c9ae2' AND b."id" = 'an_18554'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e095c2a1bda6407c9ae2' AND y."productId" = 'an_18554') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18554' WHERE "productId" = 'p_e095c2a1bda6407c9ae2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2');
UPDATE "PriceHistory" SET "productId" = 'an_18554' WHERE "productId" = 'p_e095c2a1bda6407c9ae2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18554', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e095c2a1bda6407c9ae2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e095c2a1bda6407c9ae2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18554');
UPDATE "CartItem" SET "productId" = 'an_18554' WHERE "productId" = 'p_e095c2a1bda6407c9ae2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18554' AND a."id" = 'p_e095c2a1bda6407c9ae2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2');
DELETE FROM "Product" WHERE "id" = 'p_e095c2a1bda6407c9ae2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e095c2a1bda6407c9ae2');

-- [cross, checked] Sorti afta 3000 g → Sorti Color avtomat kir yuvish kukuni 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_807041614cde4e1cbcd8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_807041614cde4e1cbcd8' AND b."id" = 'an_14150'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_807041614cde4e1cbcd8' AND y."productId" = 'an_14150') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14150' WHERE "productId" = 'p_807041614cde4e1cbcd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8');
UPDATE "PriceHistory" SET "productId" = 'an_14150' WHERE "productId" = 'p_807041614cde4e1cbcd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14150', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_807041614cde4e1cbcd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_807041614cde4e1cbcd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14150');
UPDATE "CartItem" SET "productId" = 'an_14150' WHERE "productId" = 'p_807041614cde4e1cbcd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14150' AND a."id" = 'p_807041614cde4e1cbcd8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8');
DELETE FROM "Product" WHERE "id" = 'p_807041614cde4e1cbcd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_807041614cde4e1cbcd8');

-- [cross, checked] Sovun Olivia 140 g → Туалетное мыло Olivia мальва 140 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5a4231eab95c484cbd3f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5a4231eab95c484cbd3f' AND b."id" = 'zn_r2987'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5a4231eab95c484cbd3f' AND y."productId" = 'zn_r2987') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2987' WHERE "productId" = 'p_5a4231eab95c484cbd3f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f');
UPDATE "PriceHistory" SET "productId" = 'zn_r2987' WHERE "productId" = 'p_5a4231eab95c484cbd3f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2987', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5a4231eab95c484cbd3f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5a4231eab95c484cbd3f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2987');
UPDATE "CartItem" SET "productId" = 'zn_r2987' WHERE "productId" = 'p_5a4231eab95c484cbd3f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2987' AND a."id" = 'p_5a4231eab95c484cbd3f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f');
DELETE FROM "Product" WHERE "id" = 'p_5a4231eab95c484cbd3f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5a4231eab95c484cbd3f');

-- [cross, checked] Spring choy 100 tali → Spring green tea 100x
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_418d013e883844fdb929', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_418d013e883844fdb929' AND b."id" = 'zl_10613'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_418d013e883844fdb929' AND y."productId" = 'zl_10613') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10613' WHERE "productId" = 'p_418d013e883844fdb929' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929');
UPDATE "PriceHistory" SET "productId" = 'zl_10613' WHERE "productId" = 'p_418d013e883844fdb929' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10613', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_418d013e883844fdb929' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_418d013e883844fdb929' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10613');
UPDATE "CartItem" SET "productId" = 'zl_10613' WHERE "productId" = 'p_418d013e883844fdb929' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10613' AND a."id" = 'p_418d013e883844fdb929' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929');
DELETE FROM "Product" WHERE "id" = 'p_418d013e883844fdb929' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_418d013e883844fdb929');

-- [cross, checked] Spring tea zira 350 g → Spring Tea choy 350 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3ad1a6e74b9a48f89ce7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3ad1a6e74b9a48f89ce7' AND b."id" = 'an_11744'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3ad1a6e74b9a48f89ce7' AND y."productId" = 'an_11744') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11744' WHERE "productId" = 'p_3ad1a6e74b9a48f89ce7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7');
UPDATE "PriceHistory" SET "productId" = 'an_11744' WHERE "productId" = 'p_3ad1a6e74b9a48f89ce7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_11744', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3ad1a6e74b9a48f89ce7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3ad1a6e74b9a48f89ce7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11744');
UPDATE "CartItem" SET "productId" = 'an_11744' WHERE "productId" = 'p_3ad1a6e74b9a48f89ce7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11744' AND a."id" = 'p_3ad1a6e74b9a48f89ce7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7');
DELETE FROM "Product" WHERE "id" = 'p_3ad1a6e74b9a48f89ce7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3ad1a6e74b9a48f89ce7');

-- [cross, checked] Sprite 450 g banochni → Sprite Moxito алюминий банка 0,45 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_858fdfbc9bd24267a214', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_858fdfbc9bd24267a214' AND b."id" = 'zl_19695'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_858fdfbc9bd24267a214' AND y."productId" = 'zl_19695') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19695' WHERE "productId" = 'p_858fdfbc9bd24267a214' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214');
UPDATE "PriceHistory" SET "productId" = 'zl_19695' WHERE "productId" = 'p_858fdfbc9bd24267a214' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_19695', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_858fdfbc9bd24267a214' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_858fdfbc9bd24267a214' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19695');
UPDATE "CartItem" SET "productId" = 'zl_19695' WHERE "productId" = 'p_858fdfbc9bd24267a214' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19695' AND a."id" = 'p_858fdfbc9bd24267a214' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214');
DELETE FROM "Product" WHERE "id" = 'p_858fdfbc9bd24267a214' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_858fdfbc9bd24267a214');

-- [cross, checked] Sut Lactel 200 g → Lactel коктейль локо моко со вкусом печенья 200 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0d80be3160224945bf84', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0d80be3160224945bf84' AND b."id" = 'zn_r4236'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0d80be3160224945bf84' AND y."productId" = 'zn_r4236') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4236' WHERE "productId" = 'p_0d80be3160224945bf84' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84');
UPDATE "PriceHistory" SET "productId" = 'zn_r4236' WHERE "productId" = 'p_0d80be3160224945bf84' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4236', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0d80be3160224945bf84' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0d80be3160224945bf84' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4236');
UPDATE "CartItem" SET "productId" = 'zn_r4236' WHERE "productId" = 'p_0d80be3160224945bf84' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4236' AND a."id" = 'p_0d80be3160224945bf84' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84');
DELETE FROM "Product" WHERE "id" = 'p_0d80be3160224945bf84' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0d80be3160224945bf84');

-- [cross, checked] Suyuq sovun Hayat 550 g → Суюқ совун Hayat антибактериал океан софлиги hayat полимер бутилка 550 g.4780010570477
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3c30969a18b04b6bab35', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3c30969a18b04b6bab35' AND b."id" = 'bs_20486'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3c30969a18b04b6bab35' AND y."productId" = 'bs_20486') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20486' WHERE "productId" = 'p_3c30969a18b04b6bab35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35');
UPDATE "PriceHistory" SET "productId" = 'bs_20486' WHERE "productId" = 'p_3c30969a18b04b6bab35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20486', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3c30969a18b04b6bab35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3c30969a18b04b6bab35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20486');
UPDATE "CartItem" SET "productId" = 'bs_20486' WHERE "productId" = 'p_3c30969a18b04b6bab35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20486' AND a."id" = 'p_3c30969a18b04b6bab35' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35');
DELETE FROM "Product" WHERE "id" = 'p_3c30969a18b04b6bab35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c30969a18b04b6bab35');

-- [cross, checked] Tala gel 1000 g → Tala, цитрус ифорли, полиэтилен чашка 1,0 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3cbc908eba654ac7b5b0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3cbc908eba654ac7b5b0' AND b."id" = 'zl_12163'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3cbc908eba654ac7b5b0' AND y."productId" = 'zl_12163') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12163' WHERE "productId" = 'p_3cbc908eba654ac7b5b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0');
UPDATE "PriceHistory" SET "productId" = 'zl_12163' WHERE "productId" = 'p_3cbc908eba654ac7b5b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12163', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3cbc908eba654ac7b5b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3cbc908eba654ac7b5b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12163');
UPDATE "CartItem" SET "productId" = 'zl_12163' WHERE "productId" = 'p_3cbc908eba654ac7b5b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12163' AND a."id" = 'p_3cbc908eba654ac7b5b0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0');
DELETE FROM "Product" WHERE "id" = 'p_3cbc908eba654ac7b5b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3cbc908eba654ac7b5b0');

-- [cross, checked] Tala gel 300 g → Tala sitrus ifori, chashkada 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f1e6d7e068324eb99721', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f1e6d7e068324eb99721' AND b."id" = 'an_19228'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f1e6d7e068324eb99721' AND y."productId" = 'an_19228') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19228' WHERE "productId" = 'p_f1e6d7e068324eb99721' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721');
UPDATE "PriceHistory" SET "productId" = 'an_19228' WHERE "productId" = 'p_f1e6d7e068324eb99721' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19228', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f1e6d7e068324eb99721' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f1e6d7e068324eb99721' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19228');
UPDATE "CartItem" SET "productId" = 'an_19228' WHERE "productId" = 'p_f1e6d7e068324eb99721' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19228' AND a."id" = 'p_f1e6d7e068324eb99721' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721');
DELETE FROM "Product" WHERE "id" = 'p_f1e6d7e068324eb99721' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1e6d7e068324eb99721');

-- [cross, checked] Tide avto 3 kg → Tide, color, пакет 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6e265c1f2a3744a98e68', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6e265c1f2a3744a98e68' AND b."id" = 'bs_13880'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6e265c1f2a3744a98e68' AND y."productId" = 'bs_13880') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13880' WHERE "productId" = 'p_6e265c1f2a3744a98e68' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68');
UPDATE "PriceHistory" SET "productId" = 'bs_13880' WHERE "productId" = 'p_6e265c1f2a3744a98e68' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13880', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6e265c1f2a3744a98e68' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6e265c1f2a3744a98e68' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13880');
UPDATE "CartItem" SET "productId" = 'bs_13880' WHERE "productId" = 'p_6e265c1f2a3744a98e68' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13880' AND a."id" = 'p_6e265c1f2a3744a98e68' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68');
DELETE FROM "Product" WHERE "id" = 'p_6e265c1f2a3744a98e68' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6e265c1f2a3744a98e68');

-- [cross, checked] Tide avto 6 kg → Tide Color avtomat kir yuvish kukuni 6 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_7eacdd4563dc4cd1ab99', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7eacdd4563dc4cd1ab99' AND b."id" = 'an_17777'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7eacdd4563dc4cd1ab99' AND y."productId" = 'an_17777') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17777' WHERE "productId" = 'p_7eacdd4563dc4cd1ab99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99');
UPDATE "PriceHistory" SET "productId" = 'an_17777' WHERE "productId" = 'p_7eacdd4563dc4cd1ab99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17777', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7eacdd4563dc4cd1ab99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7eacdd4563dc4cd1ab99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17777');
UPDATE "CartItem" SET "productId" = 'an_17777' WHERE "productId" = 'p_7eacdd4563dc4cd1ab99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17777' AND a."id" = 'p_7eacdd4563dc4cd1ab99' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99');
DELETE FROM "Product" WHERE "id" = 'p_7eacdd4563dc4cd1ab99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_7eacdd4563dc4cd1ab99');

-- [cross, checked] Tide avto 9 kg → Tide color,пакет 9 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0646cca56be24544bea4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0646cca56be24544bea4' AND b."id" = 'zl_19967'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0646cca56be24544bea4' AND y."productId" = 'zl_19967') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19967' WHERE "productId" = 'p_0646cca56be24544bea4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4');
UPDATE "PriceHistory" SET "productId" = 'zl_19967' WHERE "productId" = 'p_0646cca56be24544bea4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_19967', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0646cca56be24544bea4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0646cca56be24544bea4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19967');
UPDATE "CartItem" SET "productId" = 'zl_19967' WHERE "productId" = 'p_0646cca56be24544bea4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19967' AND a."id" = 'p_0646cca56be24544bea4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4');
DELETE FROM "Product" WHERE "id" = 'p_0646cca56be24544bea4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0646cca56be24544bea4');

-- [cross, checked] Today kurasan → Today круассан с вишневой начинкой
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0285b2f87eab472ab75c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0285b2f87eab472ab75c' AND b."id" = 'zn_r143'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0285b2f87eab472ab75c' AND y."productId" = 'zn_r143') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r143' WHERE "productId" = 'p_0285b2f87eab472ab75c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c');
UPDATE "PriceHistory" SET "productId" = 'zn_r143' WHERE "productId" = 'p_0285b2f87eab472ab75c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r143', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0285b2f87eab472ab75c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0285b2f87eab472ab75c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r143');
UPDATE "CartItem" SET "productId" = 'zn_r143' WHERE "productId" = 'p_0285b2f87eab472ab75c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r143' AND a."id" = 'p_0285b2f87eab472ab75c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c');
DELETE FROM "Product" WHERE "id" = 'p_0285b2f87eab472ab75c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0285b2f87eab472ab75c');

-- [cross, checked] Tonkiye vafli 144 g → Yashkino Тонкие вафли 144 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_64d9cf1a84144b179e42', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_64d9cf1a84144b179e42' AND b."id" = 'bs_11866'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_64d9cf1a84144b179e42' AND y."productId" = 'bs_11866') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11866' WHERE "productId" = 'p_64d9cf1a84144b179e42' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42');
UPDATE "PriceHistory" SET "productId" = 'bs_11866' WHERE "productId" = 'p_64d9cf1a84144b179e42' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11866', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_64d9cf1a84144b179e42' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_64d9cf1a84144b179e42' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11866');
UPDATE "CartItem" SET "productId" = 'bs_11866' WHERE "productId" = 'p_64d9cf1a84144b179e42' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11866' AND a."id" = 'p_64d9cf1a84144b179e42' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42');
DELETE FROM "Product" WHERE "id" = 'p_64d9cf1a84144b179e42' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64d9cf1a84144b179e42');

-- [cross, checked] Tort super gold 1 → Super Gold Yevropa torti
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3e256e4d67b547fdb29f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3e256e4d67b547fdb29f' AND b."id" = 'an_14841'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3e256e4d67b547fdb29f' AND y."productId" = 'an_14841') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14841' WHERE "productId" = 'p_3e256e4d67b547fdb29f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f');
UPDATE "PriceHistory" SET "productId" = 'an_14841' WHERE "productId" = 'p_3e256e4d67b547fdb29f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14841', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3e256e4d67b547fdb29f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3e256e4d67b547fdb29f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14841');
UPDATE "CartItem" SET "productId" = 'an_14841' WHERE "productId" = 'p_3e256e4d67b547fdb29f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14841' AND a."id" = 'p_3e256e4d67b547fdb29f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f');
DELETE FROM "Product" WHERE "id" = 'p_3e256e4d67b547fdb29f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3e256e4d67b547fdb29f');

-- [cross, checked] Toza liniya 250 ml → Чистая Линия 250 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_b6f854fc083f4c20bc9e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b6f854fc083f4c20bc9e' AND b."id" = 'zn_r7583'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b6f854fc083f4c20bc9e' AND y."productId" = 'zn_r7583') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7583' WHERE "productId" = 'p_b6f854fc083f4c20bc9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e');
UPDATE "PriceHistory" SET "productId" = 'zn_r7583' WHERE "productId" = 'p_b6f854fc083f4c20bc9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7583', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b6f854fc083f4c20bc9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b6f854fc083f4c20bc9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7583');
UPDATE "CartItem" SET "productId" = 'zn_r7583' WHERE "productId" = 'p_b6f854fc083f4c20bc9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7583' AND a."id" = 'p_b6f854fc083f4c20bc9e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e');
DELETE FROM "Product" WHERE "id" = 'p_b6f854fc083f4c20bc9e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b6f854fc083f4c20bc9e');

-- [cross, checked] Toza liniya 400 ml → Chistaya Liniya shampun 400 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a1fb26e7d025442c8079', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a1fb26e7d025442c8079' AND b."id" = 'an_12776'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a1fb26e7d025442c8079' AND y."productId" = 'an_12776') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12776' WHERE "productId" = 'p_a1fb26e7d025442c8079' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079');
UPDATE "PriceHistory" SET "productId" = 'an_12776' WHERE "productId" = 'p_a1fb26e7d025442c8079' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_12776', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a1fb26e7d025442c8079' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a1fb26e7d025442c8079' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12776');
UPDATE "CartItem" SET "productId" = 'an_12776' WHERE "productId" = 'p_a1fb26e7d025442c8079' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12776' AND a."id" = 'p_a1fb26e7d025442c8079' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079');
DELETE FROM "Product" WHERE "id" = 'p_a1fb26e7d025442c8079' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a1fb26e7d025442c8079');

-- [cross, checked] Toza liniya sovun 75 g → Косметическое мыло "Chistaya Liniya" сочное алое 75 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_868c3139eb7d4def9138', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_868c3139eb7d4def9138' AND b."id" = 'bs_10633'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_868c3139eb7d4def9138' AND y."productId" = 'bs_10633') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10633' WHERE "productId" = 'p_868c3139eb7d4def9138' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138');
UPDATE "PriceHistory" SET "productId" = 'bs_10633' WHERE "productId" = 'p_868c3139eb7d4def9138' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10633', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_868c3139eb7d4def9138' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_868c3139eb7d4def9138' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10633');
UPDATE "CartItem" SET "productId" = 'bs_10633' WHERE "productId" = 'p_868c3139eb7d4def9138' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10633' AND a."id" = 'p_868c3139eb7d4def9138' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138');
DELETE FROM "Product" WHERE "id" = 'p_868c3139eb7d4def9138' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_868c3139eb7d4def9138');

-- [cross, checked] Tozalagich melodiya 285 ml → Melodiya Aromatov havo tozalagich, dengiz 285 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_eca034e6ecfc4b04bb7e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_eca034e6ecfc4b04bb7e' AND b."id" = 'an_19860'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_eca034e6ecfc4b04bb7e' AND y."productId" = 'an_19860') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19860' WHERE "productId" = 'p_eca034e6ecfc4b04bb7e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e');
UPDATE "PriceHistory" SET "productId" = 'an_19860' WHERE "productId" = 'p_eca034e6ecfc4b04bb7e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19860', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_eca034e6ecfc4b04bb7e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_eca034e6ecfc4b04bb7e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19860');
UPDATE "CartItem" SET "productId" = 'an_19860' WHERE "productId" = 'p_eca034e6ecfc4b04bb7e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19860' AND a."id" = 'p_eca034e6ecfc4b04bb7e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e');
DELETE FROM "Product" WHERE "id" = 'p_eca034e6ecfc4b04bb7e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_eca034e6ecfc4b04bb7e');

-- [cross, checked] Tozalagich romantika 300 ml → Освежитель воздуха Романтика Бразильский карнавал 300 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_4e62d2e19ff44b73bd35', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4e62d2e19ff44b73bd35' AND b."id" = 'bs_10923'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4e62d2e19ff44b73bd35' AND y."productId" = 'bs_10923') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10923' WHERE "productId" = 'p_4e62d2e19ff44b73bd35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35');
UPDATE "PriceHistory" SET "productId" = 'bs_10923' WHERE "productId" = 'p_4e62d2e19ff44b73bd35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10923', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4e62d2e19ff44b73bd35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4e62d2e19ff44b73bd35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10923');
UPDATE "CartItem" SET "productId" = 'bs_10923' WHERE "productId" = 'p_4e62d2e19ff44b73bd35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10923' AND a."id" = 'p_4e62d2e19ff44b73bd35' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35');
DELETE FROM "Product" WHERE "id" = 'p_4e62d2e19ff44b73bd35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4e62d2e19ff44b73bd35');

-- [cross, checked] Tuzlama 0,7 l → Mumtoz tuzlama, assorti 0,7 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_aa13220d65ae4a9ca095', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_aa13220d65ae4a9ca095' AND b."id" = 'an_15479'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_aa13220d65ae4a9ca095' AND y."productId" = 'an_15479') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15479' WHERE "productId" = 'p_aa13220d65ae4a9ca095' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095');
UPDATE "PriceHistory" SET "productId" = 'an_15479' WHERE "productId" = 'p_aa13220d65ae4a9ca095' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15479', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_aa13220d65ae4a9ca095' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_aa13220d65ae4a9ca095' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15479');
UPDATE "CartItem" SET "productId" = 'an_15479' WHERE "productId" = 'p_aa13220d65ae4a9ca095' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15479' AND a."id" = 'p_aa13220d65ae4a9ca095' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095');
DELETE FROM "Product" WHERE "id" = 'p_aa13220d65ae4a9ca095' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_aa13220d65ae4a9ca095');

-- [cross, checked] Tuzlama 1,8 l → Mumtoz tuzlama, assorti 1,8 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e5186953f6a4470a93d4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e5186953f6a4470a93d4' AND b."id" = 'an_15478'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e5186953f6a4470a93d4' AND y."productId" = 'an_15478') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15478' WHERE "productId" = 'p_e5186953f6a4470a93d4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4');
UPDATE "PriceHistory" SET "productId" = 'an_15478' WHERE "productId" = 'p_e5186953f6a4470a93d4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15478', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e5186953f6a4470a93d4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e5186953f6a4470a93d4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15478');
UPDATE "CartItem" SET "productId" = 'an_15478' WHERE "productId" = 'p_e5186953f6a4470a93d4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15478' AND a."id" = 'p_e5186953f6a4470a93d4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4');
DELETE FROM "Product" WHERE "id" = 'p_e5186953f6a4470a93d4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e5186953f6a4470a93d4');

-- [cross, checked] Ulker oneo 21 g → Oneo tarvuz 21 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_753ddd4c4fcb4f5e942b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_753ddd4c4fcb4f5e942b' AND b."id" = 'zl_18130'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_753ddd4c4fcb4f5e942b' AND y."productId" = 'zl_18130') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18130' WHERE "productId" = 'p_753ddd4c4fcb4f5e942b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b');
UPDATE "PriceHistory" SET "productId" = 'zl_18130' WHERE "productId" = 'p_753ddd4c4fcb4f5e942b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18130', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_753ddd4c4fcb4f5e942b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_753ddd4c4fcb4f5e942b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18130');
UPDATE "CartItem" SET "productId" = 'zl_18130' WHERE "productId" = 'p_753ddd4c4fcb4f5e942b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18130' AND a."id" = 'p_753ddd4c4fcb4f5e942b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b');
DELETE FROM "Product" WHERE "id" = 'p_753ddd4c4fcb4f5e942b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_753ddd4c4fcb4f5e942b');

-- [cross, checked] Up 125 ml → Up, Олма, Тетра пак 0,125 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_67af22c5825747449d45', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_67af22c5825747449d45' AND b."id" = 'zn_r1272'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_67af22c5825747449d45' AND y."productId" = 'zn_r1272') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1272' WHERE "productId" = 'p_67af22c5825747449d45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45');
UPDATE "PriceHistory" SET "productId" = 'zn_r1272' WHERE "productId" = 'p_67af22c5825747449d45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1272', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_67af22c5825747449d45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_67af22c5825747449d45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1272');
UPDATE "CartItem" SET "productId" = 'zn_r1272' WHERE "productId" = 'p_67af22c5825747449d45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1272' AND a."id" = 'p_67af22c5825747449d45' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45');
DELETE FROM "Product" WHERE "id" = 'p_67af22c5825747449d45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_67af22c5825747449d45');

-- [cross, checked] Utenok 500 ml gel → Туалетный Утенок Цитрус 500 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a306665be5a84918911f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a306665be5a84918911f' AND b."id" = 'zn_r6259'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a306665be5a84918911f' AND y."productId" = 'zn_r6259') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6259' WHERE "productId" = 'p_a306665be5a84918911f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f');
UPDATE "PriceHistory" SET "productId" = 'zn_r6259' WHERE "productId" = 'p_a306665be5a84918911f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6259', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a306665be5a84918911f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a306665be5a84918911f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6259');
UPDATE "CartItem" SET "productId" = 'zn_r6259' WHERE "productId" = 'p_a306665be5a84918911f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6259' AND a."id" = 'p_a306665be5a84918911f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f');
DELETE FROM "Product" WHERE "id" = 'p_a306665be5a84918911f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a306665be5a84918911f');

-- [cross, checked] Vafli golland Yashkino 290 g → Яшкино, карамел 290 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_64381699a9e24e00ad82', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_64381699a9e24e00ad82' AND b."id" = 'zl_13752'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_64381699a9e24e00ad82' AND y."productId" = 'zl_13752') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13752' WHERE "productId" = 'p_64381699a9e24e00ad82' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82');
UPDATE "PriceHistory" SET "productId" = 'zl_13752' WHERE "productId" = 'p_64381699a9e24e00ad82' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13752', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_64381699a9e24e00ad82' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_64381699a9e24e00ad82' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13752');
UPDATE "CartItem" SET "productId" = 'zl_13752' WHERE "productId" = 'p_64381699a9e24e00ad82' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13752' AND a."id" = 'p_64381699a9e24e00ad82' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82');
DELETE FROM "Product" WHERE "id" = 'p_64381699a9e24e00ad82' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_64381699a9e24e00ad82');

-- [cross, checked] Vafli rokki 125 g → Rokki Kroki quyultirilgan sut ta'mli vafli 125 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_b366efd6c6324a09a5cb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b366efd6c6324a09a5cb' AND b."id" = 'an_10025'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b366efd6c6324a09a5cb' AND y."productId" = 'an_10025') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_10025' WHERE "productId" = 'p_b366efd6c6324a09a5cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb');
UPDATE "PriceHistory" SET "productId" = 'an_10025' WHERE "productId" = 'p_b366efd6c6324a09a5cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_10025', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b366efd6c6324a09a5cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b366efd6c6324a09a5cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_10025');
UPDATE "CartItem" SET "productId" = 'an_10025' WHERE "productId" = 'p_b366efd6c6324a09a5cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_10025' AND a."id" = 'p_b366efd6c6324a09a5cb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb');
DELETE FROM "Product" WHERE "id" = 'p_b366efd6c6324a09a5cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_b366efd6c6324a09a5cb');

-- [cross, checked] Vafli Roshen vafers 216 g → Roshen kakaoli vafli 216 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_fb0276534b9d4b6d97b8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fb0276534b9d4b6d97b8' AND b."id" = 'an_19334'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fb0276534b9d4b6d97b8' AND y."productId" = 'an_19334') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19334' WHERE "productId" = 'p_fb0276534b9d4b6d97b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8');
UPDATE "PriceHistory" SET "productId" = 'an_19334' WHERE "productId" = 'p_fb0276534b9d4b6d97b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19334', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fb0276534b9d4b6d97b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fb0276534b9d4b6d97b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19334');
UPDATE "CartItem" SET "productId" = 'an_19334' WHERE "productId" = 'p_fb0276534b9d4b6d97b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19334' AND a."id" = 'p_fb0276534b9d4b6d97b8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8');
DELETE FROM "Product" WHERE "id" = 'p_fb0276534b9d4b6d97b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_fb0276534b9d4b6d97b8');

-- [cross, checked] Vafli tort Yashkino 250 g → Вафельный Торт Яшкино глазированный с фундуком 250 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3c44582cf5b84ff598bc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3c44582cf5b84ff598bc' AND b."id" = 'zn_r7200'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3c44582cf5b84ff598bc' AND y."productId" = 'zn_r7200') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7200' WHERE "productId" = 'p_3c44582cf5b84ff598bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc');
UPDATE "PriceHistory" SET "productId" = 'zn_r7200' WHERE "productId" = 'p_3c44582cf5b84ff598bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7200', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3c44582cf5b84ff598bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3c44582cf5b84ff598bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7200');
UPDATE "CartItem" SET "productId" = 'zn_r7200' WHERE "productId" = 'p_3c44582cf5b84ff598bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7200' AND a."id" = 'p_3c44582cf5b84ff598bc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc');
DELETE FROM "Product" WHERE "id" = 'p_3c44582cf5b84ff598bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3c44582cf5b84ff598bc');

-- [cross, checked] Vafli Yashkino 200 g → Yashkino Vafli S Xalvoy 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3059b6a3030b4e80a3a9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3059b6a3030b4e80a3a9' AND b."id" = 'zl_22491'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3059b6a3030b4e80a3a9' AND y."productId" = 'zl_22491') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22491' WHERE "productId" = 'p_3059b6a3030b4e80a3a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9');
UPDATE "PriceHistory" SET "productId" = 'zl_22491' WHERE "productId" = 'p_3059b6a3030b4e80a3a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22491', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3059b6a3030b4e80a3a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3059b6a3030b4e80a3a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22491');
UPDATE "CartItem" SET "productId" = 'zl_22491' WHERE "productId" = 'p_3059b6a3030b4e80a3a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22491' AND a."id" = 'p_3059b6a3030b4e80a3a9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9');
DELETE FROM "Product" WHERE "id" = 'p_3059b6a3030b4e80a3a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3059b6a3030b4e80a3a9');

-- [cross, checked] Vafli Yashkino 300 g → Яшкино қаймоқли 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2f25ef87b0d6453fa916', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2f25ef87b0d6453fa916' AND b."id" = 'zl_20810'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2f25ef87b0d6453fa916' AND y."productId" = 'zl_20810') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20810' WHERE "productId" = 'p_2f25ef87b0d6453fa916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916');
UPDATE "PriceHistory" SET "productId" = 'zl_20810' WHERE "productId" = 'p_2f25ef87b0d6453fa916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20810', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2f25ef87b0d6453fa916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2f25ef87b0d6453fa916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20810');
UPDATE "CartItem" SET "productId" = 'zl_20810' WHERE "productId" = 'p_2f25ef87b0d6453fa916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20810' AND a."id" = 'p_2f25ef87b0d6453fa916' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916');
DELETE FROM "Product" WHERE "id" = 'p_2f25ef87b0d6453fa916' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2f25ef87b0d6453fa916');

-- [cross, checked] Vanish 100 ml → Vanish Oxi Advance gilamni qo'lda tozalash vositasi 100 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1fa0086978bf4192b0aa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1fa0086978bf4192b0aa' AND b."id" = 'an_12759'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1fa0086978bf4192b0aa' AND y."productId" = 'an_12759') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12759' WHERE "productId" = 'p_1fa0086978bf4192b0aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa');
UPDATE "PriceHistory" SET "productId" = 'an_12759' WHERE "productId" = 'p_1fa0086978bf4192b0aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_12759', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1fa0086978bf4192b0aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1fa0086978bf4192b0aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12759');
UPDATE "CartItem" SET "productId" = 'an_12759' WHERE "productId" = 'p_1fa0086978bf4192b0aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12759' AND a."id" = 'p_1fa0086978bf4192b0aa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa');
DELETE FROM "Product" WHERE "id" = 'p_1fa0086978bf4192b0aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1fa0086978bf4192b0aa');

-- [cross, checked] Vinut suv 0,33 l → Dobryanka Vinut ichimligi, temir bankada 330 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_05a94ca0ad134e7f8093', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_05a94ca0ad134e7f8093' AND b."id" = 'an_19641'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_05a94ca0ad134e7f8093' AND y."productId" = 'an_19641') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19641' WHERE "productId" = 'p_05a94ca0ad134e7f8093' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093');
UPDATE "PriceHistory" SET "productId" = 'an_19641' WHERE "productId" = 'p_05a94ca0ad134e7f8093' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19641', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_05a94ca0ad134e7f8093' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_05a94ca0ad134e7f8093' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19641');
UPDATE "CartItem" SET "productId" = 'an_19641' WHERE "productId" = 'p_05a94ca0ad134e7f8093' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19641' AND a."id" = 'p_05a94ca0ad134e7f8093' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093');
DELETE FROM "Product" WHERE "id" = 'p_05a94ca0ad134e7f8093' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_05a94ca0ad134e7f8093');

-- [cross, checked] Ws gel anti rjavchina 1 l → Grass wc-gel 1000 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e3939dc256f74f0eabcf', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e3939dc256f74f0eabcf' AND b."id" = 'zn_r2244'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e3939dc256f74f0eabcf' AND y."productId" = 'zn_r2244') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2244' WHERE "productId" = 'p_e3939dc256f74f0eabcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf');
UPDATE "PriceHistory" SET "productId" = 'zn_r2244' WHERE "productId" = 'p_e3939dc256f74f0eabcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2244', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e3939dc256f74f0eabcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e3939dc256f74f0eabcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2244');
UPDATE "CartItem" SET "productId" = 'zn_r2244' WHERE "productId" = 'p_e3939dc256f74f0eabcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2244' AND a."id" = 'p_e3939dc256f74f0eabcf' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf');
DELETE FROM "Product" WHERE "id" = 'p_e3939dc256f74f0eabcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3939dc256f74f0eabcf');

-- [cross, checked] Xalls 25 g → Halls asal va limon ta'mli 25 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_ca6ecb94747147e69b60', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ca6ecb94747147e69b60' AND b."id" = 'an_21003'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ca6ecb94747147e69b60' AND y."productId" = 'an_21003') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21003' WHERE "productId" = 'p_ca6ecb94747147e69b60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60');
UPDATE "PriceHistory" SET "productId" = 'an_21003' WHERE "productId" = 'p_ca6ecb94747147e69b60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21003', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ca6ecb94747147e69b60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ca6ecb94747147e69b60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21003');
UPDATE "CartItem" SET "productId" = 'an_21003' WHERE "productId" = 'p_ca6ecb94747147e69b60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21003' AND a."id" = 'p_ca6ecb94747147e69b60' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60');
DELETE FROM "Product" WHERE "id" = 'p_ca6ecb94747147e69b60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ca6ecb94747147e69b60');

-- [cross, checked] Ximalaya 125 g → Himalaya krem va asalli oziqlantiruvchi sovun 125 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_5fd746cd7136446d9644', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5fd746cd7136446d9644' AND b."id" = 'an_19046'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5fd746cd7136446d9644' AND y."productId" = 'an_19046') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19046' WHERE "productId" = 'p_5fd746cd7136446d9644' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644');
UPDATE "PriceHistory" SET "productId" = 'an_19046' WHERE "productId" = 'p_5fd746cd7136446d9644' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19046', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5fd746cd7136446d9644' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5fd746cd7136446d9644' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19046');
UPDATE "CartItem" SET "productId" = 'an_19046' WHERE "productId" = 'p_5fd746cd7136446d9644' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19046' AND a."id" = 'p_5fd746cd7136446d9644' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644');
DELETE FROM "Product" WHERE "id" = 'p_5fd746cd7136446d9644' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_5fd746cd7136446d9644');

-- [cross, checked] Yashkino 170 g → Yashkino печенье шоколадным вкусом 170 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_079e9fec5b504942a759', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_079e9fec5b504942a759' AND b."id" = 'bs_11852'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_079e9fec5b504942a759' AND y."productId" = 'bs_11852') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11852' WHERE "productId" = 'p_079e9fec5b504942a759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759');
UPDATE "PriceHistory" SET "productId" = 'bs_11852' WHERE "productId" = 'p_079e9fec5b504942a759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11852', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_079e9fec5b504942a759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_079e9fec5b504942a759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11852');
UPDATE "CartItem" SET "productId" = 'bs_11852' WHERE "productId" = 'p_079e9fec5b504942a759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11852' AND a."id" = 'p_079e9fec5b504942a759' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759');
DELETE FROM "Product" WHERE "id" = 'p_079e9fec5b504942a759' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_079e9fec5b504942a759');

-- [cross, checked] Yashkino golland 165 g → Яшкино голландские с начинкой из Вареной сгущенки 165 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_9cfb874898404baeba32', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9cfb874898404baeba32' AND b."id" = 'zl_20805'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9cfb874898404baeba32' AND y."productId" = 'zl_20805') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20805' WHERE "productId" = 'p_9cfb874898404baeba32' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32');
UPDATE "PriceHistory" SET "productId" = 'zl_20805' WHERE "productId" = 'p_9cfb874898404baeba32' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20805', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9cfb874898404baeba32' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9cfb874898404baeba32' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20805');
UPDATE "CartItem" SET "productId" = 'zl_20805' WHERE "productId" = 'p_9cfb874898404baeba32' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20805' AND a."id" = 'p_9cfb874898404baeba32' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32');
DELETE FROM "Product" WHERE "id" = 'p_9cfb874898404baeba32' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9cfb874898404baeba32');

-- [cross, checked] Yashkino mini pay 180 g → Яшкино мини-пай голландский с яблочной начинкой 180 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_8e9d22a2f1504fee989b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8e9d22a2f1504fee989b' AND b."id" = 'zl_20792'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8e9d22a2f1504fee989b' AND y."productId" = 'zl_20792') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20792' WHERE "productId" = 'p_8e9d22a2f1504fee989b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b');
UPDATE "PriceHistory" SET "productId" = 'zl_20792' WHERE "productId" = 'p_8e9d22a2f1504fee989b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20792', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8e9d22a2f1504fee989b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8e9d22a2f1504fee989b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20792');
UPDATE "CartItem" SET "productId" = 'zl_20792' WHERE "productId" = 'p_8e9d22a2f1504fee989b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20792' AND a."id" = 'p_8e9d22a2f1504fee989b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b');
DELETE FROM "Product" WHERE "id" = 'p_8e9d22a2f1504fee989b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_8e9d22a2f1504fee989b');

-- [cross, checked] Yashkino mini rulet 175 g → Мини-рулеты бисквитный Яшкино Клубничные, 175 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_0030a3a800634d7fa7b8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0030a3a800634d7fa7b8' AND b."id" = 'zl_22480'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0030a3a800634d7fa7b8' AND y."productId" = 'zl_22480') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22480' WHERE "productId" = 'p_0030a3a800634d7fa7b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8');
UPDATE "PriceHistory" SET "productId" = 'zl_22480' WHERE "productId" = 'p_0030a3a800634d7fa7b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22480', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0030a3a800634d7fa7b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0030a3a800634d7fa7b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22480');
UPDATE "CartItem" SET "productId" = 'zl_22480' WHERE "productId" = 'p_0030a3a800634d7fa7b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22480' AND a."id" = 'p_0030a3a800634d7fa7b8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8');
DELETE FROM "Product" WHERE "id" = 'p_0030a3a800634d7fa7b8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_0030a3a800634d7fa7b8');

-- [cross, checked] Yashkino pechenye 215 g → Печенье со вкусом земл. Яшкино, 215 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_4ca59f43a5ff453c86cc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4ca59f43a5ff453c86cc' AND b."id" = 'zn_r7171'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4ca59f43a5ff453c86cc' AND y."productId" = 'zn_r7171') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7171' WHERE "productId" = 'p_4ca59f43a5ff453c86cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc');
UPDATE "PriceHistory" SET "productId" = 'zn_r7171' WHERE "productId" = 'p_4ca59f43a5ff453c86cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7171', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4ca59f43a5ff453c86cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4ca59f43a5ff453c86cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7171');
UPDATE "CartItem" SET "productId" = 'zn_r7171' WHERE "productId" = 'p_4ca59f43a5ff453c86cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7171' AND a."id" = 'p_4ca59f43a5ff453c86cc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc');
DELETE FROM "Product" WHERE "id" = 'p_4ca59f43a5ff453c86cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_4ca59f43a5ff453c86cc');

-- [cross, checked] Yogurt 120 g savushkin → Savushkin yogurt, shaftoli va mango 120 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_6ce5ec8791404371969d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6ce5ec8791404371969d' AND b."id" = 'an_19373'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6ce5ec8791404371969d' AND y."productId" = 'an_19373') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19373' WHERE "productId" = 'p_6ce5ec8791404371969d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d');
UPDATE "PriceHistory" SET "productId" = 'an_19373' WHERE "productId" = 'p_6ce5ec8791404371969d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19373', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6ce5ec8791404371969d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6ce5ec8791404371969d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19373');
UPDATE "CartItem" SET "productId" = 'an_19373' WHERE "productId" = 'p_6ce5ec8791404371969d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19373' AND a."id" = 'p_6ce5ec8791404371969d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d');
DELETE FROM "Product" WHERE "id" = 'p_6ce5ec8791404371969d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_6ce5ec8791404371969d');

-- [cross, checked] Yogurt Lactel 280 g → Питьевой йогурт Lactel ЧЕРНОСЛИВ 280 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_be9bab94fc3d48c3bce9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_be9bab94fc3d48c3bce9' AND b."id" = 'zn_r3953'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_be9bab94fc3d48c3bce9' AND y."productId" = 'zn_r3953') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3953' WHERE "productId" = 'p_be9bab94fc3d48c3bce9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9');
UPDATE "PriceHistory" SET "productId" = 'zn_r3953' WHERE "productId" = 'p_be9bab94fc3d48c3bce9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3953', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_be9bab94fc3d48c3bce9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_be9bab94fc3d48c3bce9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3953');
UPDATE "CartItem" SET "productId" = 'zn_r3953' WHERE "productId" = 'p_be9bab94fc3d48c3bce9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3953' AND a."id" = 'p_be9bab94fc3d48c3bce9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9');
DELETE FROM "Product" WHERE "id" = 'p_be9bab94fc3d48c3bce9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_be9bab94fc3d48c3bce9');

-- [cross, checked] Yumshoq vafli 120 g → Яшкино, юмшоқ шоколадли крем 120 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f529017e911949ef9fb6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f529017e911949ef9fb6' AND b."id" = 'zn_r2292'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f529017e911949ef9fb6' AND y."productId" = 'zn_r2292') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2292' WHERE "productId" = 'p_f529017e911949ef9fb6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6');
UPDATE "PriceHistory" SET "productId" = 'zn_r2292' WHERE "productId" = 'p_f529017e911949ef9fb6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2292', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f529017e911949ef9fb6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f529017e911949ef9fb6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2292');
UPDATE "CartItem" SET "productId" = 'zn_r2292' WHERE "productId" = 'p_f529017e911949ef9fb6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2292' AND a."id" = 'p_f529017e911949ef9fb6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6');
DELETE FROM "Product" WHERE "id" = 'p_f529017e911949ef9fb6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f529017e911949ef9fb6');

-- [cross, checked] Zarkant parijel 210 g → Парижель малина-сгу.молоко 210 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_1c3584e55cd74d368149', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1c3584e55cd74d368149' AND b."id" = 'zn_r728'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1c3584e55cd74d368149' AND y."productId" = 'zn_r728') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r728' WHERE "productId" = 'p_1c3584e55cd74d368149' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149');
UPDATE "PriceHistory" SET "productId" = 'zn_r728' WHERE "productId" = 'p_1c3584e55cd74d368149' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r728', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1c3584e55cd74d368149' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1c3584e55cd74d368149' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r728');
UPDATE "CartItem" SET "productId" = 'zn_r728' WHERE "productId" = 'p_1c3584e55cd74d368149' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r728' AND a."id" = 'p_1c3584e55cd74d368149' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149');
DELETE FROM "Product" WHERE "id" = 'p_1c3584e55cd74d368149' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_1c3584e55cd74d368149');

-- [cross, checked] Zarqand amerikano 165 g → Amerikano, apelsin ta'mli 165 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2db3d925be8044658072', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2db3d925be8044658072' AND b."id" = 'an_21700'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2db3d925be8044658072' AND y."productId" = 'an_21700') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21700' WHERE "productId" = 'p_2db3d925be8044658072' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072');
UPDATE "PriceHistory" SET "productId" = 'an_21700' WHERE "productId" = 'p_2db3d925be8044658072' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21700', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2db3d925be8044658072' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2db3d925be8044658072' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21700');
UPDATE "CartItem" SET "productId" = 'an_21700' WHERE "productId" = 'p_2db3d925be8044658072' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21700' AND a."id" = 'p_2db3d925be8044658072' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072');
DELETE FROM "Product" WHERE "id" = 'p_2db3d925be8044658072' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2db3d925be8044658072');

-- [cross, checked] Zarqand mini karamel 180 g → Mini americano caramel mango Zarqand 180 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_993050ab3c224ec48387', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_993050ab3c224ec48387' AND b."id" = 'zn_r1273'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_993050ab3c224ec48387' AND y."productId" = 'zn_r1273') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1273' WHERE "productId" = 'p_993050ab3c224ec48387' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387');
UPDATE "PriceHistory" SET "productId" = 'zn_r1273' WHERE "productId" = 'p_993050ab3c224ec48387' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1273', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_993050ab3c224ec48387' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_993050ab3c224ec48387' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1273');
UPDATE "CartItem" SET "productId" = 'zn_r1273' WHERE "productId" = 'p_993050ab3c224ec48387' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1273' AND a."id" = 'p_993050ab3c224ec48387' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387');
DELETE FROM "Product" WHERE "id" = 'p_993050ab3c224ec48387' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_993050ab3c224ec48387');

-- [cross, checked] Zigi zagi 450 ml → Zigi choy, mango va moychechak ta'mli, temir bankada 0,45 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e3f643171d5945d187c0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e3f643171d5945d187c0' AND b."id" = 'an_17457'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e3f643171d5945d187c0' AND y."productId" = 'an_17457') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17457' WHERE "productId" = 'p_e3f643171d5945d187c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0');
UPDATE "PriceHistory" SET "productId" = 'an_17457' WHERE "productId" = 'p_e3f643171d5945d187c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17457', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e3f643171d5945d187c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e3f643171d5945d187c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17457');
UPDATE "CartItem" SET "productId" = 'an_17457' WHERE "productId" = 'p_e3f643171d5945d187c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17457' AND a."id" = 'p_e3f643171d5945d187c0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0');
DELETE FROM "Product" WHERE "id" = 'p_e3f643171d5945d187c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e3f643171d5945d187c0');

-- [inst, owner] Aloe vera 0,5 l → Aloe Vera, Алое бўлаклари билан, ПЭТ бутилка 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_bac1c22c8f3b45609e96', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bac1c22c8f3b45609e96' AND b."id" = 'zl_11263'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_bac1c22c8f3b45609e96') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_bac1c22c8f3b45609e96' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_11263' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_bac1c22c8f3b45609e96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96');
DELETE FROM "Price" WHERE "productId" = 'p_bac1c22c8f3b45609e96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11263', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bac1c22c8f3b45609e96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bac1c22c8f3b45609e96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11263');
UPDATE "CartItem" SET "productId" = 'zl_11263' WHERE "productId" = 'p_bac1c22c8f3b45609e96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11263' AND a."id" = 'p_bac1c22c8f3b45609e96' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96');
DELETE FROM "Product" WHERE "id" = 'p_bac1c22c8f3b45609e96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_bac1c22c8f3b45609e96');

-- [inst, owner] Azelit antijir kozon 600 ml → Grass Azelit gold антижир 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_ff87cfb0aad142108ead', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ff87cfb0aad142108ead' AND b."id" = 'zl_20857'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_ff87cfb0aad142108ead') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_ff87cfb0aad142108ead' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_20857' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_ff87cfb0aad142108ead' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead');
DELETE FROM "Price" WHERE "productId" = 'p_ff87cfb0aad142108ead' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20857', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ff87cfb0aad142108ead' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ff87cfb0aad142108ead' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20857');
UPDATE "CartItem" SET "productId" = 'zl_20857' WHERE "productId" = 'p_ff87cfb0aad142108ead' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20857' AND a."id" = 'p_ff87cfb0aad142108ead' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead');
DELETE FROM "Product" WHERE "id" = 'p_ff87cfb0aad142108ead' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_ff87cfb0aad142108ead');

-- [inst, owner] Azelit antijir plita 600 ml → Grass Azelit gold антижир 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f9ca1b94d5b14bd6bab6', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f9ca1b94d5b14bd6bab6' AND b."id" = 'zl_20857'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_f9ca1b94d5b14bd6bab6') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_f9ca1b94d5b14bd6bab6' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_20857' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_f9ca1b94d5b14bd6bab6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6');
DELETE FROM "Price" WHERE "productId" = 'p_f9ca1b94d5b14bd6bab6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20857', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f9ca1b94d5b14bd6bab6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f9ca1b94d5b14bd6bab6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20857');
UPDATE "CartItem" SET "productId" = 'zl_20857' WHERE "productId" = 'p_f9ca1b94d5b14bd6bab6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20857' AND a."id" = 'p_f9ca1b94d5b14bd6bab6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6');
DELETE FROM "Product" WHERE "id" = 'p_f9ca1b94d5b14bd6bab6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f9ca1b94d5b14bd6bab6');

-- [inst, owner] Biskolate mood 125 g → Pechenye Biscolata Mood Orman Meyveli 125 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_d35f54e893e04f569d17', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d35f54e893e04f569d17' AND b."id" = 'zl_20559'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_d35f54e893e04f569d17') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_d35f54e893e04f569d17' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_20559' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_d35f54e893e04f569d17' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17');
DELETE FROM "Price" WHERE "productId" = 'p_d35f54e893e04f569d17' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20559', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d35f54e893e04f569d17' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d35f54e893e04f569d17' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20559');
UPDATE "CartItem" SET "productId" = 'zl_20559' WHERE "productId" = 'p_d35f54e893e04f569d17' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20559' AND a."id" = 'p_d35f54e893e04f569d17' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17');
DELETE FROM "Product" WHERE "id" = 'p_d35f54e893e04f569d17' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_d35f54e893e04f569d17');

-- [inst, checked] Chortoq primum 05 → Chortoq, Premium шиша бутилка 0.5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_2325e54212a04ef2a356', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2325e54212a04ef2a356' AND b."id" = 'zn_r1914'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_2325e54212a04ef2a356') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_2325e54212a04ef2a356' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zn_r1914' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_2325e54212a04ef2a356' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356');
DELETE FROM "Price" WHERE "productId" = 'p_2325e54212a04ef2a356' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1914', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2325e54212a04ef2a356' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2325e54212a04ef2a356' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1914');
UPDATE "CartItem" SET "productId" = 'zn_r1914' WHERE "productId" = 'p_2325e54212a04ef2a356' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1914' AND a."id" = 'p_2325e54212a04ef2a356' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356');
DELETE FROM "Product" WHERE "id" = 'p_2325e54212a04ef2a356' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_2325e54212a04ef2a356');

-- [inst, checked] Choy bayji 100 tali → Чай зелен Байжэ финест, 100 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_3552a1803a8f4eaebfc6', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3552a1803a8f4eaebfc6' AND b."id" = 'zn_r6653'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_3552a1803a8f4eaebfc6') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_3552a1803a8f4eaebfc6' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zn_r6653' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_3552a1803a8f4eaebfc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6');
DELETE FROM "Price" WHERE "productId" = 'p_3552a1803a8f4eaebfc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6653', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3552a1803a8f4eaebfc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3552a1803a8f4eaebfc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6653');
UPDATE "CartItem" SET "productId" = 'zn_r6653' WHERE "productId" = 'p_3552a1803a8f4eaebfc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6653' AND a."id" = 'p_3552a1803a8f4eaebfc6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6');
DELETE FROM "Product" WHERE "id" = 'p_3552a1803a8f4eaebfc6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_3552a1803a8f4eaebfc6');

-- [inst, checked] Golden tea → Golden choy 110 №9371, 1000 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_9ec18b4c87034c8a8edd', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9ec18b4c87034c8a8edd' AND b."id" = 'an_21790'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_9ec18b4c87034c8a8edd') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_9ec18b4c87034c8a8edd' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'an_21790' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_9ec18b4c87034c8a8edd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd');
DELETE FROM "Price" WHERE "productId" = 'p_9ec18b4c87034c8a8edd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21790', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9ec18b4c87034c8a8edd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9ec18b4c87034c8a8edd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21790');
UPDATE "CartItem" SET "productId" = 'an_21790' WHERE "productId" = 'p_9ec18b4c87034c8a8edd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21790' AND a."id" = 'p_9ec18b4c87034c8a8edd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd');
DELETE FROM "Product" WHERE "id" = 'p_9ec18b4c87034c8a8edd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_9ec18b4c87034c8a8edd');

-- [inst, checked] Huggies Pampers 4 → Huggies classic "4"
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_e80249e45ae745efa6c7', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e80249e45ae745efa6c7' AND b."id" = 'zl_12559'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_e80249e45ae745efa6c7') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_e80249e45ae745efa6c7' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_12559' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_e80249e45ae745efa6c7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7');
DELETE FROM "Price" WHERE "productId" = 'p_e80249e45ae745efa6c7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12559', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e80249e45ae745efa6c7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e80249e45ae745efa6c7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12559');
UPDATE "CartItem" SET "productId" = 'zl_12559' WHERE "productId" = 'p_e80249e45ae745efa6c7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12559' AND a."id" = 'p_e80249e45ae745efa6c7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7');
DELETE FROM "Product" WHERE "id" = 'p_e80249e45ae745efa6c7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_e80249e45ae745efa6c7');

-- [inst, checked] Koka Cola zero 330 ml → Coca-Cola Zero 0,33 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_57e7f37cdf8c4a5ea318', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_57e7f37cdf8c4a5ea318' AND b."id" = 'zl_20768'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_57e7f37cdf8c4a5ea318') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_57e7f37cdf8c4a5ea318' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_20768' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_57e7f37cdf8c4a5ea318' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318');
DELETE FROM "Price" WHERE "productId" = 'p_57e7f37cdf8c4a5ea318' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20768', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_57e7f37cdf8c4a5ea318' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_57e7f37cdf8c4a5ea318' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20768');
UPDATE "CartItem" SET "productId" = 'zl_20768' WHERE "productId" = 'p_57e7f37cdf8c4a5ea318' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20768' AND a."id" = 'p_57e7f37cdf8c4a5ea318' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318');
DELETE FROM "Product" WHERE "id" = 'p_57e7f37cdf8c4a5ea318' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_57e7f37cdf8c4a5ea318');

-- [inst, checked] Saqich stix → Стикс jevackA
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_a4fadb555e094955a1c0', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a4fadb555e094955a1c0' AND b."id" = 'zn_r537'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_a4fadb555e094955a1c0') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_a4fadb555e094955a1c0' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zn_r537' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_a4fadb555e094955a1c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0');
DELETE FROM "Price" WHERE "productId" = 'p_a4fadb555e094955a1c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r537', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a4fadb555e094955a1c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a4fadb555e094955a1c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r537');
UPDATE "CartItem" SET "productId" = 'zn_r537' WHERE "productId" = 'p_a4fadb555e094955a1c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r537' AND a."id" = 'p_a4fadb555e094955a1c0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0');
DELETE FROM "Product" WHERE "id" = 'p_a4fadb555e094955a1c0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_a4fadb555e094955a1c0');

-- [inst, checked] Shchedroye leto leto 500 g → Щедрое лето, қаймоқли таъм 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_11182557e8c44efda627', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_11182557e8c44efda627' AND b."id" = 'zl_14654'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_11182557e8c44efda627') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_11182557e8c44efda627' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_14654' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_11182557e8c44efda627' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627');
DELETE FROM "Price" WHERE "productId" = 'p_11182557e8c44efda627' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14654', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_11182557e8c44efda627' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_11182557e8c44efda627' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14654');
UPDATE "CartItem" SET "productId" = 'zl_14654' WHERE "productId" = 'p_11182557e8c44efda627' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14654' AND a."id" = 'p_11182557e8c44efda627' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627');
DELETE FROM "Product" WHERE "id" = 'p_11182557e8c44efda627' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_11182557e8c44efda627');

-- [inst, checked] Skittles 95 g → Драже Skittles Кисло микс 95 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv5_p_f1f1dd08039b42f3a2a9', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f1f1dd08039b42f3a2a9' AND b."id" = 'zl_21934'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_f1f1dd08039b42f3a2a9') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_f1f1dd08039b42f3a2a9' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_21934' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_f1f1dd08039b42f3a2a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9');
DELETE FROM "Price" WHERE "productId" = 'p_f1f1dd08039b42f3a2a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21934', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f1f1dd08039b42f3a2a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f1f1dd08039b42f3a2a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21934');
UPDATE "CartItem" SET "productId" = 'zl_21934' WHERE "productId" = 'p_f1f1dd08039b42f3a2a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21934' AND a."id" = 'p_f1f1dd08039b42f3a2a9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9');
DELETE FROM "Product" WHERE "id" = 'p_f1f1dd08039b42f3a2a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv5_p_f1f1dd08039b42f3a2a9');
