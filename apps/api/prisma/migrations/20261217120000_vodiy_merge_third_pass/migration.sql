-- Vodiy Market, third pass (17 Dec 2026).
-- The owner's own marks for the last 19 pairs on the Vodiy duplicates review page:
-- 14 "same" are merged here, 4 "different" and 1 left unanswered stay separate.
-- Cross-store: Vodiy's price moves to the existing card with its price history; the
-- Vodiy-only card is kept in ProductMerge (reason 'detail') and can be split back.
-- In-store: Vodiy listed one toothbrush twice; the second card's price and history are
-- saved in ProductMerge (reason 'instore') and removed.

-- Cross-store pairs: 13 (all marked by the owner)

-- Tozalagich Dubay → Dubai Asvajitel (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_28d119cf8c3a465d94ce', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_28d119cf8c3a465d94ce' AND b."id" = 'an_18100'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_28d119cf8c3a465d94ce' AND y."productId" = 'an_18100') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18100' WHERE "productId" = 'p_28d119cf8c3a465d94ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce');
UPDATE "PriceHistory" SET "productId" = 'an_18100' WHERE "productId" = 'p_28d119cf8c3a465d94ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18100', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_28d119cf8c3a465d94ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_28d119cf8c3a465d94ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18100');
UPDATE "CartItem" SET "productId" = 'an_18100' WHERE "productId" = 'p_28d119cf8c3a465d94ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18100' AND a."id" = 'p_28d119cf8c3a465d94ce' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce');
DELETE FROM "Product" WHERE "id" = 'p_28d119cf8c3a465d94ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_28d119cf8c3a465d94ce');

-- Pepsi 1.7 L → Pepsi max (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_9f9a6ad6d2ff43c486ce', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9f9a6ad6d2ff43c486ce' AND b."id" = 'zl_18200'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9f9a6ad6d2ff43c486ce' AND y."productId" = 'zl_18200') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18200' WHERE "productId" = 'p_9f9a6ad6d2ff43c486ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce');
UPDATE "PriceHistory" SET "productId" = 'zl_18200' WHERE "productId" = 'p_9f9a6ad6d2ff43c486ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18200', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9f9a6ad6d2ff43c486ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9f9a6ad6d2ff43c486ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18200');
UPDATE "CartItem" SET "productId" = 'zl_18200' WHERE "productId" = 'p_9f9a6ad6d2ff43c486ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18200' AND a."id" = 'p_9f9a6ad6d2ff43c486ce' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce');
DELETE FROM "Product" WHERE "id" = 'p_9f9a6ad6d2ff43c486ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_9f9a6ad6d2ff43c486ce');

-- Mif 1 kg → MIF BREF (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_573e0e943cb1421f9825', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_573e0e943cb1421f9825' AND b."id" = 'an_21764'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_573e0e943cb1421f9825' AND y."productId" = 'an_21764') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21764' WHERE "productId" = 'p_573e0e943cb1421f9825' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825');
UPDATE "PriceHistory" SET "productId" = 'an_21764' WHERE "productId" = 'p_573e0e943cb1421f9825' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21764', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_573e0e943cb1421f9825' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_573e0e943cb1421f9825' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21764');
UPDATE "CartItem" SET "productId" = 'an_21764' WHERE "productId" = 'p_573e0e943cb1421f9825' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21764' AND a."id" = 'p_573e0e943cb1421f9825' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825');
DELETE FROM "Product" WHERE "id" = 'p_573e0e943cb1421f9825' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_573e0e943cb1421f9825');

-- Sirop → The Syrup, Банан, ПЭТ бутилка 1 л (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_d04e913b778d4c1bab55', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d04e913b778d4c1bab55' AND b."id" = 'bs_10343'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d04e913b778d4c1bab55' AND y."productId" = 'bs_10343') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10343' WHERE "productId" = 'p_d04e913b778d4c1bab55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55');
UPDATE "PriceHistory" SET "productId" = 'bs_10343' WHERE "productId" = 'p_d04e913b778d4c1bab55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10343', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d04e913b778d4c1bab55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d04e913b778d4c1bab55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10343');
UPDATE "CartItem" SET "productId" = 'bs_10343' WHERE "productId" = 'p_d04e913b778d4c1bab55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10343' AND a."id" = 'p_d04e913b778d4c1bab55' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55');
DELETE FROM "Product" WHERE "id" = 'p_d04e913b778d4c1bab55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_d04e913b778d4c1bab55');

-- Balzam → Doktor balzam (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_3b0a379fdf32458aa136', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3b0a379fdf32458aa136' AND b."id" = 'an_17785'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3b0a379fdf32458aa136' AND y."productId" = 'an_17785') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17785' WHERE "productId" = 'p_3b0a379fdf32458aa136' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136');
UPDATE "PriceHistory" SET "productId" = 'an_17785' WHERE "productId" = 'p_3b0a379fdf32458aa136' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17785', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3b0a379fdf32458aa136' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3b0a379fdf32458aa136' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17785');
UPDATE "CartItem" SET "productId" = 'an_17785' WHERE "productId" = 'p_3b0a379fdf32458aa136' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17785' AND a."id" = 'p_3b0a379fdf32458aa136' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136');
DELETE FROM "Product" WHERE "id" = 'p_3b0a379fdf32458aa136' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_3b0a379fdf32458aa136');

-- Pechenye suli s shokoladom → печенье овсяное - Полёт - шоколадное (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_ffc75c22279545dc8100', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ffc75c22279545dc8100' AND b."id" = 'zn_r1579'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ffc75c22279545dc8100' AND y."productId" = 'zn_r1579') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1579' WHERE "productId" = 'p_ffc75c22279545dc8100' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100');
UPDATE "PriceHistory" SET "productId" = 'zn_r1579' WHERE "productId" = 'p_ffc75c22279545dc8100' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1579', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ffc75c22279545dc8100' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ffc75c22279545dc8100' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1579');
UPDATE "CartItem" SET "productId" = 'zn_r1579' WHERE "productId" = 'p_ffc75c22279545dc8100' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1579' AND a."id" = 'p_ffc75c22279545dc8100' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100');
DELETE FROM "Product" WHERE "id" = 'p_ffc75c22279545dc8100' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_ffc75c22279545dc8100');

-- Qora choy → QORA CHOY YIRIK  kg (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_0b739c9e59614e52a5d3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0b739c9e59614e52a5d3' AND b."id" = 'an_11757'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0b739c9e59614e52a5d3' AND y."productId" = 'an_11757') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_11757' WHERE "productId" = 'p_0b739c9e59614e52a5d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3');
UPDATE "PriceHistory" SET "productId" = 'an_11757' WHERE "productId" = 'p_0b739c9e59614e52a5d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_11757', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0b739c9e59614e52a5d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0b739c9e59614e52a5d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_11757');
UPDATE "CartItem" SET "productId" = 'an_11757' WHERE "productId" = 'p_0b739c9e59614e52a5d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_11757' AND a."id" = 'p_0b739c9e59614e52a5d3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3');
DELETE FROM "Product" WHERE "id" = 'p_0b739c9e59614e52a5d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0b739c9e59614e52a5d3');

-- Tushonka xalol 338 g → Xalol tushonka arzon (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_fe531689d6b1434e9700', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fe531689d6b1434e9700' AND b."id" = 'zl_21123'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fe531689d6b1434e9700' AND y."productId" = 'zl_21123') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21123' WHERE "productId" = 'p_fe531689d6b1434e9700' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700');
UPDATE "PriceHistory" SET "productId" = 'zl_21123' WHERE "productId" = 'p_fe531689d6b1434e9700' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21123', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fe531689d6b1434e9700' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fe531689d6b1434e9700' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21123');
UPDATE "CartItem" SET "productId" = 'zl_21123' WHERE "productId" = 'p_fe531689d6b1434e9700' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21123' AND a."id" = 'p_fe531689d6b1434e9700' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700');
DELETE FROM "Product" WHERE "id" = 'p_fe531689d6b1434e9700' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_fe531689d6b1434e9700');

-- Milki pechenye 150 g → milky way pechenya (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_8f362baab8be4b61ab96', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8f362baab8be4b61ab96' AND b."id" = 'zn_r2885'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8f362baab8be4b61ab96' AND y."productId" = 'zn_r2885') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2885' WHERE "productId" = 'p_8f362baab8be4b61ab96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96');
UPDATE "PriceHistory" SET "productId" = 'zn_r2885' WHERE "productId" = 'p_8f362baab8be4b61ab96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2885', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8f362baab8be4b61ab96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8f362baab8be4b61ab96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2885');
UPDATE "CartItem" SET "productId" = 'zn_r2885' WHERE "productId" = 'p_8f362baab8be4b61ab96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2885' AND a."id" = 'p_8f362baab8be4b61ab96' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96');
DELETE FROM "Product" WHERE "id" = 'p_8f362baab8be4b61ab96' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_8f362baab8be4b61ab96');

-- Kisel → Кисель Груйпфрут 180 g (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_7bb0e6137b814e77a8a3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7bb0e6137b814e77a8a3' AND b."id" = 'zl_21139'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7bb0e6137b814e77a8a3' AND y."productId" = 'zl_21139') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21139' WHERE "productId" = 'p_7bb0e6137b814e77a8a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3');
UPDATE "PriceHistory" SET "productId" = 'zl_21139' WHERE "productId" = 'p_7bb0e6137b814e77a8a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21139', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7bb0e6137b814e77a8a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7bb0e6137b814e77a8a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21139');
UPDATE "CartItem" SET "productId" = 'zl_21139' WHERE "productId" = 'p_7bb0e6137b814e77a8a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21139' AND a."id" = 'p_7bb0e6137b814e77a8a3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3');
DELETE FROM "Product" WHERE "id" = 'p_7bb0e6137b814e77a8a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_7bb0e6137b814e77a8a3');

-- Chuda 8 tali → Chuda qurt (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_0588af8067214f8fa557', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0588af8067214f8fa557' AND b."id" = 'bs_20266'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0588af8067214f8fa557' AND y."productId" = 'bs_20266') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20266' WHERE "productId" = 'p_0588af8067214f8fa557' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557');
UPDATE "PriceHistory" SET "productId" = 'bs_20266' WHERE "productId" = 'p_0588af8067214f8fa557' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20266', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0588af8067214f8fa557' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0588af8067214f8fa557' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20266');
UPDATE "CartItem" SET "productId" = 'bs_20266' WHERE "productId" = 'p_0588af8067214f8fa557' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20266' AND a."id" = 'p_0588af8067214f8fa557' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557');
DELETE FROM "Product" WHERE "id" = 'p_0588af8067214f8fa557' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_0588af8067214f8fa557');

-- Selen qog'oz 8 tali → Selen Aroma Bumaga (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_992c0d3c0e0f4cecb520', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_992c0d3c0e0f4cecb520' AND b."id" = 'zl_21908'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_992c0d3c0e0f4cecb520' AND y."productId" = 'zl_21908') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21908' WHERE "productId" = 'p_992c0d3c0e0f4cecb520' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520');
UPDATE "PriceHistory" SET "productId" = 'zl_21908' WHERE "productId" = 'p_992c0d3c0e0f4cecb520' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21908', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_992c0d3c0e0f4cecb520' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_992c0d3c0e0f4cecb520' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21908');
UPDATE "CartItem" SET "productId" = 'zl_21908' WHERE "productId" = 'p_992c0d3c0e0f4cecb520' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21908' AND a."id" = 'p_992c0d3c0e0f4cecb520' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520');
DELETE FROM "Product" WHERE "id" = 'p_992c0d3c0e0f4cecb520' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_992c0d3c0e0f4cecb520');

-- Persil kapsula 27 g → Kapsula (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv3_p_c3df6615eba74ec39413', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c3df6615eba74ec39413' AND b."id" = 'zl_17339'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c3df6615eba74ec39413' AND y."productId" = 'zl_17339') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17339' WHERE "productId" = 'p_c3df6615eba74ec39413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413');
UPDATE "PriceHistory" SET "productId" = 'zl_17339' WHERE "productId" = 'p_c3df6615eba74ec39413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_17339', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c3df6615eba74ec39413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c3df6615eba74ec39413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17339');
UPDATE "CartItem" SET "productId" = 'zl_17339' WHERE "productId" = 'p_c3df6615eba74ec39413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17339' AND a."id" = 'p_c3df6615eba74ec39413' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413');
DELETE FROM "Product" WHERE "id" = 'p_c3df6615eba74ec39413' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv3_p_c3df6615eba74ec39413');

-- In-store pairs: 1 (marked by the owner)

-- Tish chutka klean → Klear tish chutka (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi3_p_65f99923dc4f4db9a248', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_65f99923dc4f4db9a248' AND b."id" = 'p_b603b19dd8bd4f91951e'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_65f99923dc4f4db9a248') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_65f99923dc4f4db9a248' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_b603b19dd8bd4f91951e' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_65f99923dc4f4db9a248' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248');
DELETE FROM "Price" WHERE "productId" = 'p_65f99923dc4f4db9a248' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_b603b19dd8bd4f91951e', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_65f99923dc4f4db9a248' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_65f99923dc4f4db9a248' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_b603b19dd8bd4f91951e');
UPDATE "CartItem" SET "productId" = 'p_b603b19dd8bd4f91951e' WHERE "productId" = 'p_65f99923dc4f4db9a248' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_b603b19dd8bd4f91951e' AND a."id" = 'p_65f99923dc4f4db9a248' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248');
DELETE FROM "Product" WHERE "id" = 'p_65f99923dc4f4db9a248' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi3_p_65f99923dc4f4db9a248');
