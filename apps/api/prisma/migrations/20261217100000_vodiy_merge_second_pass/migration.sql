-- Vodiy Market, second pass (17 Dec 2026).
-- 1) Cross-store: the owner's own "same" marks from the review page, plus pairs checked
--    by his rule (same brand, flavour and size, price close). Vodiy's price moves to the
--    existing card with its price history; the Vodiy-only card is kept in ProductMerge
--    (reason 'detail') and can be split back from admin.
-- 2) In-store: Vodiy listed the same product twice under two codes. The second card's
--    price and its own price history are saved in ProductMerge (reason 'instore') and
--    removed; the card that stays keeps Vodiy's other price and history.

-- Cross-store pairs: 279 (44 marked by the owner)

-- Dadu muzqaymoq 110 g → Dadu ice cream (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0462fbb4a8574a70851f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0462fbb4a8574a70851f' AND b."id" = 'bs_21213'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0462fbb4a8574a70851f' AND y."productId" = 'bs_21213') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21213' WHERE "productId" = 'p_0462fbb4a8574a70851f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f');
UPDATE "PriceHistory" SET "productId" = 'bs_21213' WHERE "productId" = 'p_0462fbb4a8574a70851f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21213', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0462fbb4a8574a70851f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0462fbb4a8574a70851f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21213');
UPDATE "CartItem" SET "productId" = 'bs_21213' WHERE "productId" = 'p_0462fbb4a8574a70851f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21213' AND a."id" = 'p_0462fbb4a8574a70851f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f');
DELETE FROM "Product" WHERE "id" = 'p_0462fbb4a8574a70851f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0462fbb4a8574a70851f');

-- Momik tualet qog'ozi → Bumaga "Momiq (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_07f3d536b1334d489c8e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_07f3d536b1334d489c8e' AND b."id" = 'zl_14754'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_07f3d536b1334d489c8e' AND y."productId" = 'zl_14754') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14754' WHERE "productId" = 'p_07f3d536b1334d489c8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e');
UPDATE "PriceHistory" SET "productId" = 'zl_14754' WHERE "productId" = 'p_07f3d536b1334d489c8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14754', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_07f3d536b1334d489c8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_07f3d536b1334d489c8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14754');
UPDATE "CartItem" SET "productId" = 'zl_14754' WHERE "productId" = 'p_07f3d536b1334d489c8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14754' AND a."id" = 'p_07f3d536b1334d489c8e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e');
DELETE FROM "Product" WHERE "id" = 'p_07f3d536b1334d489c8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07f3d536b1334d489c8e');

-- Xitoy sovun 248 g → Совун хитой (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0c060f69594c4fbfb633', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0c060f69594c4fbfb633' AND b."id" = 'bs_20533'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0c060f69594c4fbfb633' AND y."productId" = 'bs_20533') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20533' WHERE "productId" = 'p_0c060f69594c4fbfb633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633');
UPDATE "PriceHistory" SET "productId" = 'bs_20533' WHERE "productId" = 'p_0c060f69594c4fbfb633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20533', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0c060f69594c4fbfb633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0c060f69594c4fbfb633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20533');
UPDATE "CartItem" SET "productId" = 'bs_20533' WHERE "productId" = 'p_0c060f69594c4fbfb633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20533' AND a."id" = 'p_0c060f69594c4fbfb633' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633');
DELETE FROM "Product" WHERE "id" = 'p_0c060f69594c4fbfb633' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0c060f69594c4fbfb633');

-- Limonad Borjomi 0.33 L → лимонад БОРЖОМИ лимон 330гр (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0f4c9bbeabfb47449381', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0f4c9bbeabfb47449381' AND b."id" = 'zn_r6601'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0f4c9bbeabfb47449381' AND y."productId" = 'zn_r6601') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6601' WHERE "productId" = 'p_0f4c9bbeabfb47449381' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381');
UPDATE "PriceHistory" SET "productId" = 'zn_r6601' WHERE "productId" = 'p_0f4c9bbeabfb47449381' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6601', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0f4c9bbeabfb47449381' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0f4c9bbeabfb47449381' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6601');
UPDATE "CartItem" SET "productId" = 'zn_r6601' WHERE "productId" = 'p_0f4c9bbeabfb47449381' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6601' AND a."id" = 'p_0f4c9bbeabfb47449381' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381');
DELETE FROM "Product" WHERE "id" = 'p_0f4c9bbeabfb47449381' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0f4c9bbeabfb47449381');

-- Naturel plombir 1 kg → Naturel plombir (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1b59baa86e5244d8bc33', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1b59baa86e5244d8bc33' AND b."id" = 'bs_21071'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1b59baa86e5244d8bc33' AND y."productId" = 'bs_21071') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21071' WHERE "productId" = 'p_1b59baa86e5244d8bc33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33');
UPDATE "PriceHistory" SET "productId" = 'bs_21071' WHERE "productId" = 'p_1b59baa86e5244d8bc33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21071', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1b59baa86e5244d8bc33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1b59baa86e5244d8bc33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21071');
UPDATE "CartItem" SET "productId" = 'bs_21071' WHERE "productId" = 'p_1b59baa86e5244d8bc33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21071' AND a."id" = 'p_1b59baa86e5244d8bc33' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33');
DELETE FROM "Product" WHERE "id" = 'p_1b59baa86e5244d8bc33' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b59baa86e5244d8bc33');

-- Ko'k choy 350 g → ZELENI CHAY (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1c3feb90def249feb213', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1c3feb90def249feb213' AND b."id" = 'an_22141'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1c3feb90def249feb213' AND y."productId" = 'an_22141') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22141' WHERE "productId" = 'p_1c3feb90def249feb213' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213');
UPDATE "PriceHistory" SET "productId" = 'an_22141' WHERE "productId" = 'p_1c3feb90def249feb213' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22141', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1c3feb90def249feb213' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1c3feb90def249feb213' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22141');
UPDATE "CartItem" SET "productId" = 'an_22141' WHERE "productId" = 'p_1c3feb90def249feb213' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22141' AND a."id" = 'p_1c3feb90def249feb213' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213');
DELETE FROM "Product" WHERE "id" = 'p_1c3feb90def249feb213' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c3feb90def249feb213');

-- Mirinda 300 ml → Mirinda (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_271659cb5bae4bb880d5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_271659cb5bae4bb880d5' AND b."id" = 'bs_10475'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_271659cb5bae4bb880d5' AND y."productId" = 'bs_10475') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10475' WHERE "productId" = 'p_271659cb5bae4bb880d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5');
UPDATE "PriceHistory" SET "productId" = 'bs_10475' WHERE "productId" = 'p_271659cb5bae4bb880d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10475', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_271659cb5bae4bb880d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_271659cb5bae4bb880d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10475');
UPDATE "CartItem" SET "productId" = 'bs_10475' WHERE "productId" = 'p_271659cb5bae4bb880d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10475' AND a."id" = 'p_271659cb5bae4bb880d5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5');
DELETE FROM "Product" WHERE "id" = 'p_271659cb5bae4bb880d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_271659cb5bae4bb880d5');

-- Taroq to'plam → taroq nabor (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3056e5a3e6bb49b39ea1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3056e5a3e6bb49b39ea1' AND b."id" = 'bs_12161'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3056e5a3e6bb49b39ea1' AND y."productId" = 'bs_12161') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12161' WHERE "productId" = 'p_3056e5a3e6bb49b39ea1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1');
UPDATE "PriceHistory" SET "productId" = 'bs_12161' WHERE "productId" = 'p_3056e5a3e6bb49b39ea1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12161', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3056e5a3e6bb49b39ea1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3056e5a3e6bb49b39ea1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12161');
UPDATE "CartItem" SET "productId" = 'bs_12161' WHERE "productId" = 'p_3056e5a3e6bb49b39ea1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12161' AND a."id" = 'p_3056e5a3e6bb49b39ea1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1');
DELETE FROM "Product" WHERE "id" = 'p_3056e5a3e6bb49b39ea1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3056e5a3e6bb49b39ea1');

-- Sharq sad shisha 1 L → Восточный Сад (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_33098185324047b8b1d1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_33098185324047b8b1d1' AND b."id" = 'zn_r7399'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_33098185324047b8b1d1' AND y."productId" = 'zn_r7399') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7399' WHERE "productId" = 'p_33098185324047b8b1d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1');
UPDATE "PriceHistory" SET "productId" = 'zn_r7399' WHERE "productId" = 'p_33098185324047b8b1d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7399', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_33098185324047b8b1d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_33098185324047b8b1d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7399');
UPDATE "CartItem" SET "productId" = 'zn_r7399' WHERE "productId" = 'p_33098185324047b8b1d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7399' AND a."id" = 'p_33098185324047b8b1d1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1');
DELETE FROM "Product" WHERE "id" = 'p_33098185324047b8b1d1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_33098185324047b8b1d1');

-- Kolbasa navruz → Navruz (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_36d356c69be7443d9ad5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_36d356c69be7443d9ad5' AND b."id" = 'zl_21315'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_36d356c69be7443d9ad5' AND y."productId" = 'zl_21315') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21315' WHERE "productId" = 'p_36d356c69be7443d9ad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5');
UPDATE "PriceHistory" SET "productId" = 'zl_21315' WHERE "productId" = 'p_36d356c69be7443d9ad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21315', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_36d356c69be7443d9ad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_36d356c69be7443d9ad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21315');
UPDATE "CartItem" SET "productId" = 'zl_21315' WHERE "productId" = 'p_36d356c69be7443d9ad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21315' AND a."id" = 'p_36d356c69be7443d9ad5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5');
DELETE FROM "Product" WHERE "id" = 'p_36d356c69be7443d9ad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_36d356c69be7443d9ad5');

-- Shampun xaservey 500 ml → hasarvey shampun (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4ffbef9c961348449d16', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4ffbef9c961348449d16' AND b."id" = 'an_18337'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4ffbef9c961348449d16' AND y."productId" = 'an_18337') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18337' WHERE "productId" = 'p_4ffbef9c961348449d16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16');
UPDATE "PriceHistory" SET "productId" = 'an_18337' WHERE "productId" = 'p_4ffbef9c961348449d16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18337', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4ffbef9c961348449d16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4ffbef9c961348449d16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18337');
UPDATE "CartItem" SET "productId" = 'an_18337' WHERE "productId" = 'p_4ffbef9c961348449d16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18337' AND a."id" = 'p_4ffbef9c961348449d16' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16');
DELETE FROM "Product" WHERE "id" = 'p_4ffbef9c961348449d16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ffbef9c961348449d16');

-- Agusha pyure → Агуша пюре 80 г (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_52603c3f837d4227a985', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_52603c3f837d4227a985' AND b."id" = 'zn_r7322'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_52603c3f837d4227a985' AND y."productId" = 'zn_r7322') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7322' WHERE "productId" = 'p_52603c3f837d4227a985' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985');
UPDATE "PriceHistory" SET "productId" = 'zn_r7322' WHERE "productId" = 'p_52603c3f837d4227a985' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7322', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_52603c3f837d4227a985' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_52603c3f837d4227a985' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7322');
UPDATE "CartItem" SET "productId" = 'zn_r7322' WHERE "productId" = 'p_52603c3f837d4227a985' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7322' AND a."id" = 'p_52603c3f837d4227a985' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985');
DELETE FROM "Product" WHERE "id" = 'p_52603c3f837d4227a985' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52603c3f837d4227a985');

-- Shampun bolalar → детский шампун 400мл (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_5339a3efeb47447980d2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5339a3efeb47447980d2' AND b."id" = 'an_19717'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5339a3efeb47447980d2' AND y."productId" = 'an_19717') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19717' WHERE "productId" = 'p_5339a3efeb47447980d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2');
UPDATE "PriceHistory" SET "productId" = 'an_19717' WHERE "productId" = 'p_5339a3efeb47447980d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19717', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5339a3efeb47447980d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5339a3efeb47447980d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19717');
UPDATE "CartItem" SET "productId" = 'an_19717' WHERE "productId" = 'p_5339a3efeb47447980d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19717' AND a."id" = 'p_5339a3efeb47447980d2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2');
DELETE FROM "Product" WHERE "id" = 'p_5339a3efeb47447980d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5339a3efeb47447980d2');

-- Yog' 1 L → Yog' 1ltr (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_55493541d49848e19660', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_55493541d49848e19660' AND b."id" = 'bs_21279'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_55493541d49848e19660' AND y."productId" = 'bs_21279') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21279' WHERE "productId" = 'p_55493541d49848e19660' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660');
UPDATE "PriceHistory" SET "productId" = 'bs_21279' WHERE "productId" = 'p_55493541d49848e19660' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21279', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_55493541d49848e19660' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_55493541d49848e19660' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21279');
UPDATE "CartItem" SET "productId" = 'bs_21279' WHERE "productId" = 'p_55493541d49848e19660' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21279' AND a."id" = 'p_55493541d49848e19660' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660');
DELETE FROM "Product" WHERE "id" = 'p_55493541d49848e19660' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55493541d49848e19660');

-- Kolbasa dlya nonushta Sherin → Sherin Dilazaftiri (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_610cb803f1bf4baf8999', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_610cb803f1bf4baf8999' AND b."id" = 'zl_21270'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_610cb803f1bf4baf8999' AND y."productId" = 'zl_21270') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21270' WHERE "productId" = 'p_610cb803f1bf4baf8999' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999');
UPDATE "PriceHistory" SET "productId" = 'zl_21270' WHERE "productId" = 'p_610cb803f1bf4baf8999' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21270', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_610cb803f1bf4baf8999' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_610cb803f1bf4baf8999' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21270');
UPDATE "CartItem" SET "productId" = 'zl_21270' WHERE "productId" = 'p_610cb803f1bf4baf8999' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21270' AND a."id" = 'p_610cb803f1bf4baf8999' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999');
DELETE FROM "Product" WHERE "id" = 'p_610cb803f1bf4baf8999' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_610cb803f1bf4baf8999');

-- Kolbasa Lazzat → Lazzat (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_70c0077fda6c4abda4df', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_70c0077fda6c4abda4df' AND b."id" = 'zl_14371'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_70c0077fda6c4abda4df' AND y."productId" = 'zl_14371') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14371' WHERE "productId" = 'p_70c0077fda6c4abda4df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df');
UPDATE "PriceHistory" SET "productId" = 'zl_14371' WHERE "productId" = 'p_70c0077fda6c4abda4df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14371', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_70c0077fda6c4abda4df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_70c0077fda6c4abda4df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14371');
UPDATE "CartItem" SET "productId" = 'zl_14371' WHERE "productId" = 'p_70c0077fda6c4abda4df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14371' AND a."id" = 'p_70c0077fda6c4abda4df' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df');
DELETE FROM "Product" WHERE "id" = 'p_70c0077fda6c4abda4df' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_70c0077fda6c4abda4df');

-- Totli semichka → Totli Semichka 300 g (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_797497f2a52c42fea474', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_797497f2a52c42fea474' AND b."id" = 'zl_22947'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_797497f2a52c42fea474' AND y."productId" = 'zl_22947') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22947' WHERE "productId" = 'p_797497f2a52c42fea474' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474');
UPDATE "PriceHistory" SET "productId" = 'zl_22947' WHERE "productId" = 'p_797497f2a52c42fea474' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22947', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_797497f2a52c42fea474' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_797497f2a52c42fea474' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22947');
UPDATE "CartItem" SET "productId" = 'zl_22947' WHERE "productId" = 'p_797497f2a52c42fea474' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22947' AND a."id" = 'p_797497f2a52c42fea474' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474');
DELETE FROM "Product" WHERE "id" = 'p_797497f2a52c42fea474' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_797497f2a52c42fea474');

-- Grizli 50 g → Grizzly (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7aa5a0f5010146289c7d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7aa5a0f5010146289c7d' AND b."id" = 'zl_22330'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7aa5a0f5010146289c7d' AND y."productId" = 'zl_22330') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22330' WHERE "productId" = 'p_7aa5a0f5010146289c7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d');
UPDATE "PriceHistory" SET "productId" = 'zl_22330' WHERE "productId" = 'p_7aa5a0f5010146289c7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22330', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7aa5a0f5010146289c7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7aa5a0f5010146289c7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22330');
UPDATE "CartItem" SET "productId" = 'zl_22330' WHERE "productId" = 'p_7aa5a0f5010146289c7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22330' AND a."id" = 'p_7aa5a0f5010146289c7d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d');
DELETE FROM "Product" WHERE "id" = 'p_7aa5a0f5010146289c7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7aa5a0f5010146289c7d');

-- Bo'tqa fruto nyanya 200 g → FRUTO NYANYA KASHA 200GR (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7f0fa58fe72545bb98f8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7f0fa58fe72545bb98f8' AND b."id" = 'an_18341'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7f0fa58fe72545bb98f8' AND y."productId" = 'an_18341') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18341' WHERE "productId" = 'p_7f0fa58fe72545bb98f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8');
UPDATE "PriceHistory" SET "productId" = 'an_18341' WHERE "productId" = 'p_7f0fa58fe72545bb98f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18341', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7f0fa58fe72545bb98f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7f0fa58fe72545bb98f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18341');
UPDATE "CartItem" SET "productId" = 'an_18341' WHERE "productId" = 'p_7f0fa58fe72545bb98f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18341' AND a."id" = 'p_7f0fa58fe72545bb98f8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8');
DELETE FROM "Product" WHERE "id" = 'p_7f0fa58fe72545bb98f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7f0fa58fe72545bb98f8');

-- Hochland pishloq 140 g → Hochland chiz (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8633db4482634e828113', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8633db4482634e828113' AND b."id" = 'an_21532'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8633db4482634e828113' AND y."productId" = 'an_21532') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21532' WHERE "productId" = 'p_8633db4482634e828113' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113');
UPDATE "PriceHistory" SET "productId" = 'an_21532' WHERE "productId" = 'p_8633db4482634e828113' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21532', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8633db4482634e828113' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8633db4482634e828113' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21532');
UPDATE "CartItem" SET "productId" = 'an_21532' WHERE "productId" = 'p_8633db4482634e828113' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21532' AND a."id" = 'p_8633db4482634e828113' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113');
DELETE FROM "Product" WHERE "id" = 'p_8633db4482634e828113' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8633db4482634e828113');

-- Dubay shokolad xurmoli 500 g → Xurmo shokolad dubai kg (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8898551aab5f4c0ba24d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8898551aab5f4c0ba24d' AND b."id" = 'an_16213'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8898551aab5f4c0ba24d' AND y."productId" = 'an_16213') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16213' WHERE "productId" = 'p_8898551aab5f4c0ba24d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d');
UPDATE "PriceHistory" SET "productId" = 'an_16213' WHERE "productId" = 'p_8898551aab5f4c0ba24d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16213', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8898551aab5f4c0ba24d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8898551aab5f4c0ba24d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16213');
UPDATE "CartItem" SET "productId" = 'an_16213' WHERE "productId" = 'p_8898551aab5f4c0ba24d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16213' AND a."id" = 'p_8898551aab5f4c0ba24d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d');
DELETE FROM "Product" WHERE "id" = 'p_8898551aab5f4c0ba24d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8898551aab5f4c0ba24d');

-- Kompot 3 L → Kampot 3 L (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9f437b79f40c4a759a49', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9f437b79f40c4a759a49' AND b."id" = 'zl_22914'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9f437b79f40c4a759a49' AND y."productId" = 'zl_22914') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22914' WHERE "productId" = 'p_9f437b79f40c4a759a49' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49');
UPDATE "PriceHistory" SET "productId" = 'zl_22914' WHERE "productId" = 'p_9f437b79f40c4a759a49' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22914', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9f437b79f40c4a759a49' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9f437b79f40c4a759a49' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22914');
UPDATE "CartItem" SET "productId" = 'zl_22914' WHERE "productId" = 'p_9f437b79f40c4a759a49' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22914' AND a."id" = 'p_9f437b79f40c4a759a49' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49');
DELETE FROM "Product" WHERE "id" = 'p_9f437b79f40c4a759a49' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f437b79f40c4a759a49');

-- Doktor shampun → Доктор шампунь 2100мл (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a65f96ec692b46eab708', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a65f96ec692b46eab708' AND b."id" = 'an_21627'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a65f96ec692b46eab708' AND y."productId" = 'an_21627') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21627' WHERE "productId" = 'p_a65f96ec692b46eab708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708');
UPDATE "PriceHistory" SET "productId" = 'an_21627' WHERE "productId" = 'p_a65f96ec692b46eab708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21627', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a65f96ec692b46eab708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a65f96ec692b46eab708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21627');
UPDATE "CartItem" SET "productId" = 'an_21627' WHERE "productId" = 'p_a65f96ec692b46eab708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21627' AND a."id" = 'p_a65f96ec692b46eab708' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708');
DELETE FROM "Product" WHERE "id" = 'p_a65f96ec692b46eab708' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a65f96ec692b46eab708');

-- Baget 75 g → Baget (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a8008667e53d456eb215', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a8008667e53d456eb215' AND b."id" = 'zn_r5052'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a8008667e53d456eb215' AND y."productId" = 'zn_r5052') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5052' WHERE "productId" = 'p_a8008667e53d456eb215' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215');
UPDATE "PriceHistory" SET "productId" = 'zn_r5052' WHERE "productId" = 'p_a8008667e53d456eb215' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5052', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a8008667e53d456eb215' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a8008667e53d456eb215' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5052');
UPDATE "CartItem" SET "productId" = 'zn_r5052' WHERE "productId" = 'p_a8008667e53d456eb215' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5052' AND a."id" = 'p_a8008667e53d456eb215' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215');
DELETE FROM "Product" WHERE "id" = 'p_a8008667e53d456eb215' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8008667e53d456eb215');

-- Ferrero rocher → ferrero rocher 4ta (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a8badffdd715496f816e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a8badffdd715496f816e' AND b."id" = 'an_17689'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a8badffdd715496f816e' AND y."productId" = 'an_17689') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17689' WHERE "productId" = 'p_a8badffdd715496f816e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e');
UPDATE "PriceHistory" SET "productId" = 'an_17689' WHERE "productId" = 'p_a8badffdd715496f816e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17689', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a8badffdd715496f816e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a8badffdd715496f816e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17689');
UPDATE "CartItem" SET "productId" = 'an_17689' WHERE "productId" = 'p_a8badffdd715496f816e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17689' AND a."id" = 'p_a8badffdd715496f816e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e');
DELETE FROM "Product" WHERE "id" = 'p_a8badffdd715496f816e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8badffdd715496f816e');

-- Sok nash sad 1 L → Nash sad sok (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_ac0f3dabd5264d2d9c48', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ac0f3dabd5264d2d9c48' AND b."id" = 'an_14559'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ac0f3dabd5264d2d9c48' AND y."productId" = 'an_14559') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14559' WHERE "productId" = 'p_ac0f3dabd5264d2d9c48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48');
UPDATE "PriceHistory" SET "productId" = 'an_14559' WHERE "productId" = 'p_ac0f3dabd5264d2d9c48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14559', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ac0f3dabd5264d2d9c48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ac0f3dabd5264d2d9c48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14559');
UPDATE "CartItem" SET "productId" = 'an_14559' WHERE "productId" = 'p_ac0f3dabd5264d2d9c48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14559' AND a."id" = 'p_ac0f3dabd5264d2d9c48' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48');
DELETE FROM "Product" WHERE "id" = 'p_ac0f3dabd5264d2d9c48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ac0f3dabd5264d2d9c48');

-- Bavi kapsula → Bavi kapsula 2x (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b284cf2710454a5d90b6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b284cf2710454a5d90b6' AND b."id" = 'zl_22290'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b284cf2710454a5d90b6' AND y."productId" = 'zl_22290') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22290' WHERE "productId" = 'p_b284cf2710454a5d90b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6');
UPDATE "PriceHistory" SET "productId" = 'zl_22290' WHERE "productId" = 'p_b284cf2710454a5d90b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22290', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b284cf2710454a5d90b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b284cf2710454a5d90b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22290');
UPDATE "CartItem" SET "productId" = 'zl_22290' WHERE "productId" = 'p_b284cf2710454a5d90b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22290' AND a."id" = 'p_b284cf2710454a5d90b6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6');
DELETE FROM "Product" WHERE "id" = 'p_b284cf2710454a5d90b6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b284cf2710454a5d90b6');

-- Palmolive 220 g → palmolive (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b852398be58d4820bf71', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b852398be58d4820bf71' AND b."id" = 'an_16245'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b852398be58d4820bf71' AND y."productId" = 'an_16245') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16245' WHERE "productId" = 'p_b852398be58d4820bf71' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71');
UPDATE "PriceHistory" SET "productId" = 'an_16245' WHERE "productId" = 'p_b852398be58d4820bf71' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16245', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b852398be58d4820bf71' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b852398be58d4820bf71' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16245');
UPDATE "CartItem" SET "productId" = 'an_16245' WHERE "productId" = 'p_b852398be58d4820bf71' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16245' AND a."id" = 'p_b852398be58d4820bf71' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71');
DELETE FROM "Product" WHERE "id" = 'p_b852398be58d4820bf71' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b852398be58d4820bf71');

-- Kolbasa doktorskaya salom → Doktor salom (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b98c70e836c2400ea84e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b98c70e836c2400ea84e' AND b."id" = 'zl_21462'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b98c70e836c2400ea84e' AND y."productId" = 'zl_21462') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21462' WHERE "productId" = 'p_b98c70e836c2400ea84e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e');
UPDATE "PriceHistory" SET "productId" = 'zl_21462' WHERE "productId" = 'p_b98c70e836c2400ea84e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21462', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b98c70e836c2400ea84e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b98c70e836c2400ea84e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21462');
UPDATE "CartItem" SET "productId" = 'zl_21462' WHERE "productId" = 'p_b98c70e836c2400ea84e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21462' AND a."id" = 'p_b98c70e836c2400ea84e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e');
DELETE FROM "Product" WHERE "id" = 'p_b98c70e836c2400ea84e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b98c70e836c2400ea84e');

-- Bonduelle → Bonduelle, 400 g (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bb8733c8f1874a51bfde', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bb8733c8f1874a51bfde' AND b."id" = 'zl_10573'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bb8733c8f1874a51bfde' AND y."productId" = 'zl_10573') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10573' WHERE "productId" = 'p_bb8733c8f1874a51bfde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde');
UPDATE "PriceHistory" SET "productId" = 'zl_10573' WHERE "productId" = 'p_bb8733c8f1874a51bfde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10573', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bb8733c8f1874a51bfde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bb8733c8f1874a51bfde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10573');
UPDATE "CartItem" SET "productId" = 'zl_10573' WHERE "productId" = 'p_bb8733c8f1874a51bfde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10573' AND a."id" = 'p_bb8733c8f1874a51bfde' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde');
DELETE FROM "Product" WHERE "id" = 'p_bb8733c8f1874a51bfde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb8733c8f1874a51bfde');

-- Lagman → lag'mon 400gr (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bdb71ef1844f44c5b668', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bdb71ef1844f44c5b668' AND b."id" = 'zn_r1734'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bdb71ef1844f44c5b668' AND y."productId" = 'zn_r1734') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1734' WHERE "productId" = 'p_bdb71ef1844f44c5b668' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668');
UPDATE "PriceHistory" SET "productId" = 'zn_r1734' WHERE "productId" = 'p_bdb71ef1844f44c5b668' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1734', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bdb71ef1844f44c5b668' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bdb71ef1844f44c5b668' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1734');
UPDATE "CartItem" SET "productId" = 'zn_r1734' WHERE "productId" = 'p_bdb71ef1844f44c5b668' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1734' AND a."id" = 'p_bdb71ef1844f44c5b668' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668');
DELETE FROM "Product" WHERE "id" = 'p_bdb71ef1844f44c5b668' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bdb71ef1844f44c5b668');

-- Shampun Fructis → Fructis shampun 980 ml (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bebd530d12704f47ab08', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bebd530d12704f47ab08' AND b."id" = 'zl_22949'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bebd530d12704f47ab08' AND y."productId" = 'zl_22949') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22949' WHERE "productId" = 'p_bebd530d12704f47ab08' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08');
UPDATE "PriceHistory" SET "productId" = 'zl_22949' WHERE "productId" = 'p_bebd530d12704f47ab08' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22949', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bebd530d12704f47ab08' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bebd530d12704f47ab08' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22949');
UPDATE "CartItem" SET "productId" = 'zl_22949' WHERE "productId" = 'p_bebd530d12704f47ab08' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22949' AND a."id" = 'p_bebd530d12704f47ab08' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08');
DELETE FROM "Product" WHERE "id" = 'p_bebd530d12704f47ab08' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bebd530d12704f47ab08');

-- Yog' 2 L → Yog 2l (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_cbc1a0de2abc417c8f10', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_cbc1a0de2abc417c8f10' AND b."id" = 'an_18197'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_cbc1a0de2abc417c8f10' AND y."productId" = 'an_18197') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18197' WHERE "productId" = 'p_cbc1a0de2abc417c8f10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10');
UPDATE "PriceHistory" SET "productId" = 'an_18197' WHERE "productId" = 'p_cbc1a0de2abc417c8f10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18197', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_cbc1a0de2abc417c8f10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_cbc1a0de2abc417c8f10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18197');
UPDATE "CartItem" SET "productId" = 'an_18197' WHERE "productId" = 'p_cbc1a0de2abc417c8f10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18197' AND a."id" = 'p_cbc1a0de2abc417c8f10' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10');
DELETE FROM "Product" WHERE "id" = 'p_cbc1a0de2abc417c8f10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cbc1a0de2abc417c8f10');

-- Vafli plombir kg → Вафельный пломбир  900г (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_cd3f8a52bbf049dd90aa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_cd3f8a52bbf049dd90aa' AND b."id" = 'zn_r2576'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_cd3f8a52bbf049dd90aa' AND y."productId" = 'zn_r2576') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2576' WHERE "productId" = 'p_cd3f8a52bbf049dd90aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa');
UPDATE "PriceHistory" SET "productId" = 'zn_r2576' WHERE "productId" = 'p_cd3f8a52bbf049dd90aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2576', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_cd3f8a52bbf049dd90aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_cd3f8a52bbf049dd90aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2576');
UPDATE "CartItem" SET "productId" = 'zn_r2576' WHERE "productId" = 'p_cd3f8a52bbf049dd90aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2576' AND a."id" = 'p_cd3f8a52bbf049dd90aa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa');
DELETE FROM "Product" WHERE "id" = 'p_cd3f8a52bbf049dd90aa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cd3f8a52bbf049dd90aa');

-- Lapsha bigbon 85 g → Big bon 85 gr (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d2f19883da334f6da12a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d2f19883da334f6da12a' AND b."id" = 'zn_r2388'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d2f19883da334f6da12a' AND y."productId" = 'zn_r2388') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2388' WHERE "productId" = 'p_d2f19883da334f6da12a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a');
UPDATE "PriceHistory" SET "productId" = 'zn_r2388' WHERE "productId" = 'p_d2f19883da334f6da12a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2388', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d2f19883da334f6da12a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d2f19883da334f6da12a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2388');
UPDATE "CartItem" SET "productId" = 'zn_r2388' WHERE "productId" = 'p_d2f19883da334f6da12a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2388' AND a."id" = 'p_d2f19883da334f6da12a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a');
DELETE FROM "Product" WHERE "id" = 'p_d2f19883da334f6da12a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d2f19883da334f6da12a');

-- Paxta yog'i urug'i 4.2 L → пахта ёги семеное 4,2лт (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d366e93fcdf2425a9c09', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d366e93fcdf2425a9c09' AND b."id" = 'bs_21280'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d366e93fcdf2425a9c09' AND y."productId" = 'bs_21280') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21280' WHERE "productId" = 'p_d366e93fcdf2425a9c09' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09');
UPDATE "PriceHistory" SET "productId" = 'bs_21280' WHERE "productId" = 'p_d366e93fcdf2425a9c09' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21280', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d366e93fcdf2425a9c09' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d366e93fcdf2425a9c09' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21280');
UPDATE "CartItem" SET "productId" = 'bs_21280' WHERE "productId" = 'p_d366e93fcdf2425a9c09' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21280' AND a."id" = 'p_d366e93fcdf2425a9c09' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09');
DELETE FROM "Product" WHERE "id" = 'p_d366e93fcdf2425a9c09' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d366e93fcdf2425a9c09');

-- Pishloqli tayoqchalar → Sirniy palochka kg (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_db23299339c844829b40', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_db23299339c844829b40' AND b."id" = 'zl_15092'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_db23299339c844829b40' AND y."productId" = 'zl_15092') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15092' WHERE "productId" = 'p_db23299339c844829b40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40');
UPDATE "PriceHistory" SET "productId" = 'zl_15092' WHERE "productId" = 'p_db23299339c844829b40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_15092', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_db23299339c844829b40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_db23299339c844829b40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15092');
UPDATE "CartItem" SET "productId" = 'zl_15092' WHERE "productId" = 'p_db23299339c844829b40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15092' AND a."id" = 'p_db23299339c844829b40' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40');
DELETE FROM "Product" WHERE "id" = 'p_db23299339c844829b40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_db23299339c844829b40');

-- Kulupnayli vafli panda → PANDA qulipnaylik vafli 2kg (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_dc7a6ed98cf24b1a8151', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dc7a6ed98cf24b1a8151' AND b."id" = 'an_16007'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dc7a6ed98cf24b1a8151' AND y."productId" = 'an_16007') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16007' WHERE "productId" = 'p_dc7a6ed98cf24b1a8151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151');
UPDATE "PriceHistory" SET "productId" = 'an_16007' WHERE "productId" = 'p_dc7a6ed98cf24b1a8151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16007', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dc7a6ed98cf24b1a8151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dc7a6ed98cf24b1a8151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16007');
UPDATE "CartItem" SET "productId" = 'an_16007' WHERE "productId" = 'p_dc7a6ed98cf24b1a8151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16007' AND a."id" = 'p_dc7a6ed98cf24b1a8151' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151');
DELETE FROM "Product" WHERE "id" = 'p_dc7a6ed98cf24b1a8151' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dc7a6ed98cf24b1a8151');

-- Pobeda 65 g → POBEDA (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e30cdb14860347d5aaf0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e30cdb14860347d5aaf0' AND b."id" = 'an_18321'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e30cdb14860347d5aaf0' AND y."productId" = 'an_18321') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18321' WHERE "productId" = 'p_e30cdb14860347d5aaf0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0');
UPDATE "PriceHistory" SET "productId" = 'an_18321' WHERE "productId" = 'p_e30cdb14860347d5aaf0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18321', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e30cdb14860347d5aaf0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e30cdb14860347d5aaf0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18321');
UPDATE "CartItem" SET "productId" = 'an_18321' WHERE "productId" = 'p_e30cdb14860347d5aaf0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18321' AND a."id" = 'p_e30cdb14860347d5aaf0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0');
DELETE FROM "Product" WHERE "id" = 'p_e30cdb14860347d5aaf0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e30cdb14860347d5aaf0');

-- Maggi → Maggi 70гр (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e6ce7a99e930437daa26', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e6ce7a99e930437daa26' AND b."id" = 'zn_r7418'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e6ce7a99e930437daa26' AND y."productId" = 'zn_r7418') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7418' WHERE "productId" = 'p_e6ce7a99e930437daa26' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26');
UPDATE "PriceHistory" SET "productId" = 'zn_r7418' WHERE "productId" = 'p_e6ce7a99e930437daa26' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7418', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e6ce7a99e930437daa26' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e6ce7a99e930437daa26' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7418');
UPDATE "CartItem" SET "productId" = 'zn_r7418' WHERE "productId" = 'p_e6ce7a99e930437daa26' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7418' AND a."id" = 'p_e6ce7a99e930437daa26' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26');
DELETE FROM "Product" WHERE "id" = 'p_e6ce7a99e930437daa26' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e6ce7a99e930437daa26');

-- Quruq sut → Suxoy moloko (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e8b2e9f3ec3b454ebde6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e8b2e9f3ec3b454ebde6' AND b."id" = 'bs_12250'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e8b2e9f3ec3b454ebde6' AND y."productId" = 'bs_12250') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12250' WHERE "productId" = 'p_e8b2e9f3ec3b454ebde6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6');
UPDATE "PriceHistory" SET "productId" = 'bs_12250' WHERE "productId" = 'p_e8b2e9f3ec3b454ebde6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12250', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e8b2e9f3ec3b454ebde6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e8b2e9f3ec3b454ebde6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12250');
UPDATE "CartItem" SET "productId" = 'bs_12250' WHERE "productId" = 'p_e8b2e9f3ec3b454ebde6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12250' AND a."id" = 'p_e8b2e9f3ec3b454ebde6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6');
DELETE FROM "Product" WHERE "id" = 'p_e8b2e9f3ec3b454ebde6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8b2e9f3ec3b454ebde6');

-- Dena sok 1 L → Dena,sok (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f064e1f7b9a54f68a4f5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f064e1f7b9a54f68a4f5' AND b."id" = 'zl_10918'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f064e1f7b9a54f68a4f5' AND y."productId" = 'zl_10918') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10918' WHERE "productId" = 'p_f064e1f7b9a54f68a4f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5');
UPDATE "PriceHistory" SET "productId" = 'zl_10918' WHERE "productId" = 'p_f064e1f7b9a54f68a4f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10918', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f064e1f7b9a54f68a4f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f064e1f7b9a54f68a4f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10918');
UPDATE "CartItem" SET "productId" = 'zl_10918' WHERE "productId" = 'p_f064e1f7b9a54f68a4f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10918' AND a."id" = 'p_f064e1f7b9a54f68a4f5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5');
DELETE FROM "Product" WHERE "id" = 'p_f064e1f7b9a54f68a4f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f064e1f7b9a54f68a4f5');

-- Xurmo mazafati → mazafati xurmo 0.5 (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f34a2ca497e44bba9156', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f34a2ca497e44bba9156' AND b."id" = 'an_17248'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f34a2ca497e44bba9156' AND y."productId" = 'an_17248') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17248' WHERE "productId" = 'p_f34a2ca497e44bba9156' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156');
UPDATE "PriceHistory" SET "productId" = 'an_17248' WHERE "productId" = 'p_f34a2ca497e44bba9156' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17248', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f34a2ca497e44bba9156' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f34a2ca497e44bba9156' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17248');
UPDATE "CartItem" SET "productId" = 'an_17248' WHERE "productId" = 'p_f34a2ca497e44bba9156' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17248' AND a."id" = 'p_f34a2ca497e44bba9156' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156');
DELETE FROM "Product" WHERE "id" = 'p_f34a2ca497e44bba9156' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f34a2ca497e44bba9156');

-- Yess qurut 30 g 6 tali → yess qurt 30g (owner)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f9cef91240c84d0c87be', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f9cef91240c84d0c87be' AND b."id" = 'zn_r3730'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f9cef91240c84d0c87be' AND y."productId" = 'zn_r3730') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3730' WHERE "productId" = 'p_f9cef91240c84d0c87be' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be');
UPDATE "PriceHistory" SET "productId" = 'zn_r3730' WHERE "productId" = 'p_f9cef91240c84d0c87be' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3730', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f9cef91240c84d0c87be' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f9cef91240c84d0c87be' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3730');
UPDATE "CartItem" SET "productId" = 'zn_r3730' WHERE "productId" = 'p_f9cef91240c84d0c87be' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3730' AND a."id" = 'p_f9cef91240c84d0c87be' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be');
DELETE FROM "Product" WHERE "id" = 'p_f9cef91240c84d0c87be' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f9cef91240c84d0c87be');

-- Yengil sirok 35 g → Engil sirok
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_34d4152738894ed68f77', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_34d4152738894ed68f77' AND b."id" = 'an_16933'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_34d4152738894ed68f77' AND y."productId" = 'an_16933') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16933' WHERE "productId" = 'p_34d4152738894ed68f77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77');
UPDATE "PriceHistory" SET "productId" = 'an_16933' WHERE "productId" = 'p_34d4152738894ed68f77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16933', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_34d4152738894ed68f77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_34d4152738894ed68f77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16933');
UPDATE "CartItem" SET "productId" = 'an_16933' WHERE "productId" = 'p_34d4152738894ed68f77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16933' AND a."id" = 'p_34d4152738894ed68f77' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77');
DELETE FROM "Product" WHERE "id" = 'p_34d4152738894ed68f77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_34d4152738894ed68f77');

-- Sayxun suv 1.0 L → Sayhun, ПЭТ бутилка 1,0 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8eaae9c2e02f4add8aff', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8eaae9c2e02f4add8aff' AND b."id" = 'an_21624'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8eaae9c2e02f4add8aff' AND y."productId" = 'an_21624') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21624' WHERE "productId" = 'p_8eaae9c2e02f4add8aff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff');
UPDATE "PriceHistory" SET "productId" = 'an_21624' WHERE "productId" = 'p_8eaae9c2e02f4add8aff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21624', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8eaae9c2e02f4add8aff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8eaae9c2e02f4add8aff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21624');
UPDATE "CartItem" SET "productId" = 'an_21624' WHERE "productId" = 'p_8eaae9c2e02f4add8aff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21624' AND a."id" = 'p_8eaae9c2e02f4add8aff' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff');
DELETE FROM "Product" WHERE "id" = 'p_8eaae9c2e02f4add8aff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8eaae9c2e02f4add8aff');

-- Magnat 100 g → Quddus Magnat 100gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2597f35cf7224bd886f9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2597f35cf7224bd886f9' AND b."id" = 'an_15936'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2597f35cf7224bd886f9' AND y."productId" = 'an_15936') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15936' WHERE "productId" = 'p_2597f35cf7224bd886f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9');
UPDATE "PriceHistory" SET "productId" = 'an_15936' WHERE "productId" = 'p_2597f35cf7224bd886f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15936', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2597f35cf7224bd886f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2597f35cf7224bd886f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15936');
UPDATE "CartItem" SET "productId" = 'an_15936' WHERE "productId" = 'p_2597f35cf7224bd886f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15936' AND a."id" = 'p_2597f35cf7224bd886f9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9');
DELETE FROM "Product" WHERE "id" = 'p_2597f35cf7224bd886f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2597f35cf7224bd886f9');

-- Nan2 bo'tqa 1.200 kg → НАН каша детиски 1x2= 600 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7964713d7e064109892a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7964713d7e064109892a' AND b."id" = 'zl_10257'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7964713d7e064109892a' AND y."productId" = 'zl_10257') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10257' WHERE "productId" = 'p_7964713d7e064109892a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a');
UPDATE "PriceHistory" SET "productId" = 'zl_10257' WHERE "productId" = 'p_7964713d7e064109892a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10257', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7964713d7e064109892a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7964713d7e064109892a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10257');
UPDATE "CartItem" SET "productId" = 'zl_10257' WHERE "productId" = 'p_7964713d7e064109892a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10257' AND a."id" = 'p_7964713d7e064109892a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a');
DELETE FROM "Product" WHERE "id" = 'p_7964713d7e064109892a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7964713d7e064109892a');

-- Nestle bo'tqa shagayka 190 g → Nestle Shagayka Assorti
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7afcfb806f56493a99ec', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7afcfb806f56493a99ec' AND b."id" = 'zl_20617'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7afcfb806f56493a99ec' AND y."productId" = 'zl_20617') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20617' WHERE "productId" = 'p_7afcfb806f56493a99ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec');
UPDATE "PriceHistory" SET "productId" = 'zl_20617' WHERE "productId" = 'p_7afcfb806f56493a99ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20617', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7afcfb806f56493a99ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7afcfb806f56493a99ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20617');
UPDATE "CartItem" SET "productId" = 'zl_20617' WHERE "productId" = 'p_7afcfb806f56493a99ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20617' AND a."id" = 'p_7afcfb806f56493a99ec' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec');
DELETE FROM "Product" WHERE "id" = 'p_7afcfb806f56493a99ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7afcfb806f56493a99ec');

-- Kotex deo → Kotex, део нормал 20 дона
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6569b762f21f48878e92', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6569b762f21f48878e92' AND b."id" = 'zn_r6857'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6569b762f21f48878e92' AND y."productId" = 'zn_r6857') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6857' WHERE "productId" = 'p_6569b762f21f48878e92' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92');
UPDATE "PriceHistory" SET "productId" = 'zn_r6857' WHERE "productId" = 'p_6569b762f21f48878e92' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6857', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6569b762f21f48878e92' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6569b762f21f48878e92' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6857');
UPDATE "CartItem" SET "productId" = 'zn_r6857' WHERE "productId" = 'p_6569b762f21f48878e92' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6857' AND a."id" = 'p_6569b762f21f48878e92' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92');
DELETE FROM "Product" WHERE "id" = 'p_6569b762f21f48878e92' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6569b762f21f48878e92');

-- Perla 1 mini pachka → Perla 1 Mini 10 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a9ef7220a8a340e0beed', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a9ef7220a8a340e0beed' AND b."id" = 'zl_22293'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a9ef7220a8a340e0beed' AND y."productId" = 'zl_22293') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22293' WHERE "productId" = 'p_a9ef7220a8a340e0beed' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed');
UPDATE "PriceHistory" SET "productId" = 'zl_22293' WHERE "productId" = 'p_a9ef7220a8a340e0beed' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22293', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a9ef7220a8a340e0beed' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a9ef7220a8a340e0beed' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22293');
UPDATE "CartItem" SET "productId" = 'zl_22293' WHERE "productId" = 'p_a9ef7220a8a340e0beed' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22293' AND a."id" = 'p_a9ef7220a8a340e0beed' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed');
DELETE FROM "Product" WHERE "id" = 'p_a9ef7220a8a340e0beed' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9ef7220a8a340e0beed');

-- Gaz balonchik → Gaz bolon pistalet
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_76c297da595e401daad2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_76c297da595e401daad2' AND b."id" = 'zn_r36'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_76c297da595e401daad2' AND y."productId" = 'zn_r36') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r36' WHERE "productId" = 'p_76c297da595e401daad2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2');
UPDATE "PriceHistory" SET "productId" = 'zn_r36' WHERE "productId" = 'p_76c297da595e401daad2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r36', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_76c297da595e401daad2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_76c297da595e401daad2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r36');
UPDATE "CartItem" SET "productId" = 'zn_r36' WHERE "productId" = 'p_76c297da595e401daad2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r36' AND a."id" = 'p_76c297da595e401daad2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2');
DELETE FROM "Product" WHERE "id" = 'p_76c297da595e401daad2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76c297da595e401daad2');

-- Dropz 90 g → CHeers Dropz original  90gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8c17752c0e0c4e998c90', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8c17752c0e0c4e998c90' AND b."id" = 'an_23443'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8c17752c0e0c4e998c90' AND y."productId" = 'an_23443') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23443' WHERE "productId" = 'p_8c17752c0e0c4e998c90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90');
UPDATE "PriceHistory" SET "productId" = 'an_23443' WHERE "productId" = 'p_8c17752c0e0c4e998c90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23443', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8c17752c0e0c4e998c90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8c17752c0e0c4e998c90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23443');
UPDATE "CartItem" SET "productId" = 'an_23443' WHERE "productId" = 'p_8c17752c0e0c4e998c90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23443' AND a."id" = 'p_8c17752c0e0c4e998c90' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90');
DELETE FROM "Product" WHERE "id" = 'p_8c17752c0e0c4e998c90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8c17752c0e0c4e998c90');

-- Munis → Munis pechonni 900g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8dfde920d65941569f11', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8dfde920d65941569f11' AND b."id" = 'an_15095'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8dfde920d65941569f11' AND y."productId" = 'an_15095') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15095' WHERE "productId" = 'p_8dfde920d65941569f11' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11');
UPDATE "PriceHistory" SET "productId" = 'an_15095' WHERE "productId" = 'p_8dfde920d65941569f11' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15095', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8dfde920d65941569f11' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8dfde920d65941569f11' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15095');
UPDATE "CartItem" SET "productId" = 'an_15095' WHERE "productId" = 'p_8dfde920d65941569f11' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15095' AND a."id" = 'p_8dfde920d65941569f11' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11');
DELETE FROM "Product" WHERE "id" = 'p_8dfde920d65941569f11' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8dfde920d65941569f11');

-- Big bob yeryong'oq → BIG BOB АРАХИС СО ВКУСОМ 50 Г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f228c2186f964a5096b2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f228c2186f964a5096b2' AND b."id" = 'bs_13610'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f228c2186f964a5096b2' AND y."productId" = 'bs_13610') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13610' WHERE "productId" = 'p_f228c2186f964a5096b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2');
UPDATE "PriceHistory" SET "productId" = 'bs_13610' WHERE "productId" = 'p_f228c2186f964a5096b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13610', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f228c2186f964a5096b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f228c2186f964a5096b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13610');
UPDATE "CartItem" SET "productId" = 'bs_13610' WHERE "productId" = 'p_f228c2186f964a5096b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13610' AND a."id" = 'p_f228c2186f964a5096b2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2');
DELETE FROM "Product" WHERE "id" = 'p_f228c2186f964a5096b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f228c2186f964a5096b2');

-- Shauma 360 ml → Schauma Citrus
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9940494e13a44dd0a934', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9940494e13a44dd0a934' AND b."id" = 'zn_r7601'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9940494e13a44dd0a934' AND y."productId" = 'zn_r7601') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7601' WHERE "productId" = 'p_9940494e13a44dd0a934' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934');
UPDATE "PriceHistory" SET "productId" = 'zn_r7601' WHERE "productId" = 'p_9940494e13a44dd0a934' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7601', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9940494e13a44dd0a934' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9940494e13a44dd0a934' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7601');
UPDATE "CartItem" SET "productId" = 'zn_r7601' WHERE "productId" = 'p_9940494e13a44dd0a934' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7601' AND a."id" = 'p_9940494e13a44dd0a934' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934');
DELETE FROM "Product" WHERE "id" = 'p_9940494e13a44dd0a934' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9940494e13a44dd0a934');

-- Vantus → Vantus arzon
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_76cd33588e7b4b78b8c8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_76cd33588e7b4b78b8c8' AND b."id" = 'zn_r1382'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_76cd33588e7b4b78b8c8' AND y."productId" = 'zn_r1382') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1382' WHERE "productId" = 'p_76cd33588e7b4b78b8c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8');
UPDATE "PriceHistory" SET "productId" = 'zn_r1382' WHERE "productId" = 'p_76cd33588e7b4b78b8c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1382', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_76cd33588e7b4b78b8c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_76cd33588e7b4b78b8c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1382');
UPDATE "CartItem" SET "productId" = 'zn_r1382' WHERE "productId" = 'p_76cd33588e7b4b78b8c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1382' AND a."id" = 'p_76cd33588e7b4b78b8c8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8');
DELETE FROM "Product" WHERE "id" = 'p_76cd33588e7b4b78b8c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76cd33588e7b4b78b8c8');

-- Mega makkajo'xori 250 g → Mega kukruza katta
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1d37a10e2e784a1bb68c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1d37a10e2e784a1bb68c' AND b."id" = 'an_15289'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1d37a10e2e784a1bb68c' AND y."productId" = 'an_15289') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15289' WHERE "productId" = 'p_1d37a10e2e784a1bb68c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c');
UPDATE "PriceHistory" SET "productId" = 'an_15289' WHERE "productId" = 'p_1d37a10e2e784a1bb68c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15289', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1d37a10e2e784a1bb68c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1d37a10e2e784a1bb68c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15289');
UPDATE "CartItem" SET "productId" = 'an_15289' WHERE "productId" = 'p_1d37a10e2e784a1bb68c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15289' AND a."id" = 'p_1d37a10e2e784a1bb68c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c');
DELETE FROM "Product" WHERE "id" = 'p_1d37a10e2e784a1bb68c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d37a10e2e784a1bb68c');

-- Dubay atlas 100 g → Atlas Dubai muzqaymoq
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2098720954d148c58fa0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2098720954d148c58fa0' AND b."id" = 'zn_r642'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2098720954d148c58fa0' AND y."productId" = 'zn_r642') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r642' WHERE "productId" = 'p_2098720954d148c58fa0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0');
UPDATE "PriceHistory" SET "productId" = 'zn_r642' WHERE "productId" = 'p_2098720954d148c58fa0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r642', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2098720954d148c58fa0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2098720954d148c58fa0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r642');
UPDATE "CartItem" SET "productId" = 'zn_r642' WHERE "productId" = 'p_2098720954d148c58fa0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r642' AND a."id" = 'p_2098720954d148c58fa0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0');
DELETE FROM "Product" WHERE "id" = 'p_2098720954d148c58fa0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2098720954d148c58fa0');

-- Gusto 20 g 40 g → Gusto ponchik
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_30d5224a9873497bb0c2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_30d5224a9873497bb0c2' AND b."id" = 'bs_11218'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_30d5224a9873497bb0c2' AND y."productId" = 'bs_11218') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11218' WHERE "productId" = 'p_30d5224a9873497bb0c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2');
UPDATE "PriceHistory" SET "productId" = 'bs_11218' WHERE "productId" = 'p_30d5224a9873497bb0c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11218', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_30d5224a9873497bb0c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_30d5224a9873497bb0c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11218');
UPDATE "CartItem" SET "productId" = 'bs_11218' WHERE "productId" = 'p_30d5224a9873497bb0c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11218' AND a."id" = 'p_30d5224a9873497bb0c2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2');
DELETE FROM "Product" WHERE "id" = 'p_30d5224a9873497bb0c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_30d5224a9873497bb0c2');

-- Proklatka pansy → Laila Pansy prokladka 10 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_59d370e5ad454d288fcf', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_59d370e5ad454d288fcf' AND b."id" = 'zl_20100'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_59d370e5ad454d288fcf' AND y."productId" = 'zl_20100') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20100' WHERE "productId" = 'p_59d370e5ad454d288fcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf');
UPDATE "PriceHistory" SET "productId" = 'zl_20100' WHERE "productId" = 'p_59d370e5ad454d288fcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20100', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_59d370e5ad454d288fcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_59d370e5ad454d288fcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20100');
UPDATE "CartItem" SET "productId" = 'zl_20100' WHERE "productId" = 'p_59d370e5ad454d288fcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20100' AND a."id" = 'p_59d370e5ad454d288fcf' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf');
DELETE FROM "Product" WHERE "id" = 'p_59d370e5ad454d288fcf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_59d370e5ad454d288fcf');

-- Chutka → SIM CHUTKA
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_031559baf9c34237b320', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_031559baf9c34237b320' AND b."id" = 'an_15244'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_031559baf9c34237b320' AND y."productId" = 'an_15244') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15244' WHERE "productId" = 'p_031559baf9c34237b320' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320');
UPDATE "PriceHistory" SET "productId" = 'an_15244' WHERE "productId" = 'p_031559baf9c34237b320' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15244', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_031559baf9c34237b320' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_031559baf9c34237b320' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15244');
UPDATE "CartItem" SET "productId" = 'an_15244' WHERE "productId" = 'p_031559baf9c34237b320' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15244' AND a."id" = 'p_031559baf9c34237b320' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320');
DELETE FROM "Product" WHERE "id" = 'p_031559baf9c34237b320' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_031559baf9c34237b320');

-- Sladok nejenka → Sladok Неженка/Пышечки 500гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2294734384ac44d6972d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2294734384ac44d6972d' AND b."id" = 'zn_r7087'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2294734384ac44d6972d' AND y."productId" = 'zn_r7087') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7087' WHERE "productId" = 'p_2294734384ac44d6972d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d');
UPDATE "PriceHistory" SET "productId" = 'zn_r7087' WHERE "productId" = 'p_2294734384ac44d6972d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7087', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2294734384ac44d6972d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2294734384ac44d6972d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7087');
UPDATE "CartItem" SET "productId" = 'zn_r7087' WHERE "productId" = 'p_2294734384ac44d6972d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7087' AND a."id" = 'p_2294734384ac44d6972d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d');
DELETE FROM "Product" WHERE "id" = 'p_2294734384ac44d6972d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2294734384ac44d6972d');

-- Jolli fan 70 g → Jolly Fun 70 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e64602cbe97043ed86ba', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e64602cbe97043ed86ba' AND b."id" = 'zl_17145'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e64602cbe97043ed86ba' AND y."productId" = 'zl_17145') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17145' WHERE "productId" = 'p_e64602cbe97043ed86ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba');
UPDATE "PriceHistory" SET "productId" = 'zl_17145' WHERE "productId" = 'p_e64602cbe97043ed86ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_17145', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e64602cbe97043ed86ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e64602cbe97043ed86ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17145');
UPDATE "CartItem" SET "productId" = 'zl_17145' WHERE "productId" = 'p_e64602cbe97043ed86ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17145' AND a."id" = 'p_e64602cbe97043ed86ba' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba');
DELETE FROM "Product" WHERE "id" = 'p_e64602cbe97043ed86ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e64602cbe97043ed86ba');

-- Blum shokolad 30 g → Блум батончик
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_66f4997c80594cb8ba3e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_66f4997c80594cb8ba3e' AND b."id" = 'zl_21855'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_66f4997c80594cb8ba3e' AND y."productId" = 'zl_21855') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21855' WHERE "productId" = 'p_66f4997c80594cb8ba3e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e');
UPDATE "PriceHistory" SET "productId" = 'zl_21855' WHERE "productId" = 'p_66f4997c80594cb8ba3e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21855', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_66f4997c80594cb8ba3e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_66f4997c80594cb8ba3e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21855');
UPDATE "CartItem" SET "productId" = 'zl_21855' WHERE "productId" = 'p_66f4997c80594cb8ba3e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21855' AND a."id" = 'p_66f4997c80594cb8ba3e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e');
DELETE FROM "Product" WHERE "id" = 'p_66f4997c80594cb8ba3e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_66f4997c80594cb8ba3e');

-- Kinder magik → "Kinder" magic surprise
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_62ad5f43b4e1413d8e8f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_62ad5f43b4e1413d8e8f' AND b."id" = 'an_20258'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_62ad5f43b4e1413d8e8f' AND y."productId" = 'an_20258') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20258' WHERE "productId" = 'p_62ad5f43b4e1413d8e8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f');
UPDATE "PriceHistory" SET "productId" = 'an_20258' WHERE "productId" = 'p_62ad5f43b4e1413d8e8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20258', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_62ad5f43b4e1413d8e8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_62ad5f43b4e1413d8e8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20258');
UPDATE "CartItem" SET "productId" = 'an_20258' WHERE "productId" = 'p_62ad5f43b4e1413d8e8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20258' AND a."id" = 'p_62ad5f43b4e1413d8e8f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f');
DELETE FROM "Product" WHERE "id" = 'p_62ad5f43b4e1413d8e8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_62ad5f43b4e1413d8e8f');

-- Prestige muzqaymoq 100 g → Prestige\Bodom morojna
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a9a3fb69c127453ebfbb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a9a3fb69c127453ebfbb' AND b."id" = 'zn_r1102'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a9a3fb69c127453ebfbb' AND y."productId" = 'zn_r1102') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1102' WHERE "productId" = 'p_a9a3fb69c127453ebfbb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb');
UPDATE "PriceHistory" SET "productId" = 'zn_r1102' WHERE "productId" = 'p_a9a3fb69c127453ebfbb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1102', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a9a3fb69c127453ebfbb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a9a3fb69c127453ebfbb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1102');
UPDATE "CartItem" SET "productId" = 'zn_r1102' WHERE "productId" = 'p_a9a3fb69c127453ebfbb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1102' AND a."id" = 'p_a9a3fb69c127453ebfbb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb');
DELETE FROM "Product" WHERE "id" = 'p_a9a3fb69c127453ebfbb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a9a3fb69c127453ebfbb');

-- Muzy sok 900 ml → Шарбат таркибли ичимликлар MUZY Анор пэт бутылка 0.9 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_ef7b9c602bd24bc4b5bc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ef7b9c602bd24bc4b5bc' AND b."id" = 'bs_20179'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ef7b9c602bd24bc4b5bc' AND y."productId" = 'bs_20179') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20179' WHERE "productId" = 'p_ef7b9c602bd24bc4b5bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc');
UPDATE "PriceHistory" SET "productId" = 'bs_20179' WHERE "productId" = 'p_ef7b9c602bd24bc4b5bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20179', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ef7b9c602bd24bc4b5bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ef7b9c602bd24bc4b5bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20179');
UPDATE "CartItem" SET "productId" = 'bs_20179' WHERE "productId" = 'p_ef7b9c602bd24bc4b5bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20179' AND a."id" = 'p_ef7b9c602bd24bc4b5bc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc');
DELETE FROM "Product" WHERE "id" = 'p_ef7b9c602bd24bc4b5bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ef7b9c602bd24bc4b5bc');

-- Nescafe choko latte → Nescafe choco latte and vanilla 14.5gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_dcb3f43dc86c456e9988', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dcb3f43dc86c456e9988' AND b."id" = 'bs_20226'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dcb3f43dc86c456e9988' AND y."productId" = 'bs_20226') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20226' WHERE "productId" = 'p_dcb3f43dc86c456e9988' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988');
UPDATE "PriceHistory" SET "productId" = 'bs_20226' WHERE "productId" = 'p_dcb3f43dc86c456e9988' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20226', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dcb3f43dc86c456e9988' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dcb3f43dc86c456e9988' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20226');
UPDATE "CartItem" SET "productId" = 'bs_20226' WHERE "productId" = 'p_dcb3f43dc86c456e9988' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20226' AND a."id" = 'p_dcb3f43dc86c456e9988' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988');
DELETE FROM "Product" WHERE "id" = 'p_dcb3f43dc86c456e9988' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dcb3f43dc86c456e9988');

-- Lulu yogurt 90 g → yogurt molli lulu
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9d19615362294907a401', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9d19615362294907a401' AND b."id" = 'bs_21627'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9d19615362294907a401' AND y."productId" = 'bs_21627') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21627' WHERE "productId" = 'p_9d19615362294907a401' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401');
UPDATE "PriceHistory" SET "productId" = 'bs_21627' WHERE "productId" = 'p_9d19615362294907a401' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21627', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9d19615362294907a401' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9d19615362294907a401' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21627');
UPDATE "CartItem" SET "productId" = 'bs_21627' WHERE "productId" = 'p_9d19615362294907a401' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21627' AND a."id" = 'p_9d19615362294907a401' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401');
DELETE FROM "Product" WHERE "id" = 'p_9d19615362294907a401' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9d19615362294907a401');

-- Bravo sut 600+10 g → Agro brbo 600
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c2a25d630ee347758655', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c2a25d630ee347758655' AND b."id" = 'zl_16256'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c2a25d630ee347758655' AND y."productId" = 'zl_16256') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16256' WHERE "productId" = 'p_c2a25d630ee347758655' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655');
UPDATE "PriceHistory" SET "productId" = 'zl_16256' WHERE "productId" = 'p_c2a25d630ee347758655' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16256', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c2a25d630ee347758655' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c2a25d630ee347758655' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16256');
UPDATE "CartItem" SET "productId" = 'zl_16256' WHERE "productId" = 'p_c2a25d630ee347758655' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16256' AND a."id" = 'p_c2a25d630ee347758655' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655');
DELETE FROM "Product" WHERE "id" = 'p_c2a25d630ee347758655' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2a25d630ee347758655');

-- Kolomenskiy vafli 200 g → ВАФЛИ КОЛОМЕНСКИЕ КАПРИЧЧИО 200Г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6331c67a81fd4bbdb722', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6331c67a81fd4bbdb722' AND b."id" = 'an_22550'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6331c67a81fd4bbdb722' AND y."productId" = 'an_22550') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22550' WHERE "productId" = 'p_6331c67a81fd4bbdb722' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722');
UPDATE "PriceHistory" SET "productId" = 'an_22550' WHERE "productId" = 'p_6331c67a81fd4bbdb722' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22550', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6331c67a81fd4bbdb722' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6331c67a81fd4bbdb722' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22550');
UPDATE "CartItem" SET "productId" = 'an_22550' WHERE "productId" = 'p_6331c67a81fd4bbdb722' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22550' AND a."id" = 'p_6331c67a81fd4bbdb722' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722');
DELETE FROM "Product" WHERE "id" = 'p_6331c67a81fd4bbdb722' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6331c67a81fd4bbdb722');

-- Flavis 300 g → Flavis, анор пэт бутилка 0.3 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a7c1d81f577c48f983ec', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a7c1d81f577c48f983ec' AND b."id" = 'an_21203'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a7c1d81f577c48f983ec' AND y."productId" = 'an_21203') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21203' WHERE "productId" = 'p_a7c1d81f577c48f983ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec');
UPDATE "PriceHistory" SET "productId" = 'an_21203' WHERE "productId" = 'p_a7c1d81f577c48f983ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21203', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a7c1d81f577c48f983ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a7c1d81f577c48f983ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21203');
UPDATE "CartItem" SET "productId" = 'an_21203' WHERE "productId" = 'p_a7c1d81f577c48f983ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21203' AND a."id" = 'p_a7c1d81f577c48f983ec' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec');
DELETE FROM "Product" WHERE "id" = 'p_a7c1d81f577c48f983ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a7c1d81f577c48f983ec');

-- Bebeto → Bebeto маршмеллов 60г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_fd011db5d2ce4ca89c8f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fd011db5d2ce4ca89c8f' AND b."id" = 'an_17259'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fd011db5d2ce4ca89c8f' AND y."productId" = 'an_17259') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17259' WHERE "productId" = 'p_fd011db5d2ce4ca89c8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f');
UPDATE "PriceHistory" SET "productId" = 'an_17259' WHERE "productId" = 'p_fd011db5d2ce4ca89c8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17259', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fd011db5d2ce4ca89c8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fd011db5d2ce4ca89c8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17259');
UPDATE "CartItem" SET "productId" = 'an_17259' WHERE "productId" = 'p_fd011db5d2ce4ca89c8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17259' AND a."id" = 'p_fd011db5d2ce4ca89c8f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f');
DELETE FROM "Product" WHERE "id" = 'p_fd011db5d2ce4ca89c8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fd011db5d2ce4ca89c8f');

-- Chupa chups frukt → Chupa-chups fruit-tella  17гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_da162a423e2d49e09c5f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_da162a423e2d49e09c5f' AND b."id" = 'an_23877'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_da162a423e2d49e09c5f' AND y."productId" = 'an_23877') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23877' WHERE "productId" = 'p_da162a423e2d49e09c5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f');
UPDATE "PriceHistory" SET "productId" = 'an_23877' WHERE "productId" = 'p_da162a423e2d49e09c5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23877', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_da162a423e2d49e09c5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_da162a423e2d49e09c5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23877');
UPDATE "CartItem" SET "productId" = 'an_23877' WHERE "productId" = 'p_da162a423e2d49e09c5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23877' AND a."id" = 'p_da162a423e2d49e09c5f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f');
DELETE FROM "Product" WHERE "id" = 'p_da162a423e2d49e09c5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da162a423e2d49e09c5f');

-- Baton krokant → Батончик Крокант с миндалем 28 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f54b95a3c9ab41c78ba3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f54b95a3c9ab41c78ba3' AND b."id" = 'zl_22471'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f54b95a3c9ab41c78ba3' AND y."productId" = 'zl_22471') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22471' WHERE "productId" = 'p_f54b95a3c9ab41c78ba3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3');
UPDATE "PriceHistory" SET "productId" = 'zl_22471' WHERE "productId" = 'p_f54b95a3c9ab41c78ba3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22471', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f54b95a3c9ab41c78ba3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f54b95a3c9ab41c78ba3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22471');
UPDATE "CartItem" SET "productId" = 'zl_22471' WHERE "productId" = 'p_f54b95a3c9ab41c78ba3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22471' AND a."id" = 'p_f54b95a3c9ab41c78ba3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3');
DELETE FROM "Product" WHERE "id" = 'p_f54b95a3c9ab41c78ba3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f54b95a3c9ab41c78ba3');

-- Montella 0.5 L limon → Montella, Лимон ва Ялпиз, 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9e9f295972f34692a148', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9e9f295972f34692a148' AND b."id" = 'zl_11324'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9e9f295972f34692a148' AND y."productId" = 'zl_11324') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11324' WHERE "productId" = 'p_9e9f295972f34692a148' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148');
UPDATE "PriceHistory" SET "productId" = 'zl_11324' WHERE "productId" = 'p_9e9f295972f34692a148' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11324', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9e9f295972f34692a148' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9e9f295972f34692a148' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11324');
UPDATE "CartItem" SET "productId" = 'zl_11324' WHERE "productId" = 'p_9e9f295972f34692a148' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11324' AND a."id" = 'p_9e9f295972f34692a148' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148');
DELETE FROM "Product" WHERE "id" = 'p_9e9f295972f34692a148' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9e9f295972f34692a148');

-- Shokolad plitka elit → ELITE plitka
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_133cca28922d4a92886c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_133cca28922d4a92886c' AND b."id" = 'bs_10422'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_133cca28922d4a92886c' AND y."productId" = 'bs_10422') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10422' WHERE "productId" = 'p_133cca28922d4a92886c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c');
UPDATE "PriceHistory" SET "productId" = 'bs_10422' WHERE "productId" = 'p_133cca28922d4a92886c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10422', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_133cca28922d4a92886c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_133cca28922d4a92886c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10422');
UPDATE "CartItem" SET "productId" = 'bs_10422' WHERE "productId" = 'p_133cca28922d4a92886c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10422' AND a."id" = 'p_133cca28922d4a92886c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c');
DELETE FROM "Product" WHERE "id" = 'p_133cca28922d4a92886c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_133cca28922d4a92886c');

-- Kinder maksi 21 g → kindir maxi
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2b13cbbeba5a4198b360', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2b13cbbeba5a4198b360' AND b."id" = 'an_18541'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2b13cbbeba5a4198b360' AND y."productId" = 'an_18541') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18541' WHERE "productId" = 'p_2b13cbbeba5a4198b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360');
UPDATE "PriceHistory" SET "productId" = 'an_18541' WHERE "productId" = 'p_2b13cbbeba5a4198b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18541', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2b13cbbeba5a4198b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2b13cbbeba5a4198b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18541');
UPDATE "CartItem" SET "productId" = 'an_18541' WHERE "productId" = 'p_2b13cbbeba5a4198b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18541' AND a."id" = 'p_2b13cbbeba5a4198b360' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360');
DELETE FROM "Product" WHERE "id" = 'p_2b13cbbeba5a4198b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2b13cbbeba5a4198b360');

-- Ozmo kornet → Рожок корнет Озмо, 25гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_28f0cf22c95c4090a29a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_28f0cf22c95c4090a29a' AND b."id" = 'zn_r7120'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_28f0cf22c95c4090a29a' AND y."productId" = 'zn_r7120') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7120' WHERE "productId" = 'p_28f0cf22c95c4090a29a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a');
UPDATE "PriceHistory" SET "productId" = 'zn_r7120' WHERE "productId" = 'p_28f0cf22c95c4090a29a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7120', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_28f0cf22c95c4090a29a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_28f0cf22c95c4090a29a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7120');
UPDATE "CartItem" SET "productId" = 'zn_r7120' WHERE "productId" = 'p_28f0cf22c95c4090a29a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7120' AND a."id" = 'p_28f0cf22c95c4090a29a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a');
DELETE FROM "Product" WHERE "id" = 'p_28f0cf22c95c4090a29a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28f0cf22c95c4090a29a');

-- Tropic 0.5 L → Tropic, Манго, ПЭТ бутилка 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9184da9a6939418c87e6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9184da9a6939418c87e6' AND b."id" = 'zl_11335'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9184da9a6939418c87e6' AND y."productId" = 'zl_11335') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11335' WHERE "productId" = 'p_9184da9a6939418c87e6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6');
UPDATE "PriceHistory" SET "productId" = 'zl_11335' WHERE "productId" = 'p_9184da9a6939418c87e6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11335', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9184da9a6939418c87e6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9184da9a6939418c87e6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11335');
UPDATE "CartItem" SET "productId" = 'zl_11335' WHERE "productId" = 'p_9184da9a6939418c87e6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11335' AND a."id" = 'p_9184da9a6939418c87e6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6');
DELETE FROM "Product" WHERE "id" = 'p_9184da9a6939418c87e6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9184da9a6939418c87e6');

-- Tvorojok Lactel 110 g → лактел творожок персик 110гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_28958b72e28e45d6a63b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_28958b72e28e45d6a63b' AND b."id" = 'zn_r4781'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_28958b72e28e45d6a63b' AND y."productId" = 'zn_r4781') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4781' WHERE "productId" = 'p_28958b72e28e45d6a63b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b');
UPDATE "PriceHistory" SET "productId" = 'zn_r4781' WHERE "productId" = 'p_28958b72e28e45d6a63b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4781', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_28958b72e28e45d6a63b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_28958b72e28e45d6a63b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4781');
UPDATE "CartItem" SET "productId" = 'zn_r4781' WHERE "productId" = 'p_28958b72e28e45d6a63b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4781' AND a."id" = 'p_28958b72e28e45d6a63b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b');
DELETE FROM "Product" WHERE "id" = 'p_28958b72e28e45d6a63b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_28958b72e28e45d6a63b');

-- Choy Fuse Tea 0.5 L → Fuse Tea Ice Tea 0.5
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_653cacfc36bf49788878', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_653cacfc36bf49788878' AND b."id" = 'zl_11383'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_653cacfc36bf49788878' AND y."productId" = 'zl_11383') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11383' WHERE "productId" = 'p_653cacfc36bf49788878' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878');
UPDATE "PriceHistory" SET "productId" = 'zl_11383' WHERE "productId" = 'p_653cacfc36bf49788878' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11383', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_653cacfc36bf49788878' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_653cacfc36bf49788878' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11383');
UPDATE "CartItem" SET "productId" = 'zl_11383' WHERE "productId" = 'p_653cacfc36bf49788878' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11383' AND a."id" = 'p_653cacfc36bf49788878' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878');
DELETE FROM "Product" WHERE "id" = 'p_653cacfc36bf49788878' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_653cacfc36bf49788878');

-- Bebeto marmelat 80 g → BEBETO MARMELED MIX
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1a5033d4746546c68b98', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1a5033d4746546c68b98' AND b."id" = 'zn_r1191'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1a5033d4746546c68b98' AND y."productId" = 'zn_r1191') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1191' WHERE "productId" = 'p_1a5033d4746546c68b98' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98');
UPDATE "PriceHistory" SET "productId" = 'zn_r1191' WHERE "productId" = 'p_1a5033d4746546c68b98' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1191', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1a5033d4746546c68b98' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1a5033d4746546c68b98' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1191');
UPDATE "CartItem" SET "productId" = 'zn_r1191' WHERE "productId" = 'p_1a5033d4746546c68b98' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1191' AND a."id" = 'p_1a5033d4746546c68b98' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98');
DELETE FROM "Product" WHERE "id" = 'p_1a5033d4746546c68b98' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a5033d4746546c68b98');

-- Saqich alif → жевательные резинки алиф палпи
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b2f324c1788747988910', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b2f324c1788747988910' AND b."id" = 'an_18458'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b2f324c1788747988910' AND y."productId" = 'an_18458') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18458' WHERE "productId" = 'p_b2f324c1788747988910' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910');
UPDATE "PriceHistory" SET "productId" = 'an_18458' WHERE "productId" = 'p_b2f324c1788747988910' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18458', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b2f324c1788747988910' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b2f324c1788747988910' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18458');
UPDATE "CartItem" SET "productId" = 'an_18458' WHERE "productId" = 'p_b2f324c1788747988910' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18458' AND a."id" = 'p_b2f324c1788747988910' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910');
DELETE FROM "Product" WHERE "id" = 'p_b2f324c1788747988910' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b2f324c1788747988910');

-- Shaxand suv 10 L → Shahand suv
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_ab20c9dfa1ed4224882d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ab20c9dfa1ed4224882d' AND b."id" = 'bs_13640'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ab20c9dfa1ed4224882d' AND y."productId" = 'bs_13640') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13640' WHERE "productId" = 'p_ab20c9dfa1ed4224882d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d');
UPDATE "PriceHistory" SET "productId" = 'bs_13640' WHERE "productId" = 'p_ab20c9dfa1ed4224882d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13640', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ab20c9dfa1ed4224882d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ab20c9dfa1ed4224882d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13640');
UPDATE "CartItem" SET "productId" = 'bs_13640' WHERE "productId" = 'p_ab20c9dfa1ed4224882d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13640' AND a."id" = 'p_ab20c9dfa1ed4224882d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d');
DELETE FROM "Product" WHERE "id" = 'p_ab20c9dfa1ed4224882d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab20c9dfa1ed4224882d');

-- Proteks sovun 90 g → Protex, Soap Aloe, 90г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_76105ce274bf47b59904', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_76105ce274bf47b59904' AND b."id" = 'bs_10638'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_76105ce274bf47b59904' AND y."productId" = 'bs_10638') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10638' WHERE "productId" = 'p_76105ce274bf47b59904' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904');
UPDATE "PriceHistory" SET "productId" = 'bs_10638' WHERE "productId" = 'p_76105ce274bf47b59904' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10638', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_76105ce274bf47b59904' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_76105ce274bf47b59904' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10638');
UPDATE "CartItem" SET "productId" = 'bs_10638' WHERE "productId" = 'p_76105ce274bf47b59904' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10638' AND a."id" = 'p_76105ce274bf47b59904' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904');
DELETE FROM "Product" WHERE "id" = 'p_76105ce274bf47b59904' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_76105ce274bf47b59904');

-- Bexamad 1.0 L → Бехамад 1 лт эрон
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6aa362cbad4940178610', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6aa362cbad4940178610' AND b."id" = 'an_20060'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6aa362cbad4940178610' AND y."productId" = 'an_20060') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20060' WHERE "productId" = 'p_6aa362cbad4940178610' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610');
UPDATE "PriceHistory" SET "productId" = 'an_20060' WHERE "productId" = 'p_6aa362cbad4940178610' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20060', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6aa362cbad4940178610' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6aa362cbad4940178610' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20060');
UPDATE "CartItem" SET "productId" = 'an_20060' WHERE "productId" = 'p_6aa362cbad4940178610' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20060' AND a."id" = 'p_6aa362cbad4940178610' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610');
DELETE FROM "Product" WHERE "id" = 'p_6aa362cbad4940178610' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6aa362cbad4940178610');

-- Mayonez Maheev bedana 190 g → Махеевъ бедана тухуми билан 190 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e9f9d9ca407e4392b31e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e9f9d9ca407e4392b31e' AND b."id" = 'zl_21178'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e9f9d9ca407e4392b31e' AND y."productId" = 'zl_21178') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21178' WHERE "productId" = 'p_e9f9d9ca407e4392b31e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e');
UPDATE "PriceHistory" SET "productId" = 'zl_21178' WHERE "productId" = 'p_e9f9d9ca407e4392b31e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21178', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e9f9d9ca407e4392b31e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e9f9d9ca407e4392b31e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21178');
UPDATE "CartItem" SET "productId" = 'zl_21178' WHERE "productId" = 'p_e9f9d9ca407e4392b31e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21178' AND a."id" = 'p_e9f9d9ca407e4392b31e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e');
DELETE FROM "Product" WHERE "id" = 'p_e9f9d9ca407e4392b31e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9f9d9ca407e4392b31e');

-- Makfa lapsha 450 g → Макаронные изделия Makfa Лапша длинная 450 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_54ff2bfca14d4b599400', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_54ff2bfca14d4b599400' AND b."id" = 'zl_14069'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_54ff2bfca14d4b599400' AND y."productId" = 'zl_14069') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14069' WHERE "productId" = 'p_54ff2bfca14d4b599400' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400');
UPDATE "PriceHistory" SET "productId" = 'zl_14069' WHERE "productId" = 'p_54ff2bfca14d4b599400' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14069', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_54ff2bfca14d4b599400' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_54ff2bfca14d4b599400' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14069');
UPDATE "CartItem" SET "productId" = 'zl_14069' WHERE "productId" = 'p_54ff2bfca14d4b599400' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14069' AND a."id" = 'p_54ff2bfca14d4b599400' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400');
DELETE FROM "Product" WHERE "id" = 'p_54ff2bfca14d4b599400' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_54ff2bfca14d4b599400');

-- Shampun syoss 440 ml → SYOSS шампун кератин 440гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c6820826b5024f8ca0f0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c6820826b5024f8ca0f0' AND b."id" = 'an_21139'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c6820826b5024f8ca0f0' AND y."productId" = 'an_21139') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21139' WHERE "productId" = 'p_c6820826b5024f8ca0f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0');
UPDATE "PriceHistory" SET "productId" = 'an_21139' WHERE "productId" = 'p_c6820826b5024f8ca0f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21139', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c6820826b5024f8ca0f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c6820826b5024f8ca0f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21139');
UPDATE "CartItem" SET "productId" = 'an_21139' WHERE "productId" = 'p_c6820826b5024f8ca0f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21139' AND a."id" = 'p_c6820826b5024f8ca0f0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0');
DELETE FROM "Product" WHERE "id" = 'p_c6820826b5024f8ca0f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6820826b5024f8ca0f0');

-- Shampun Kerasys 600 ml → Kerasys Гламур 600 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3fe9310e6feb4c9d9a6f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3fe9310e6feb4c9d9a6f' AND b."id" = 'zl_13537'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3fe9310e6feb4c9d9a6f' AND y."productId" = 'zl_13537') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13537' WHERE "productId" = 'p_3fe9310e6feb4c9d9a6f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f');
UPDATE "PriceHistory" SET "productId" = 'zl_13537' WHERE "productId" = 'p_3fe9310e6feb4c9d9a6f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13537', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3fe9310e6feb4c9d9a6f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3fe9310e6feb4c9d9a6f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13537');
UPDATE "CartItem" SET "productId" = 'zl_13537' WHERE "productId" = 'p_3fe9310e6feb4c9d9a6f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13537' AND a."id" = 'p_3fe9310e6feb4c9d9a6f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f');
DELETE FROM "Product" WHERE "id" = 'p_3fe9310e6feb4c9d9a6f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3fe9310e6feb4c9d9a6f');

-- Muzqaymoq karo → Мороженное Каро Вазира
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3c764d06944a43d28454', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3c764d06944a43d28454' AND b."id" = 'bs_13772'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3c764d06944a43d28454' AND y."productId" = 'bs_13772') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13772' WHERE "productId" = 'p_3c764d06944a43d28454' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454');
UPDATE "PriceHistory" SET "productId" = 'bs_13772' WHERE "productId" = 'p_3c764d06944a43d28454' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13772', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3c764d06944a43d28454' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3c764d06944a43d28454' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13772');
UPDATE "CartItem" SET "productId" = 'bs_13772' WHERE "productId" = 'p_3c764d06944a43d28454' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13772' AND a."id" = 'p_3c764d06944a43d28454' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454');
DELETE FROM "Product" WHERE "id" = 'p_3c764d06944a43d28454' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c764d06944a43d28454');

-- Royal choy → Чай ROYAL мультифрут 30шт.
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7cc507a05d5e46c4a76b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7cc507a05d5e46c4a76b' AND b."id" = 'zn_r6668'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7cc507a05d5e46c4a76b' AND y."productId" = 'zn_r6668') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6668' WHERE "productId" = 'p_7cc507a05d5e46c4a76b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b');
UPDATE "PriceHistory" SET "productId" = 'zn_r6668' WHERE "productId" = 'p_7cc507a05d5e46c4a76b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6668', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7cc507a05d5e46c4a76b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7cc507a05d5e46c4a76b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6668');
UPDATE "CartItem" SET "productId" = 'zn_r6668' WHERE "productId" = 'p_7cc507a05d5e46c4a76b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6668' AND a."id" = 'p_7cc507a05d5e46c4a76b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b');
DELETE FROM "Product" WHERE "id" = 'p_7cc507a05d5e46c4a76b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7cc507a05d5e46c4a76b');

-- Zaytun yashil koopliva → Сoopoliva оливки зелёные без косточки 300гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_32190cf0412f4d1a99a3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_32190cf0412f4d1a99a3' AND b."id" = 'an_20388'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_32190cf0412f4d1a99a3' AND y."productId" = 'an_20388') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20388' WHERE "productId" = 'p_32190cf0412f4d1a99a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3');
UPDATE "PriceHistory" SET "productId" = 'an_20388' WHERE "productId" = 'p_32190cf0412f4d1a99a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20388', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_32190cf0412f4d1a99a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_32190cf0412f4d1a99a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20388');
UPDATE "CartItem" SET "productId" = 'an_20388' WHERE "productId" = 'p_32190cf0412f4d1a99a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20388' AND a."id" = 'p_32190cf0412f4d1a99a3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3');
DELETE FROM "Product" WHERE "id" = 'p_32190cf0412f4d1a99a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32190cf0412f4d1a99a3');

-- Yumshatgich Kent → КЕНТ Разрыхлитель теста 10гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_57a1febf49364ff6adcd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_57a1febf49364ff6adcd' AND b."id" = 'an_13004'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_57a1febf49364ff6adcd' AND y."productId" = 'an_13004') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13004' WHERE "productId" = 'p_57a1febf49364ff6adcd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd');
UPDATE "PriceHistory" SET "productId" = 'an_13004' WHERE "productId" = 'p_57a1febf49364ff6adcd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13004', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_57a1febf49364ff6adcd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_57a1febf49364ff6adcd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13004');
UPDATE "CartItem" SET "productId" = 'an_13004' WHERE "productId" = 'p_57a1febf49364ff6adcd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13004' AND a."id" = 'p_57a1febf49364ff6adcd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd');
DELETE FROM "Product" WHERE "id" = 'p_57a1febf49364ff6adcd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_57a1febf49364ff6adcd');

-- Choko chips → N'MEDOV CHOCO CHIPS 15 G
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1b31e2d770c3497b8c95', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1b31e2d770c3497b8c95' AND b."id" = 'zn_r993'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1b31e2d770c3497b8c95' AND y."productId" = 'zn_r993') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r993' WHERE "productId" = 'p_1b31e2d770c3497b8c95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95');
UPDATE "PriceHistory" SET "productId" = 'zn_r993' WHERE "productId" = 'p_1b31e2d770c3497b8c95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r993', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1b31e2d770c3497b8c95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1b31e2d770c3497b8c95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r993');
UPDATE "CartItem" SET "productId" = 'zn_r993' WHERE "productId" = 'p_1b31e2d770c3497b8c95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r993' AND a."id" = 'p_1b31e2d770c3497b8c95' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95');
DELETE FROM "Product" WHERE "id" = 'p_1b31e2d770c3497b8c95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1b31e2d770c3497b8c95');

-- Muzqaymoq konus 85 g → Мороженое настоящий конус 85г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1e56fec361034c19abf5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1e56fec361034c19abf5' AND b."id" = 'zn_r1101'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1e56fec361034c19abf5' AND y."productId" = 'zn_r1101') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1101' WHERE "productId" = 'p_1e56fec361034c19abf5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5');
UPDATE "PriceHistory" SET "productId" = 'zn_r1101' WHERE "productId" = 'p_1e56fec361034c19abf5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1101', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1e56fec361034c19abf5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1e56fec361034c19abf5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1101');
UPDATE "CartItem" SET "productId" = 'zn_r1101' WHERE "productId" = 'p_1e56fec361034c19abf5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1101' AND a."id" = 'p_1e56fec361034c19abf5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5');
DELETE FROM "Product" WHERE "id" = 'p_1e56fec361034c19abf5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1e56fec361034c19abf5');

-- Biskona 340 g → Biscona crafers 340gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0888ef7ffbd742ddaa4e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0888ef7ffbd742ddaa4e' AND b."id" = 'an_17288'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0888ef7ffbd742ddaa4e' AND y."productId" = 'an_17288') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17288' WHERE "productId" = 'p_0888ef7ffbd742ddaa4e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e');
UPDATE "PriceHistory" SET "productId" = 'an_17288' WHERE "productId" = 'p_0888ef7ffbd742ddaa4e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17288', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0888ef7ffbd742ddaa4e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0888ef7ffbd742ddaa4e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17288');
UPDATE "CartItem" SET "productId" = 'an_17288' WHERE "productId" = 'p_0888ef7ffbd742ddaa4e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17288' AND a."id" = 'p_0888ef7ffbd742ddaa4e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e');
DELETE FROM "Product" WHERE "id" = 'p_0888ef7ffbd742ddaa4e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0888ef7ffbd742ddaa4e');

-- Pingvin suv 490 g → pingivin suv assarti 490mL
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1749d3dec6244854beaf', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1749d3dec6244854beaf' AND b."id" = 'an_16705'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1749d3dec6244854beaf' AND y."productId" = 'an_16705') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16705' WHERE "productId" = 'p_1749d3dec6244854beaf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf');
UPDATE "PriceHistory" SET "productId" = 'an_16705' WHERE "productId" = 'p_1749d3dec6244854beaf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16705', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1749d3dec6244854beaf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1749d3dec6244854beaf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16705');
UPDATE "CartItem" SET "productId" = 'an_16705' WHERE "productId" = 'p_1749d3dec6244854beaf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16705' AND a."id" = 'p_1749d3dec6244854beaf' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf');
DELETE FROM "Product" WHERE "id" = 'p_1749d3dec6244854beaf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1749d3dec6244854beaf');

-- Choko farm → чоко фарм кердир чужа
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0bb287b5bd954c5b93e8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0bb287b5bd954c5b93e8' AND b."id" = 'an_19058'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0bb287b5bd954c5b93e8' AND y."productId" = 'an_19058') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19058' WHERE "productId" = 'p_0bb287b5bd954c5b93e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8');
UPDATE "PriceHistory" SET "productId" = 'an_19058' WHERE "productId" = 'p_0bb287b5bd954c5b93e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19058', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0bb287b5bd954c5b93e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0bb287b5bd954c5b93e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19058');
UPDATE "CartItem" SET "productId" = 'an_19058' WHERE "productId" = 'p_0bb287b5bd954c5b93e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19058' AND a."id" = 'p_0bb287b5bd954c5b93e8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8');
DELETE FROM "Product" WHERE "id" = 'p_0bb287b5bd954c5b93e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bb287b5bd954c5b93e8');

-- Quyultirilgan sut zayka 320 g → Маселка зайка сгущенное молоко 320гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_14317a4137f342f9b60d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_14317a4137f342f9b60d' AND b."id" = 'bs_20439'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_14317a4137f342f9b60d' AND y."productId" = 'bs_20439') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20439' WHERE "productId" = 'p_14317a4137f342f9b60d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d');
UPDATE "PriceHistory" SET "productId" = 'bs_20439' WHERE "productId" = 'p_14317a4137f342f9b60d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20439', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_14317a4137f342f9b60d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_14317a4137f342f9b60d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20439');
UPDATE "CartItem" SET "productId" = 'bs_20439' WHERE "productId" = 'p_14317a4137f342f9b60d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20439' AND a."id" = 'p_14317a4137f342f9b60d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d');
DELETE FROM "Product" WHERE "id" = 'p_14317a4137f342f9b60d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14317a4137f342f9b60d');

-- Chistin belizna 950 g → CHISTIN BELIZNA
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1d63d307385b4a459cee', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1d63d307385b4a459cee' AND b."id" = 'an_24038'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1d63d307385b4a459cee' AND y."productId" = 'an_24038') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_24038' WHERE "productId" = 'p_1d63d307385b4a459cee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee');
UPDATE "PriceHistory" SET "productId" = 'an_24038' WHERE "productId" = 'p_1d63d307385b4a459cee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_24038', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1d63d307385b4a459cee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1d63d307385b4a459cee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_24038');
UPDATE "CartItem" SET "productId" = 'an_24038' WHERE "productId" = 'p_1d63d307385b4a459cee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_24038' AND a."id" = 'p_1d63d307385b4a459cee' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee');
DELETE FROM "Product" WHERE "id" = 'p_1d63d307385b4a459cee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1d63d307385b4a459cee');

-- Rich sok 1000 g → Шарбат таркибли ичимликлар Rich ананасли Tetra Pak 1 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0bab23f9acb64207bd47', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0bab23f9acb64207bd47' AND b."id" = 'bs_13970'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0bab23f9acb64207bd47' AND y."productId" = 'bs_13970') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13970' WHERE "productId" = 'p_0bab23f9acb64207bd47' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47');
UPDATE "PriceHistory" SET "productId" = 'bs_13970' WHERE "productId" = 'p_0bab23f9acb64207bd47' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13970', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0bab23f9acb64207bd47' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0bab23f9acb64207bd47' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13970');
UPDATE "CartItem" SET "productId" = 'bs_13970' WHERE "productId" = 'p_0bab23f9acb64207bd47' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13970' AND a."id" = 'p_0bab23f9acb64207bd47' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47');
DELETE FROM "Product" WHERE "id" = 'p_0bab23f9acb64207bd47' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0bab23f9acb64207bd47');

-- Dixlofos 200 g xaker → Дихлофос без запаха 200гр HACER
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2af63326a2c741779e29', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2af63326a2c741779e29' AND b."id" = 'zn_r6264'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2af63326a2c741779e29' AND y."productId" = 'zn_r6264') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6264' WHERE "productId" = 'p_2af63326a2c741779e29' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29');
UPDATE "PriceHistory" SET "productId" = 'zn_r6264' WHERE "productId" = 'p_2af63326a2c741779e29' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6264', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2af63326a2c741779e29' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2af63326a2c741779e29' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6264');
UPDATE "CartItem" SET "productId" = 'zn_r6264' WHERE "productId" = 'p_2af63326a2c741779e29' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6264' AND a."id" = 'p_2af63326a2c741779e29' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29');
DELETE FROM "Product" WHERE "id" = 'p_2af63326a2c741779e29' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2af63326a2c741779e29');

-- Pishloq Rash milk → rashmilk sir kalbasni
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2eea9755698f43a88458', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2eea9755698f43a88458' AND b."id" = 'an_13430'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2eea9755698f43a88458' AND y."productId" = 'an_13430') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13430' WHERE "productId" = 'p_2eea9755698f43a88458' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458');
UPDATE "PriceHistory" SET "productId" = 'an_13430' WHERE "productId" = 'p_2eea9755698f43a88458' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13430', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2eea9755698f43a88458' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2eea9755698f43a88458' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13430');
UPDATE "CartItem" SET "productId" = 'an_13430' WHERE "productId" = 'p_2eea9755698f43a88458' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13430' AND a."id" = 'p_2eea9755698f43a88458' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458');
DELETE FROM "Product" WHERE "id" = 'p_2eea9755698f43a88458' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2eea9755698f43a88458');

-- Limoo Mojito 1.0 L → Limoo sof moxito, мохито таъмли пэт бутилка 1 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_32f5fdcac41146d5832a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_32f5fdcac41146d5832a' AND b."id" = 'zn_r2809'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_32f5fdcac41146d5832a' AND y."productId" = 'zn_r2809') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2809' WHERE "productId" = 'p_32f5fdcac41146d5832a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a');
UPDATE "PriceHistory" SET "productId" = 'zn_r2809' WHERE "productId" = 'p_32f5fdcac41146d5832a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2809', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_32f5fdcac41146d5832a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_32f5fdcac41146d5832a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2809');
UPDATE "CartItem" SET "productId" = 'zn_r2809' WHERE "productId" = 'p_32f5fdcac41146d5832a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2809' AND a."id" = 'p_32f5fdcac41146d5832a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a');
DELETE FROM "Product" WHERE "id" = 'p_32f5fdcac41146d5832a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32f5fdcac41146d5832a');

-- Muzqaymoq fiks 100 g → FIX marojna
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_51fccd24566d49ffae40', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_51fccd24566d49ffae40' AND b."id" = 'zn_r2248'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_51fccd24566d49ffae40' AND y."productId" = 'zn_r2248') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2248' WHERE "productId" = 'p_51fccd24566d49ffae40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40');
UPDATE "PriceHistory" SET "productId" = 'zn_r2248' WHERE "productId" = 'p_51fccd24566d49ffae40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2248', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_51fccd24566d49ffae40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_51fccd24566d49ffae40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2248');
UPDATE "CartItem" SET "productId" = 'zn_r2248' WHERE "productId" = 'p_51fccd24566d49ffae40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2248' AND a."id" = 'p_51fccd24566d49ffae40' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40');
DELETE FROM "Product" WHERE "id" = 'p_51fccd24566d49ffae40' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_51fccd24566d49ffae40');

-- Perfetto sovun 150 g → Мыло Перфетто Хан, 150 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9746210fdf434836a287', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9746210fdf434836a287' AND b."id" = 'zl_18495'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9746210fdf434836a287' AND y."productId" = 'zl_18495') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18495' WHERE "productId" = 'p_9746210fdf434836a287' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287');
UPDATE "PriceHistory" SET "productId" = 'zl_18495' WHERE "productId" = 'p_9746210fdf434836a287' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18495', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9746210fdf434836a287' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9746210fdf434836a287' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18495');
UPDATE "CartItem" SET "productId" = 'zl_18495' WHERE "productId" = 'p_9746210fdf434836a287' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18495' AND a."id" = 'p_9746210fdf434836a287' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287');
DELETE FROM "Product" WHERE "id" = 'p_9746210fdf434836a287' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9746210fdf434836a287');

-- Nescafe ise 11.5 g → nescafe ise multipack
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9882b68945714926a3ce', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9882b68945714926a3ce' AND b."id" = 'an_21604'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9882b68945714926a3ce' AND y."productId" = 'an_21604') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21604' WHERE "productId" = 'p_9882b68945714926a3ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce');
UPDATE "PriceHistory" SET "productId" = 'an_21604' WHERE "productId" = 'p_9882b68945714926a3ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21604', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9882b68945714926a3ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9882b68945714926a3ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21604');
UPDATE "CartItem" SET "productId" = 'an_21604' WHERE "productId" = 'p_9882b68945714926a3ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21604' AND a."id" = 'p_9882b68945714926a3ce' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce');
DELETE FROM "Product" WHERE "id" = 'p_9882b68945714926a3ce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9882b68945714926a3ce');

-- Ketchup maxiyev 500 g → Кетчуп Махеевь Татарский 500 г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_870e4664e87c40a4a188', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_870e4664e87c40a4a188' AND b."id" = 'an_14112'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_870e4664e87c40a4a188' AND y."productId" = 'an_14112') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14112' WHERE "productId" = 'p_870e4664e87c40a4a188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188');
UPDATE "PriceHistory" SET "productId" = 'an_14112' WHERE "productId" = 'p_870e4664e87c40a4a188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14112', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_870e4664e87c40a4a188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_870e4664e87c40a4a188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14112');
UPDATE "CartItem" SET "productId" = 'an_14112' WHERE "productId" = 'p_870e4664e87c40a4a188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14112' AND a."id" = 'p_870e4664e87c40a4a188' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188');
DELETE FROM "Product" WHERE "id" = 'p_870e4664e87c40a4a188' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_870e4664e87c40a4a188');

-- Qurut 150 g Ermak → Ermak қурт қатиқли 150 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_736f108307f54117a8fc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_736f108307f54117a8fc' AND b."id" = 'zl_21735'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_736f108307f54117a8fc' AND y."productId" = 'zl_21735') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21735' WHERE "productId" = 'p_736f108307f54117a8fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc');
UPDATE "PriceHistory" SET "productId" = 'zl_21735' WHERE "productId" = 'p_736f108307f54117a8fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21735', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_736f108307f54117a8fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_736f108307f54117a8fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21735');
UPDATE "CartItem" SET "productId" = 'zl_21735' WHERE "productId" = 'p_736f108307f54117a8fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21735' AND a."id" = 'p_736f108307f54117a8fc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc');
DELETE FROM "Product" WHERE "id" = 'p_736f108307f54117a8fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_736f108307f54117a8fc');

-- Tropic 1 L → Tropic, Киви, ПЭТ бутилка 1,0 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b3049f7cbf574f28910d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b3049f7cbf574f28910d' AND b."id" = 'zl_11340'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b3049f7cbf574f28910d' AND y."productId" = 'zl_11340') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11340' WHERE "productId" = 'p_b3049f7cbf574f28910d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d');
UPDATE "PriceHistory" SET "productId" = 'zl_11340' WHERE "productId" = 'p_b3049f7cbf574f28910d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11340', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b3049f7cbf574f28910d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b3049f7cbf574f28910d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11340');
UPDATE "CartItem" SET "productId" = 'zl_11340' WHERE "productId" = 'p_b3049f7cbf574f28910d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11340' AND a."id" = 'p_b3049f7cbf574f28910d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d');
DELETE FROM "Product" WHERE "id" = 'p_b3049f7cbf574f28910d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b3049f7cbf574f28910d');

-- Savushkin sirok 40 g → Сырок Савушкин шоколад 40г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c71ee38cc85d437ebed5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c71ee38cc85d437ebed5' AND b."id" = 'an_18987'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c71ee38cc85d437ebed5' AND y."productId" = 'an_18987') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18987' WHERE "productId" = 'p_c71ee38cc85d437ebed5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5');
UPDATE "PriceHistory" SET "productId" = 'an_18987' WHERE "productId" = 'p_c71ee38cc85d437ebed5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18987', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c71ee38cc85d437ebed5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c71ee38cc85d437ebed5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18987');
UPDATE "CartItem" SET "productId" = 'an_18987' WHERE "productId" = 'p_c71ee38cc85d437ebed5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18987' AND a."id" = 'p_c71ee38cc85d437ebed5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5');
DELETE FROM "Product" WHERE "id" = 'p_c71ee38cc85d437ebed5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c71ee38cc85d437ebed5');

-- Paxta yog' zoloto 4.2 kg → Золотая корона масло хлопковое 4,2кг
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_55fdbaee3c4542418528', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_55fdbaee3c4542418528' AND b."id" = 'bs_20636'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_55fdbaee3c4542418528' AND y."productId" = 'bs_20636') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20636' WHERE "productId" = 'p_55fdbaee3c4542418528' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528');
UPDATE "PriceHistory" SET "productId" = 'bs_20636' WHERE "productId" = 'p_55fdbaee3c4542418528' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20636', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_55fdbaee3c4542418528' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_55fdbaee3c4542418528' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20636');
UPDATE "CartItem" SET "productId" = 'bs_20636' WHERE "productId" = 'p_55fdbaee3c4542418528' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20636' AND a."id" = 'p_55fdbaee3c4542418528' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528');
DELETE FROM "Product" WHERE "id" = 'p_55fdbaee3c4542418528' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_55fdbaee3c4542418528');

-- Pista → Pista Dulana
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8d091cb459bc40ecae37', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8d091cb459bc40ecae37' AND b."id" = 'an_12926'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8d091cb459bc40ecae37' AND y."productId" = 'an_12926') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12926' WHERE "productId" = 'p_8d091cb459bc40ecae37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37');
UPDATE "PriceHistory" SET "productId" = 'an_12926' WHERE "productId" = 'p_8d091cb459bc40ecae37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_12926', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8d091cb459bc40ecae37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8d091cb459bc40ecae37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12926');
UPDATE "CartItem" SET "productId" = 'an_12926' WHERE "productId" = 'p_8d091cb459bc40ecae37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12926' AND a."id" = 'p_8d091cb459bc40ecae37' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37');
DELETE FROM "Product" WHERE "id" = 'p_8d091cb459bc40ecae37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8d091cb459bc40ecae37');

-- Old spays shampun 400 g → Old Spice Шампунь 400мл
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8f80901e0cc74696a4bc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8f80901e0cc74696a4bc' AND b."id" = 'zn_r4429'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8f80901e0cc74696a4bc' AND y."productId" = 'zn_r4429') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4429' WHERE "productId" = 'p_8f80901e0cc74696a4bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc');
UPDATE "PriceHistory" SET "productId" = 'zn_r4429' WHERE "productId" = 'p_8f80901e0cc74696a4bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4429', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8f80901e0cc74696a4bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8f80901e0cc74696a4bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4429');
UPDATE "CartItem" SET "productId" = 'zn_r4429' WHERE "productId" = 'p_8f80901e0cc74696a4bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4429' AND a."id" = 'p_8f80901e0cc74696a4bc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc');
DELETE FROM "Product" WHERE "id" = 'p_8f80901e0cc74696a4bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f80901e0cc74696a4bc');

-- Dobroflot 245 g → Dobroflot shiprot
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9fe062bb1ba9486b886e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9fe062bb1ba9486b886e' AND b."id" = 'zl_20609'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9fe062bb1ba9486b886e' AND y."productId" = 'zl_20609') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20609' WHERE "productId" = 'p_9fe062bb1ba9486b886e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e');
UPDATE "PriceHistory" SET "productId" = 'zl_20609' WHERE "productId" = 'p_9fe062bb1ba9486b886e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20609', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9fe062bb1ba9486b886e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9fe062bb1ba9486b886e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20609');
UPDATE "CartItem" SET "productId" = 'zl_20609' WHERE "productId" = 'p_9fe062bb1ba9486b886e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20609' AND a."id" = 'p_9fe062bb1ba9486b886e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e');
DELETE FROM "Product" WHERE "id" = 'p_9fe062bb1ba9486b886e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9fe062bb1ba9486b886e');

-- Aos 900 g → AOS, Концентрат, 900 мл
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8e429a9f2abf46e682fe', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8e429a9f2abf46e682fe' AND b."id" = 'an_23229'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8e429a9f2abf46e682fe' AND y."productId" = 'an_23229') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23229' WHERE "productId" = 'p_8e429a9f2abf46e682fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe');
UPDATE "PriceHistory" SET "productId" = 'an_23229' WHERE "productId" = 'p_8e429a9f2abf46e682fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23229', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8e429a9f2abf46e682fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8e429a9f2abf46e682fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23229');
UPDATE "CartItem" SET "productId" = 'an_23229' WHERE "productId" = 'p_8e429a9f2abf46e682fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23229' AND a."id" = 'p_8e429a9f2abf46e682fe' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe');
DELETE FROM "Product" WHERE "id" = 'p_8e429a9f2abf46e682fe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8e429a9f2abf46e682fe');

-- Sardoba tomat 1 L → Томат сардоба 1000 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_38c378d1a243422b8294', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_38c378d1a243422b8294' AND b."id" = 'zl_12501'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_38c378d1a243422b8294' AND y."productId" = 'zl_12501') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12501' WHERE "productId" = 'p_38c378d1a243422b8294' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294');
UPDATE "PriceHistory" SET "productId" = 'zl_12501' WHERE "productId" = 'p_38c378d1a243422b8294' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12501', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_38c378d1a243422b8294' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_38c378d1a243422b8294' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12501');
UPDATE "CartItem" SET "productId" = 'zl_12501' WHERE "productId" = 'p_38c378d1a243422b8294' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12501' AND a."id" = 'p_38c378d1a243422b8294' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294');
DELETE FROM "Product" WHERE "id" = 'p_38c378d1a243422b8294' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_38c378d1a243422b8294');

-- Konfetlar trokler → Shokoladnaya konfet ''Trocler'' 0.5kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e7e7435ac75b44879021', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e7e7435ac75b44879021' AND b."id" = 'an_20484'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e7e7435ac75b44879021' AND y."productId" = 'an_20484') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20484' WHERE "productId" = 'p_e7e7435ac75b44879021' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021');
UPDATE "PriceHistory" SET "productId" = 'an_20484' WHERE "productId" = 'p_e7e7435ac75b44879021' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20484', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e7e7435ac75b44879021' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e7e7435ac75b44879021' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20484');
UPDATE "CartItem" SET "productId" = 'an_20484' WHERE "productId" = 'p_e7e7435ac75b44879021' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20484' AND a."id" = 'p_e7e7435ac75b44879021' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021');
DELETE FROM "Product" WHERE "id" = 'p_e7e7435ac75b44879021' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e7e7435ac75b44879021');

-- Paxlava → Ragalik paxlava
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b12a54f352c74a458c16', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b12a54f352c74a458c16' AND b."id" = 'bs_20780'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b12a54f352c74a458c16' AND y."productId" = 'bs_20780') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20780' WHERE "productId" = 'p_b12a54f352c74a458c16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16');
UPDATE "PriceHistory" SET "productId" = 'bs_20780' WHERE "productId" = 'p_b12a54f352c74a458c16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20780', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b12a54f352c74a458c16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b12a54f352c74a458c16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20780');
UPDATE "CartItem" SET "productId" = 'bs_20780' WHERE "productId" = 'p_b12a54f352c74a458c16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20780' AND a."id" = 'p_b12a54f352c74a458c16' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16');
DELETE FROM "Product" WHERE "id" = 'p_b12a54f352c74a458c16' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b12a54f352c74a458c16');

-- Pishloq xanskiy → Xanskiy/aksut sir kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6a5af2f206d445a8b96a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6a5af2f206d445a8b96a' AND b."id" = 'zl_21103'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6a5af2f206d445a8b96a' AND y."productId" = 'zl_21103') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21103' WHERE "productId" = 'p_6a5af2f206d445a8b96a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a');
UPDATE "PriceHistory" SET "productId" = 'zl_21103' WHERE "productId" = 'p_6a5af2f206d445a8b96a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21103', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6a5af2f206d445a8b96a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6a5af2f206d445a8b96a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21103');
UPDATE "CartItem" SET "productId" = 'zl_21103' WHERE "productId" = 'p_6a5af2f206d445a8b96a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21103' AND a."id" = 'p_6a5af2f206d445a8b96a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a');
DELETE FROM "Product" WHERE "id" = 'p_6a5af2f206d445a8b96a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6a5af2f206d445a8b96a');

-- Tango vafli panda → PANDA VAFLI TANGO SHOKO KG
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_53d41c6c22364a2fb15b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_53d41c6c22364a2fb15b' AND b."id" = 'an_14609'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_53d41c6c22364a2fb15b' AND y."productId" = 'an_14609') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14609' WHERE "productId" = 'p_53d41c6c22364a2fb15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b');
UPDATE "PriceHistory" SET "productId" = 'an_14609' WHERE "productId" = 'p_53d41c6c22364a2fb15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14609', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_53d41c6c22364a2fb15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_53d41c6c22364a2fb15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14609');
UPDATE "CartItem" SET "productId" = 'an_14609' WHERE "productId" = 'p_53d41c6c22364a2fb15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14609' AND a."id" = 'p_53d41c6c22364a2fb15b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b');
DELETE FROM "Product" WHERE "id" = 'p_53d41c6c22364a2fb15b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_53d41c6c22364a2fb15b');

-- Garnier mineral 150 ml → Garnier mineral antiperspirant 150ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_826654dabe8f4f668ef6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_826654dabe8f4f668ef6' AND b."id" = 'zn_r3031'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_826654dabe8f4f668ef6' AND y."productId" = 'zn_r3031') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3031' WHERE "productId" = 'p_826654dabe8f4f668ef6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6');
UPDATE "PriceHistory" SET "productId" = 'zn_r3031' WHERE "productId" = 'p_826654dabe8f4f668ef6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3031', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_826654dabe8f4f668ef6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_826654dabe8f4f668ef6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3031');
UPDATE "CartItem" SET "productId" = 'zn_r3031' WHERE "productId" = 'p_826654dabe8f4f668ef6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3031' AND a."id" = 'p_826654dabe8f4f668ef6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6');
DELETE FROM "Product" WHERE "id" = 'p_826654dabe8f4f668ef6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_826654dabe8f4f668ef6');

-- Heinz 800 g ketchup → Heinz Томатный 800г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a52360bca2b242a492a9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a52360bca2b242a492a9' AND b."id" = 'zn_r5563'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a52360bca2b242a492a9' AND y."productId" = 'zn_r5563') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5563' WHERE "productId" = 'p_a52360bca2b242a492a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9');
UPDATE "PriceHistory" SET "productId" = 'zn_r5563' WHERE "productId" = 'p_a52360bca2b242a492a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5563', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a52360bca2b242a492a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a52360bca2b242a492a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5563');
UPDATE "CartItem" SET "productId" = 'zn_r5563' WHERE "productId" = 'p_a52360bca2b242a492a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5563' AND a."id" = 'p_a52360bca2b242a492a9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9');
DELETE FROM "Product" WHERE "id" = 'p_a52360bca2b242a492a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a52360bca2b242a492a9');

-- Millennium rose 100 g → Millenium Rose
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f4a6292ed84a41399473', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f4a6292ed84a41399473' AND b."id" = 'bs_10308'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f4a6292ed84a41399473' AND y."productId" = 'bs_10308') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10308' WHERE "productId" = 'p_f4a6292ed84a41399473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473');
UPDATE "PriceHistory" SET "productId" = 'bs_10308' WHERE "productId" = 'p_f4a6292ed84a41399473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10308', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f4a6292ed84a41399473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f4a6292ed84a41399473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10308');
UPDATE "CartItem" SET "productId" = 'bs_10308' WHERE "productId" = 'p_f4a6292ed84a41399473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10308' AND a."id" = 'p_f4a6292ed84a41399473' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473');
DELETE FROM "Product" WHERE "id" = 'p_f4a6292ed84a41399473' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f4a6292ed84a41399473');

-- Tala lux 2.4 L → Tala Lux Kandisaner
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_860236c232c141a7bf88', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_860236c232c141a7bf88' AND b."id" = 'zn_r599'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_860236c232c141a7bf88' AND y."productId" = 'zn_r599') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r599' WHERE "productId" = 'p_860236c232c141a7bf88' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88');
UPDATE "PriceHistory" SET "productId" = 'zn_r599' WHERE "productId" = 'p_860236c232c141a7bf88' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r599', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_860236c232c141a7bf88' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_860236c232c141a7bf88' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r599');
UPDATE "CartItem" SET "productId" = 'zn_r599' WHERE "productId" = 'p_860236c232c141a7bf88' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r599' AND a."id" = 'p_860236c232c141a7bf88' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88');
DELETE FROM "Product" WHERE "id" = 'p_860236c232c141a7bf88' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_860236c232c141a7bf88');

-- Trubochka shokoladli → mavis trubichka choko
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d25efc748ba04413b254', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d25efc748ba04413b254' AND b."id" = 'bs_12296'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d25efc748ba04413b254' AND y."productId" = 'bs_12296') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12296' WHERE "productId" = 'p_d25efc748ba04413b254' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254');
UPDATE "PriceHistory" SET "productId" = 'bs_12296' WHERE "productId" = 'p_d25efc748ba04413b254' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12296', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d25efc748ba04413b254' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d25efc748ba04413b254' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12296');
UPDATE "CartItem" SET "productId" = 'bs_12296' WHERE "productId" = 'p_d25efc748ba04413b254' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12296' AND a."id" = 'p_d25efc748ba04413b254' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254');
DELETE FROM "Product" WHERE "id" = 'p_d25efc748ba04413b254' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d25efc748ba04413b254');

-- Kaija kilka → Kaija ёғли 240 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_cfc701a428b349548998', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_cfc701a428b349548998' AND b."id" = 'zl_22192'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_cfc701a428b349548998' AND y."productId" = 'zl_22192') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22192' WHERE "productId" = 'p_cfc701a428b349548998' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998');
UPDATE "PriceHistory" SET "productId" = 'zl_22192' WHERE "productId" = 'p_cfc701a428b349548998' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22192', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_cfc701a428b349548998' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_cfc701a428b349548998' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22192');
UPDATE "CartItem" SET "productId" = 'zl_22192' WHERE "productId" = 'p_cfc701a428b349548998' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22192' AND a."id" = 'p_cfc701a428b349548998' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998');
DELETE FROM "Product" WHERE "id" = 'p_cfc701a428b349548998' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_cfc701a428b349548998');

-- Karbon balzam 930 ml → Carbon, Сочларни ювиш учун бальзам, ПЭТ бутилка 930 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_80ca4887dfea42769c99', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_80ca4887dfea42769c99' AND b."id" = 'zl_12848'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_80ca4887dfea42769c99' AND y."productId" = 'zl_12848') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12848' WHERE "productId" = 'p_80ca4887dfea42769c99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99');
UPDATE "PriceHistory" SET "productId" = 'zl_12848' WHERE "productId" = 'p_80ca4887dfea42769c99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12848', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_80ca4887dfea42769c99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_80ca4887dfea42769c99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12848');
UPDATE "CartItem" SET "productId" = 'zl_12848' WHERE "productId" = 'p_80ca4887dfea42769c99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12848' AND a."id" = 'p_80ca4887dfea42769c99' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99');
DELETE FROM "Product" WHERE "id" = 'p_80ca4887dfea42769c99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80ca4887dfea42769c99');

-- Shvabra → Shvabra lattali
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3cd1f2f41286422e93ff', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3cd1f2f41286422e93ff' AND b."id" = 'an_17712'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3cd1f2f41286422e93ff' AND y."productId" = 'an_17712') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17712' WHERE "productId" = 'p_3cd1f2f41286422e93ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff');
UPDATE "PriceHistory" SET "productId" = 'an_17712' WHERE "productId" = 'p_3cd1f2f41286422e93ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17712', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3cd1f2f41286422e93ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3cd1f2f41286422e93ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17712');
UPDATE "CartItem" SET "productId" = 'an_17712' WHERE "productId" = 'p_3cd1f2f41286422e93ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17712' AND a."id" = 'p_3cd1f2f41286422e93ff' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff');
DELETE FROM "Product" WHERE "id" = 'p_3cd1f2f41286422e93ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cd1f2f41286422e93ff');

-- Lukum → Rahat lukum 250 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4161b5d777fb4247b04e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4161b5d777fb4247b04e' AND b."id" = 'zl_21085'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4161b5d777fb4247b04e' AND y."productId" = 'zl_21085') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21085' WHERE "productId" = 'p_4161b5d777fb4247b04e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e');
UPDATE "PriceHistory" SET "productId" = 'zl_21085' WHERE "productId" = 'p_4161b5d777fb4247b04e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21085', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4161b5d777fb4247b04e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4161b5d777fb4247b04e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21085');
UPDATE "CartItem" SET "productId" = 'zl_21085' WHERE "productId" = 'p_4161b5d777fb4247b04e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21085' AND a."id" = 'p_4161b5d777fb4247b04e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e');
DELETE FROM "Product" WHERE "id" = 'p_4161b5d777fb4247b04e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4161b5d777fb4247b04e');

-- Today kruassan → TODAY CROISSANT MULTIPACK 6SHT
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_ebaf9fe1ca9440809dfa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ebaf9fe1ca9440809dfa' AND b."id" = 'bs_11556'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ebaf9fe1ca9440809dfa' AND y."productId" = 'bs_11556') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11556' WHERE "productId" = 'p_ebaf9fe1ca9440809dfa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa');
UPDATE "PriceHistory" SET "productId" = 'bs_11556' WHERE "productId" = 'p_ebaf9fe1ca9440809dfa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11556', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ebaf9fe1ca9440809dfa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ebaf9fe1ca9440809dfa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11556');
UPDATE "CartItem" SET "productId" = 'bs_11556' WHERE "productId" = 'p_ebaf9fe1ca9440809dfa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11556' AND a."id" = 'p_ebaf9fe1ca9440809dfa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa');
DELETE FROM "Product" WHERE "id" = 'p_ebaf9fe1ca9440809dfa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ebaf9fe1ca9440809dfa');

-- Pishloq eritilgan President 280 g → Сыр плавленый сливочный Президент, 280гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_14d72e8245f240798a48', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_14d72e8245f240798a48' AND b."id" = 'zn_r3512'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_14d72e8245f240798a48' AND y."productId" = 'zn_r3512') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3512' WHERE "productId" = 'p_14d72e8245f240798a48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48');
UPDATE "PriceHistory" SET "productId" = 'zn_r3512' WHERE "productId" = 'p_14d72e8245f240798a48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3512', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_14d72e8245f240798a48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_14d72e8245f240798a48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3512');
UPDATE "CartItem" SET "productId" = 'zn_r3512' WHERE "productId" = 'p_14d72e8245f240798a48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3512' AND a."id" = 'p_14d72e8245f240798a48' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48');
DELETE FROM "Product" WHERE "id" = 'p_14d72e8245f240798a48' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_14d72e8245f240798a48');

-- Sok Dobriy → Dobriy Sok 1 lt Assarti
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0ea77c168bc4428692b0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0ea77c168bc4428692b0' AND b."id" = 'an_13083'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0ea77c168bc4428692b0' AND y."productId" = 'an_13083') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13083' WHERE "productId" = 'p_0ea77c168bc4428692b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0');
UPDATE "PriceHistory" SET "productId" = 'an_13083' WHERE "productId" = 'p_0ea77c168bc4428692b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13083', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0ea77c168bc4428692b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0ea77c168bc4428692b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13083');
UPDATE "CartItem" SET "productId" = 'an_13083' WHERE "productId" = 'p_0ea77c168bc4428692b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13083' AND a."id" = 'p_0ea77c168bc4428692b0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0');
DELETE FROM "Product" WHERE "id" = 'p_0ea77c168bc4428692b0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ea77c168bc4428692b0');

-- Makfa mannaya yorma 700 g → Makfa, mannaya krupa 700 гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a8d2866559c1496e9723', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a8d2866559c1496e9723' AND b."id" = 'zn_r7310'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a8d2866559c1496e9723' AND y."productId" = 'zn_r7310') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7310' WHERE "productId" = 'p_a8d2866559c1496e9723' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723');
UPDATE "PriceHistory" SET "productId" = 'zn_r7310' WHERE "productId" = 'p_a8d2866559c1496e9723' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7310', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a8d2866559c1496e9723' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a8d2866559c1496e9723' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7310');
UPDATE "CartItem" SET "productId" = 'zn_r7310' WHERE "productId" = 'p_a8d2866559c1496e9723' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7310' AND a."id" = 'p_a8d2866559c1496e9723' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723');
DELETE FROM "Product" WHERE "id" = 'p_a8d2866559c1496e9723' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a8d2866559c1496e9723');

-- Lal anaar → Lal Anaar, апельсинли пэт бутилка 1 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4341863ef89c41bd8067', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4341863ef89c41bd8067' AND b."id" = 'an_22917'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4341863ef89c41bd8067' AND y."productId" = 'an_22917') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22917' WHERE "productId" = 'p_4341863ef89c41bd8067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067');
UPDATE "PriceHistory" SET "productId" = 'an_22917' WHERE "productId" = 'p_4341863ef89c41bd8067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22917', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4341863ef89c41bd8067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4341863ef89c41bd8067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22917');
UPDATE "CartItem" SET "productId" = 'an_22917' WHERE "productId" = 'p_4341863ef89c41bd8067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22917' AND a."id" = 'p_4341863ef89c41bd8067' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067');
DELETE FROM "Product" WHERE "id" = 'p_4341863ef89c41bd8067' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4341863ef89c41bd8067');

-- Komilfo 102 g → Комильфо фиствшка 102gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7c1d37d6419e4f63809b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7c1d37d6419e4f63809b' AND b."id" = 'an_23268'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7c1d37d6419e4f63809b' AND y."productId" = 'an_23268') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23268' WHERE "productId" = 'p_7c1d37d6419e4f63809b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b');
UPDATE "PriceHistory" SET "productId" = 'an_23268' WHERE "productId" = 'p_7c1d37d6419e4f63809b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23268', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7c1d37d6419e4f63809b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7c1d37d6419e4f63809b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23268');
UPDATE "CartItem" SET "productId" = 'an_23268' WHERE "productId" = 'p_7c1d37d6419e4f63809b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23268' AND a."id" = 'p_7c1d37d6419e4f63809b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b');
DELETE FROM "Product" WHERE "id" = 'p_7c1d37d6419e4f63809b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7c1d37d6419e4f63809b');

-- Zaytun figaro 340 g → FIGARO ZEYTUN ASSORTI
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_ab42fe0c7b184c59a68a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ab42fe0c7b184c59a68a' AND b."id" = 'an_15445'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ab42fe0c7b184c59a68a' AND y."productId" = 'an_15445') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15445' WHERE "productId" = 'p_ab42fe0c7b184c59a68a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a');
UPDATE "PriceHistory" SET "productId" = 'an_15445' WHERE "productId" = 'p_ab42fe0c7b184c59a68a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15445', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ab42fe0c7b184c59a68a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ab42fe0c7b184c59a68a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15445');
UPDATE "CartItem" SET "productId" = 'an_15445' WHERE "productId" = 'p_ab42fe0c7b184c59a68a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15445' AND a."id" = 'p_ab42fe0c7b184c59a68a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a');
DELETE FROM "Product" WHERE "id" = 'p_ab42fe0c7b184c59a68a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ab42fe0c7b184c59a68a');

-- Viko sok 1 L → Viko мультимева 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a86828f6196e41cbb98a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a86828f6196e41cbb98a' AND b."id" = 'zl_22268'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a86828f6196e41cbb98a' AND y."productId" = 'zl_22268') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22268' WHERE "productId" = 'p_a86828f6196e41cbb98a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a');
UPDATE "PriceHistory" SET "productId" = 'zl_22268' WHERE "productId" = 'p_a86828f6196e41cbb98a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22268', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a86828f6196e41cbb98a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a86828f6196e41cbb98a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22268');
UPDATE "CartItem" SET "productId" = 'zl_22268' WHERE "productId" = 'p_a86828f6196e41cbb98a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22268' AND a."id" = 'p_a86828f6196e41cbb98a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a');
DELETE FROM "Product" WHERE "id" = 'p_a86828f6196e41cbb98a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a86828f6196e41cbb98a');

-- Olma moldova → Olma Maldavan
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_49c2aa888d1c456ba369', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_49c2aa888d1c456ba369' AND b."id" = 'bs_13046'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_49c2aa888d1c456ba369' AND y."productId" = 'bs_13046') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13046' WHERE "productId" = 'p_49c2aa888d1c456ba369' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369');
UPDATE "PriceHistory" SET "productId" = 'bs_13046' WHERE "productId" = 'p_49c2aa888d1c456ba369' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13046', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_49c2aa888d1c456ba369' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_49c2aa888d1c456ba369' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13046');
UPDATE "CartItem" SET "productId" = 'bs_13046' WHERE "productId" = 'p_49c2aa888d1c456ba369' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13046' AND a."id" = 'p_49c2aa888d1c456ba369' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369');
DELETE FROM "Product" WHERE "id" = 'p_49c2aa888d1c456ba369' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_49c2aa888d1c456ba369');

-- Choy flecha 350 g → Чой флейча кора 350гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_22b807c51b6040ec9325', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_22b807c51b6040ec9325' AND b."id" = 'bs_11467'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_22b807c51b6040ec9325' AND y."productId" = 'bs_11467') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11467' WHERE "productId" = 'p_22b807c51b6040ec9325' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325');
UPDATE "PriceHistory" SET "productId" = 'bs_11467' WHERE "productId" = 'p_22b807c51b6040ec9325' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11467', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_22b807c51b6040ec9325' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_22b807c51b6040ec9325' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11467');
UPDATE "CartItem" SET "productId" = 'bs_11467' WHERE "productId" = 'p_22b807c51b6040ec9325' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11467' AND a."id" = 'p_22b807c51b6040ec9325' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325');
DELETE FROM "Product" WHERE "id" = 'p_22b807c51b6040ec9325' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_22b807c51b6040ec9325');

-- Protex sovun 150 g → Мыло Протекс алоэ, 150гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c6083018ceff4c77a7fa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c6083018ceff4c77a7fa' AND b."id" = 'zn_r3420'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c6083018ceff4c77a7fa' AND y."productId" = 'zn_r3420') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3420' WHERE "productId" = 'p_c6083018ceff4c77a7fa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa');
UPDATE "PriceHistory" SET "productId" = 'zn_r3420' WHERE "productId" = 'p_c6083018ceff4c77a7fa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3420', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c6083018ceff4c77a7fa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c6083018ceff4c77a7fa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3420');
UPDATE "CartItem" SET "productId" = 'zn_r3420' WHERE "productId" = 'p_c6083018ceff4c77a7fa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3420' AND a."id" = 'p_c6083018ceff4c77a7fa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa');
DELETE FROM "Product" WHERE "id" = 'p_c6083018ceff4c77a7fa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c6083018ceff4c77a7fa');

-- Dixlafos guard 200 g → Dxlafos Guard ultra
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_47c5c26caace41dfb46d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_47c5c26caace41dfb46d' AND b."id" = 'zn_r731'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_47c5c26caace41dfb46d' AND y."productId" = 'zn_r731') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r731' WHERE "productId" = 'p_47c5c26caace41dfb46d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d');
UPDATE "PriceHistory" SET "productId" = 'zn_r731' WHERE "productId" = 'p_47c5c26caace41dfb46d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r731', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_47c5c26caace41dfb46d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_47c5c26caace41dfb46d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r731');
UPDATE "CartItem" SET "productId" = 'zn_r731' WHERE "productId" = 'p_47c5c26caace41dfb46d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r731' AND a."id" = 'p_47c5c26caace41dfb46d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d');
DELETE FROM "Product" WHERE "id" = 'p_47c5c26caace41dfb46d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_47c5c26caace41dfb46d');

-- Pryanik chempion → CHEMPION PRAYNIK PACHKALIK 300GR
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6096f79e27b645d8a78b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6096f79e27b645d8a78b' AND b."id" = 'an_20251'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6096f79e27b645d8a78b' AND y."productId" = 'an_20251') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20251' WHERE "productId" = 'p_6096f79e27b645d8a78b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b');
UPDATE "PriceHistory" SET "productId" = 'an_20251' WHERE "productId" = 'p_6096f79e27b645d8a78b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20251', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6096f79e27b645d8a78b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6096f79e27b645d8a78b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20251');
UPDATE "CartItem" SET "productId" = 'an_20251' WHERE "productId" = 'p_6096f79e27b645d8a78b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20251' AND a."id" = 'p_6096f79e27b645d8a78b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b');
DELETE FROM "Product" WHERE "id" = 'p_6096f79e27b645d8a78b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6096f79e27b645d8a78b');

-- Biskolata munis 117 g → BISKOLATA MINIS VAFLYA  117 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0d23a11ea6cd4c2996c3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0d23a11ea6cd4c2996c3' AND b."id" = 'zn_r7115'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0d23a11ea6cd4c2996c3' AND y."productId" = 'zn_r7115') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7115' WHERE "productId" = 'p_0d23a11ea6cd4c2996c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3');
UPDATE "PriceHistory" SET "productId" = 'zn_r7115' WHERE "productId" = 'p_0d23a11ea6cd4c2996c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7115', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0d23a11ea6cd4c2996c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0d23a11ea6cd4c2996c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7115');
UPDATE "CartItem" SET "productId" = 'zn_r7115' WHERE "productId" = 'p_0d23a11ea6cd4c2996c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7115' AND a."id" = 'p_0d23a11ea6cd4c2996c3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3');
DELETE FROM "Product" WHERE "id" = 'p_0d23a11ea6cd4c2996c3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0d23a11ea6cd4c2996c3');

-- Alsafi kalbasniy pishloq → ALsafi kalbasnoy sir
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bf7f0c4844d243789f06', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bf7f0c4844d243789f06' AND b."id" = 'an_16248'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bf7f0c4844d243789f06' AND y."productId" = 'an_16248') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16248' WHERE "productId" = 'p_bf7f0c4844d243789f06' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06');
UPDATE "PriceHistory" SET "productId" = 'an_16248' WHERE "productId" = 'p_bf7f0c4844d243789f06' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16248', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bf7f0c4844d243789f06' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bf7f0c4844d243789f06' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16248');
UPDATE "CartItem" SET "productId" = 'an_16248' WHERE "productId" = 'p_bf7f0c4844d243789f06' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16248' AND a."id" = 'p_bf7f0c4844d243789f06' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06');
DELETE FROM "Product" WHERE "id" = 'p_bf7f0c4844d243789f06' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf7f0c4844d243789f06');

-- Bulichka mazza → MAZZA BULICHKALARI
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_703870bddaf24d178dbf', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_703870bddaf24d178dbf' AND b."id" = 'an_14924'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_703870bddaf24d178dbf' AND y."productId" = 'an_14924') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14924' WHERE "productId" = 'p_703870bddaf24d178dbf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf');
UPDATE "PriceHistory" SET "productId" = 'an_14924' WHERE "productId" = 'p_703870bddaf24d178dbf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14924', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_703870bddaf24d178dbf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_703870bddaf24d178dbf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14924');
UPDATE "CartItem" SET "productId" = 'an_14924' WHERE "productId" = 'p_703870bddaf24d178dbf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14924' AND a."id" = 'p_703870bddaf24d178dbf' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf');
DELETE FROM "Product" WHERE "id" = 'p_703870bddaf24d178dbf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_703870bddaf24d178dbf');

-- Pechenye kondi → Kondi pesochniy 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d5241efd0dcf457280bd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d5241efd0dcf457280bd' AND b."id" = 'zl_22047'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d5241efd0dcf457280bd' AND y."productId" = 'zl_22047') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22047' WHERE "productId" = 'p_d5241efd0dcf457280bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd');
UPDATE "PriceHistory" SET "productId" = 'zl_22047' WHERE "productId" = 'p_d5241efd0dcf457280bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22047', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d5241efd0dcf457280bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d5241efd0dcf457280bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22047');
UPDATE "CartItem" SET "productId" = 'zl_22047' WHERE "productId" = 'p_d5241efd0dcf457280bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22047' AND a."id" = 'p_d5241efd0dcf457280bd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd');
DELETE FROM "Product" WHERE "id" = 'p_d5241efd0dcf457280bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5241efd0dcf457280bd');

-- Nescafe chilled → Nescafe, Chilled Hazelnut пэт бутылка 0.22 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9f5deda8140e48379131', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9f5deda8140e48379131' AND b."id" = 'an_19481'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9f5deda8140e48379131' AND y."productId" = 'an_19481') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19481' WHERE "productId" = 'p_9f5deda8140e48379131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131');
UPDATE "PriceHistory" SET "productId" = 'an_19481' WHERE "productId" = 'p_9f5deda8140e48379131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19481', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9f5deda8140e48379131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9f5deda8140e48379131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19481');
UPDATE "CartItem" SET "productId" = 'an_19481' WHERE "productId" = 'p_9f5deda8140e48379131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19481' AND a."id" = 'p_9f5deda8140e48379131' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131');
DELETE FROM "Product" WHERE "id" = 'p_9f5deda8140e48379131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9f5deda8140e48379131');

-- Tag novvot → Tag novvot Oq
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3f263a1714bb4cdfa3f8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3f263a1714bb4cdfa3f8' AND b."id" = 'zl_16633'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3f263a1714bb4cdfa3f8' AND y."productId" = 'zl_16633') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16633' WHERE "productId" = 'p_3f263a1714bb4cdfa3f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8');
UPDATE "PriceHistory" SET "productId" = 'zl_16633' WHERE "productId" = 'p_3f263a1714bb4cdfa3f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16633', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3f263a1714bb4cdfa3f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3f263a1714bb4cdfa3f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16633');
UPDATE "CartItem" SET "productId" = 'zl_16633' WHERE "productId" = 'p_3f263a1714bb4cdfa3f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16633' AND a."id" = 'p_3f263a1714bb4cdfa3f8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8');
DELETE FROM "Product" WHERE "id" = 'p_3f263a1714bb4cdfa3f8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3f263a1714bb4cdfa3f8');

-- Prima pampers 4 → Prima 4
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_98667371c622480a90bc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_98667371c622480a90bc' AND b."id" = 'zl_12623'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_98667371c622480a90bc' AND y."productId" = 'zl_12623') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12623' WHERE "productId" = 'p_98667371c622480a90bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc');
UPDATE "PriceHistory" SET "productId" = 'zl_12623' WHERE "productId" = 'p_98667371c622480a90bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12623', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_98667371c622480a90bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_98667371c622480a90bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12623');
UPDATE "CartItem" SET "productId" = 'zl_12623' WHERE "productId" = 'p_98667371c622480a90bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12623' AND a."id" = 'p_98667371c622480a90bc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc');
DELETE FROM "Product" WHERE "id" = 'p_98667371c622480a90bc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98667371c622480a90bc');

-- Floria tualet qog'ozi → флориа туалет когози
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_80a3c61c61b94fb484a5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_80a3c61c61b94fb484a5' AND b."id" = 'an_23336'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_80a3c61c61b94fb484a5' AND y."productId" = 'an_23336') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23336' WHERE "productId" = 'p_80a3c61c61b94fb484a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5');
UPDATE "PriceHistory" SET "productId" = 'an_23336' WHERE "productId" = 'p_80a3c61c61b94fb484a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23336', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_80a3c61c61b94fb484a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_80a3c61c61b94fb484a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23336');
UPDATE "CartItem" SET "productId" = 'an_23336' WHERE "productId" = 'p_80a3c61c61b94fb484a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23336' AND a."id" = 'p_80a3c61c61b94fb484a5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5');
DELETE FROM "Product" WHERE "id" = 'p_80a3c61c61b94fb484a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_80a3c61c61b94fb484a5');

-- Skazka kichik → SKAZKI Paxlava kichi
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8f9ae4b8aa6e4e1abe1b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8f9ae4b8aa6e4e1abe1b' AND b."id" = 'an_15768'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8f9ae4b8aa6e4e1abe1b' AND y."productId" = 'an_15768') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15768' WHERE "productId" = 'p_8f9ae4b8aa6e4e1abe1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b');
UPDATE "PriceHistory" SET "productId" = 'an_15768' WHERE "productId" = 'p_8f9ae4b8aa6e4e1abe1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15768', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8f9ae4b8aa6e4e1abe1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8f9ae4b8aa6e4e1abe1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15768');
UPDATE "CartItem" SET "productId" = 'an_15768' WHERE "productId" = 'p_8f9ae4b8aa6e4e1abe1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15768' AND a."id" = 'p_8f9ae4b8aa6e4e1abe1b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b');
DELETE FROM "Product" WHERE "id" = 'p_8f9ae4b8aa6e4e1abe1b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8f9ae4b8aa6e4e1abe1b');

-- Kuddus pay → QUDDUS PIE kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a23864a4513c4758b360', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a23864a4513c4758b360' AND b."id" = 'an_14481'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a23864a4513c4758b360' AND y."productId" = 'an_14481') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14481' WHERE "productId" = 'p_a23864a4513c4758b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360');
UPDATE "PriceHistory" SET "productId" = 'an_14481' WHERE "productId" = 'p_a23864a4513c4758b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14481', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a23864a4513c4758b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a23864a4513c4758b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14481');
UPDATE "CartItem" SET "productId" = 'an_14481' WHERE "productId" = 'p_a23864a4513c4758b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14481' AND a."id" = 'p_a23864a4513c4758b360' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360');
DELETE FROM "Product" WHERE "id" = 'p_a23864a4513c4758b360' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a23864a4513c4758b360');

-- Sersuv dalina → Сочная долина 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e9e36e04ccea4fcea912', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e9e36e04ccea4fcea912' AND b."id" = 'zl_22270'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e9e36e04ccea4fcea912' AND y."productId" = 'zl_22270') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22270' WHERE "productId" = 'p_e9e36e04ccea4fcea912' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912');
UPDATE "PriceHistory" SET "productId" = 'zl_22270' WHERE "productId" = 'p_e9e36e04ccea4fcea912' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22270', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e9e36e04ccea4fcea912' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e9e36e04ccea4fcea912' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22270');
UPDATE "CartItem" SET "productId" = 'zl_22270' WHERE "productId" = 'p_e9e36e04ccea4fcea912' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22270' AND a."id" = 'p_e9e36e04ccea4fcea912' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912');
DELETE FROM "Product" WHERE "id" = 'p_e9e36e04ccea4fcea912' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e9e36e04ccea4fcea912');

-- Old spays sprey 150 ml → OLD SPICE 150ML SIPRE
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_91e32ac688a44b42956d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_91e32ac688a44b42956d' AND b."id" = 'zn_r3217'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_91e32ac688a44b42956d' AND y."productId" = 'zn_r3217') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3217' WHERE "productId" = 'p_91e32ac688a44b42956d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d');
UPDATE "PriceHistory" SET "productId" = 'zn_r3217' WHERE "productId" = 'p_91e32ac688a44b42956d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3217', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_91e32ac688a44b42956d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_91e32ac688a44b42956d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3217');
UPDATE "CartItem" SET "productId" = 'zn_r3217' WHERE "productId" = 'p_91e32ac688a44b42956d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3217' AND a."id" = 'p_91e32ac688a44b42956d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d');
DELETE FROM "Product" WHERE "id" = 'p_91e32ac688a44b42956d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_91e32ac688a44b42956d');

-- Chistin gel 750 g → Chistin Гель для Сантехника 750 ml Средство санитарно-гигиеническое
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1a0daafa60e84e1a9d8f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1a0daafa60e84e1a9d8f' AND b."id" = 'zl_15331'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1a0daafa60e84e1a9d8f' AND y."productId" = 'zl_15331') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15331' WHERE "productId" = 'p_1a0daafa60e84e1a9d8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f');
UPDATE "PriceHistory" SET "productId" = 'zl_15331' WHERE "productId" = 'p_1a0daafa60e84e1a9d8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_15331', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1a0daafa60e84e1a9d8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1a0daafa60e84e1a9d8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15331');
UPDATE "CartItem" SET "productId" = 'zl_15331' WHERE "productId" = 'p_1a0daafa60e84e1a9d8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15331' AND a."id" = 'p_1a0daafa60e84e1a9d8f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f');
DELETE FROM "Product" WHERE "id" = 'p_1a0daafa60e84e1a9d8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1a0daafa60e84e1a9d8f');

-- Semichka 200 g Ermak → Ermak 200 g Tuzli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_17507391ccd841eaae5f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_17507391ccd841eaae5f' AND b."id" = 'zl_13732'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_17507391ccd841eaae5f' AND y."productId" = 'zl_13732') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13732' WHERE "productId" = 'p_17507391ccd841eaae5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f');
UPDATE "PriceHistory" SET "productId" = 'zl_13732' WHERE "productId" = 'p_17507391ccd841eaae5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13732', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_17507391ccd841eaae5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_17507391ccd841eaae5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13732');
UPDATE "CartItem" SET "productId" = 'zl_13732' WHERE "productId" = 'p_17507391ccd841eaae5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13732' AND a."id" = 'p_17507391ccd841eaae5f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f');
DELETE FROM "Product" WHERE "id" = 'p_17507391ccd841eaae5f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_17507391ccd841eaae5f');

-- Sut bon debut 900 g → Bon debut сгущонное молоко ведро
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6673642ff23e433d8bc5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6673642ff23e433d8bc5' AND b."id" = 'bs_11089'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6673642ff23e433d8bc5' AND y."productId" = 'bs_11089') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_11089' WHERE "productId" = 'p_6673642ff23e433d8bc5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5');
UPDATE "PriceHistory" SET "productId" = 'bs_11089' WHERE "productId" = 'p_6673642ff23e433d8bc5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_11089', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6673642ff23e433d8bc5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6673642ff23e433d8bc5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_11089');
UPDATE "CartItem" SET "productId" = 'bs_11089' WHERE "productId" = 'p_6673642ff23e433d8bc5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_11089' AND a."id" = 'p_6673642ff23e433d8bc5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5');
DELETE FROM "Product" WHERE "id" = 'p_6673642ff23e433d8bc5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6673642ff23e433d8bc5');

-- Shampun Duru → DURU ШАМПУНЬ ДЛЯ ВОЛОС 600 МЛ
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_77181b61b998485e95ba', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_77181b61b998485e95ba' AND b."id" = 'bs_10418'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_77181b61b998485e95ba' AND y."productId" = 'bs_10418') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10418' WHERE "productId" = 'p_77181b61b998485e95ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba');
UPDATE "PriceHistory" SET "productId" = 'bs_10418' WHERE "productId" = 'p_77181b61b998485e95ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10418', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_77181b61b998485e95ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_77181b61b998485e95ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10418');
UPDATE "CartItem" SET "productId" = 'bs_10418' WHERE "productId" = 'p_77181b61b998485e95ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10418' AND a."id" = 'p_77181b61b998485e95ba' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba');
DELETE FROM "Product" WHERE "id" = 'p_77181b61b998485e95ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_77181b61b998485e95ba');

-- Xazel vaflik 265 g → Hazel Krember vafli dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9dcca1c34c3d4c14a236', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9dcca1c34c3d4c14a236' AND b."id" = 'zl_20693'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9dcca1c34c3d4c14a236' AND y."productId" = 'zl_20693') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20693' WHERE "productId" = 'p_9dcca1c34c3d4c14a236' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236');
UPDATE "PriceHistory" SET "productId" = 'zl_20693' WHERE "productId" = 'p_9dcca1c34c3d4c14a236' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20693', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9dcca1c34c3d4c14a236' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9dcca1c34c3d4c14a236' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20693');
UPDATE "CartItem" SET "productId" = 'zl_20693' WHERE "productId" = 'p_9dcca1c34c3d4c14a236' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20693' AND a."id" = 'p_9dcca1c34c3d4c14a236' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236');
DELETE FROM "Product" WHERE "id" = 'p_9dcca1c34c3d4c14a236' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9dcca1c34c3d4c14a236');

-- Femili 10.0 L → Family ПЭТ бутилка 10 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3223cabc8e1347c6b839', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3223cabc8e1347c6b839' AND b."id" = 'an_18665'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3223cabc8e1347c6b839' AND y."productId" = 'an_18665') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18665' WHERE "productId" = 'p_3223cabc8e1347c6b839' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839');
UPDATE "PriceHistory" SET "productId" = 'an_18665' WHERE "productId" = 'p_3223cabc8e1347c6b839' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18665', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3223cabc8e1347c6b839' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3223cabc8e1347c6b839' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18665');
UPDATE "CartItem" SET "productId" = 'an_18665' WHERE "productId" = 'p_3223cabc8e1347c6b839' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18665' AND a."id" = 'p_3223cabc8e1347c6b839' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839');
DELETE FROM "Product" WHERE "id" = 'p_3223cabc8e1347c6b839' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3223cabc8e1347c6b839');

-- Faks sovun 5x70 g → Fax sovun
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b73ed3a4a4be44518755', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b73ed3a4a4be44518755' AND b."id" = 'bs_20665'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b73ed3a4a4be44518755' AND y."productId" = 'bs_20665') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20665' WHERE "productId" = 'p_b73ed3a4a4be44518755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755');
UPDATE "PriceHistory" SET "productId" = 'bs_20665' WHERE "productId" = 'p_b73ed3a4a4be44518755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20665', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b73ed3a4a4be44518755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b73ed3a4a4be44518755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20665');
UPDATE "CartItem" SET "productId" = 'bs_20665' WHERE "productId" = 'p_b73ed3a4a4be44518755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20665' AND a."id" = 'p_b73ed3a4a4be44518755' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755');
DELETE FROM "Product" WHERE "id" = 'p_b73ed3a4a4be44518755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b73ed3a4a4be44518755');

-- Tomat marinelli 1000 g → Marinelle томатная паста 1000мл
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_702554dcf8bb45fcae2b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_702554dcf8bb45fcae2b' AND b."id" = 'an_17555'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_702554dcf8bb45fcae2b' AND y."productId" = 'an_17555') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17555' WHERE "productId" = 'p_702554dcf8bb45fcae2b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b');
UPDATE "PriceHistory" SET "productId" = 'an_17555' WHERE "productId" = 'p_702554dcf8bb45fcae2b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17555', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_702554dcf8bb45fcae2b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_702554dcf8bb45fcae2b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17555');
UPDATE "CartItem" SET "productId" = 'an_17555' WHERE "productId" = 'p_702554dcf8bb45fcae2b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17555' AND a."id" = 'p_702554dcf8bb45fcae2b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b');
DELETE FROM "Product" WHERE "id" = 'p_702554dcf8bb45fcae2b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_702554dcf8bb45fcae2b');

-- Musa pitsa → MUSA PITZA XAMIR 550gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_611ad4d617474ee6bf35', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_611ad4d617474ee6bf35' AND b."id" = 'bs_13884'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_611ad4d617474ee6bf35' AND y."productId" = 'bs_13884') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13884' WHERE "productId" = 'p_611ad4d617474ee6bf35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35');
UPDATE "PriceHistory" SET "productId" = 'bs_13884' WHERE "productId" = 'p_611ad4d617474ee6bf35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13884', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_611ad4d617474ee6bf35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_611ad4d617474ee6bf35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13884');
UPDATE "CartItem" SET "productId" = 'bs_13884' WHERE "productId" = 'p_611ad4d617474ee6bf35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13884' AND a."id" = 'p_611ad4d617474ee6bf35' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35');
DELETE FROM "Product" WHERE "id" = 'p_611ad4d617474ee6bf35' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_611ad4d617474ee6bf35');

-- Deya glazer → Deya Glazer с кокос 150гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6cb0c8f246eb43a3bae1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6cb0c8f246eb43a3bae1' AND b."id" = 'an_21008'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6cb0c8f246eb43a3bae1' AND y."productId" = 'an_21008') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21008' WHERE "productId" = 'p_6cb0c8f246eb43a3bae1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1');
UPDATE "PriceHistory" SET "productId" = 'an_21008' WHERE "productId" = 'p_6cb0c8f246eb43a3bae1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21008', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6cb0c8f246eb43a3bae1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6cb0c8f246eb43a3bae1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21008');
UPDATE "CartItem" SET "productId" = 'an_21008' WHERE "productId" = 'p_6cb0c8f246eb43a3bae1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21008' AND a."id" = 'p_6cb0c8f246eb43a3bae1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1');
DELETE FROM "Product" WHERE "id" = 'p_6cb0c8f246eb43a3bae1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6cb0c8f246eb43a3bae1');

-- Spring maojian 200 g → Spring маоцзянь 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_07cfbde24a75455a9123', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_07cfbde24a75455a9123' AND b."id" = 'zl_10626'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_07cfbde24a75455a9123' AND y."productId" = 'zl_10626') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10626' WHERE "productId" = 'p_07cfbde24a75455a9123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123');
UPDATE "PriceHistory" SET "productId" = 'zl_10626' WHERE "productId" = 'p_07cfbde24a75455a9123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10626', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_07cfbde24a75455a9123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_07cfbde24a75455a9123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10626');
UPDATE "CartItem" SET "productId" = 'zl_10626' WHERE "productId" = 'p_07cfbde24a75455a9123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10626' AND a."id" = 'p_07cfbde24a75455a9123' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123');
DELETE FROM "Product" WHERE "id" = 'p_07cfbde24a75455a9123' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07cfbde24a75455a9123');

-- Mikko 1 L → Micco, Нок пэт бутилка 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c483f4ed8ccf41879afe', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c483f4ed8ccf41879afe' AND b."id" = 'zl_16104'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c483f4ed8ccf41879afe' AND y."productId" = 'zl_16104') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16104' WHERE "productId" = 'p_c483f4ed8ccf41879afe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe');
UPDATE "PriceHistory" SET "productId" = 'zl_16104' WHERE "productId" = 'p_c483f4ed8ccf41879afe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16104', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c483f4ed8ccf41879afe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c483f4ed8ccf41879afe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16104');
UPDATE "CartItem" SET "productId" = 'zl_16104' WHERE "productId" = 'p_c483f4ed8ccf41879afe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16104' AND a."id" = 'p_c483f4ed8ccf41879afe' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe');
DELETE FROM "Product" WHERE "id" = 'p_c483f4ed8ccf41879afe' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c483f4ed8ccf41879afe');

-- Dove sovun 90 g → Крем-мыло Dove
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_aa9b07d472924b1c88f0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_aa9b07d472924b1c88f0' AND b."id" = 'zn_r3226'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_aa9b07d472924b1c88f0' AND y."productId" = 'zn_r3226') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3226' WHERE "productId" = 'p_aa9b07d472924b1c88f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0');
UPDATE "PriceHistory" SET "productId" = 'zn_r3226' WHERE "productId" = 'p_aa9b07d472924b1c88f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3226', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_aa9b07d472924b1c88f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_aa9b07d472924b1c88f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3226');
UPDATE "CartItem" SET "productId" = 'zn_r3226' WHERE "productId" = 'p_aa9b07d472924b1c88f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3226' AND a."id" = 'p_aa9b07d472924b1c88f0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0');
DELETE FROM "Product" WHERE "id" = 'p_aa9b07d472924b1c88f0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa9b07d472924b1c88f0');

-- Skumbriya kayja 240 g → Kaija, скумбрия ёғли 240г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_fdd5f14f038e4c30800f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fdd5f14f038e4c30800f' AND b."id" = 'zn_r7893'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fdd5f14f038e4c30800f' AND y."productId" = 'zn_r7893') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7893' WHERE "productId" = 'p_fdd5f14f038e4c30800f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f');
UPDATE "PriceHistory" SET "productId" = 'zn_r7893' WHERE "productId" = 'p_fdd5f14f038e4c30800f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7893', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fdd5f14f038e4c30800f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fdd5f14f038e4c30800f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7893');
UPDATE "CartItem" SET "productId" = 'zn_r7893' WHERE "productId" = 'p_fdd5f14f038e4c30800f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7893' AND a."id" = 'p_fdd5f14f038e4c30800f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f');
DELETE FROM "Product" WHERE "id" = 'p_fdd5f14f038e4c30800f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fdd5f14f038e4c30800f');

-- Semichka Jinn 100 g → Семечки Джинн подсолнечные жареные 100г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2f29e80b5f5544e8a531', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2f29e80b5f5544e8a531' AND b."id" = 'an_13961'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2f29e80b5f5544e8a531' AND y."productId" = 'an_13961') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13961' WHERE "productId" = 'p_2f29e80b5f5544e8a531' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531');
UPDATE "PriceHistory" SET "productId" = 'an_13961' WHERE "productId" = 'p_2f29e80b5f5544e8a531' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13961', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2f29e80b5f5544e8a531' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2f29e80b5f5544e8a531' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13961');
UPDATE "CartItem" SET "productId" = 'an_13961' WHERE "productId" = 'p_2f29e80b5f5544e8a531' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13961' AND a."id" = 'p_2f29e80b5f5544e8a531' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531');
DELETE FROM "Product" WHERE "id" = 'p_2f29e80b5f5544e8a531' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2f29e80b5f5544e8a531');

-- Suli bo'tqasi pichenni 500 g → Овсянка печенье 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3d56efccb13d443aafc2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3d56efccb13d443aafc2' AND b."id" = 'zl_13016'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3d56efccb13d443aafc2' AND y."productId" = 'zl_13016') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13016' WHERE "productId" = 'p_3d56efccb13d443aafc2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2');
UPDATE "PriceHistory" SET "productId" = 'zl_13016' WHERE "productId" = 'p_3d56efccb13d443aafc2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13016', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3d56efccb13d443aafc2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3d56efccb13d443aafc2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13016');
UPDATE "CartItem" SET "productId" = 'zl_13016' WHERE "productId" = 'p_3d56efccb13d443aafc2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13016' AND a."id" = 'p_3d56efccb13d443aafc2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2');
DELETE FROM "Product" WHERE "id" = 'p_3d56efccb13d443aafc2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3d56efccb13d443aafc2');

-- Samyang buldak 140 g → SAMYANG buldak original 140 гр.qora
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_acbc738f27da458ca8f5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_acbc738f27da458ca8f5' AND b."id" = 'zn_r3066'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_acbc738f27da458ca8f5' AND y."productId" = 'zn_r3066') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3066' WHERE "productId" = 'p_acbc738f27da458ca8f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5');
UPDATE "PriceHistory" SET "productId" = 'zn_r3066' WHERE "productId" = 'p_acbc738f27da458ca8f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3066', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_acbc738f27da458ca8f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_acbc738f27da458ca8f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3066');
UPDATE "CartItem" SET "productId" = 'zn_r3066' WHERE "productId" = 'p_acbc738f27da458ca8f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3066' AND a."id" = 'p_acbc738f27da458ca8f5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5');
DELETE FROM "Product" WHERE "id" = 'p_acbc738f27da458ca8f5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_acbc738f27da458ca8f5');

-- Gamburger → Bulichka gamburger
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_25169a12fc8d413a91ba', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_25169a12fc8d413a91ba' AND b."id" = 'an_17254'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_25169a12fc8d413a91ba' AND y."productId" = 'an_17254') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17254' WHERE "productId" = 'p_25169a12fc8d413a91ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba');
UPDATE "PriceHistory" SET "productId" = 'an_17254' WHERE "productId" = 'p_25169a12fc8d413a91ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17254', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_25169a12fc8d413a91ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_25169a12fc8d413a91ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17254');
UPDATE "CartItem" SET "productId" = 'an_17254' WHERE "productId" = 'p_25169a12fc8d413a91ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17254' AND a."id" = 'p_25169a12fc8d413a91ba' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba');
DELETE FROM "Product" WHERE "id" = 'p_25169a12fc8d413a91ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_25169a12fc8d413a91ba');

-- Deonika 50 ml → Deonica Jenskiy
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_efbe27d076374b8ab5a8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_efbe27d076374b8ab5a8' AND b."id" = 'zl_22367'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_efbe27d076374b8ab5a8' AND y."productId" = 'zl_22367') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22367' WHERE "productId" = 'p_efbe27d076374b8ab5a8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8');
UPDATE "PriceHistory" SET "productId" = 'zl_22367' WHERE "productId" = 'p_efbe27d076374b8ab5a8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22367', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_efbe27d076374b8ab5a8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_efbe27d076374b8ab5a8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22367');
UPDATE "CartItem" SET "productId" = 'zl_22367' WHERE "productId" = 'p_efbe27d076374b8ab5a8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22367' AND a."id" = 'p_efbe27d076374b8ab5a8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8');
DELETE FROM "Product" WHERE "id" = 'p_efbe27d076374b8ab5a8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_efbe27d076374b8ab5a8');

-- Seld 500 g → Селедочка к Картошке СБ 500г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_96f6646c56de4ffca5de', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_96f6646c56de4ffca5de' AND b."id" = 'an_20069'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_96f6646c56de4ffca5de' AND y."productId" = 'an_20069') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20069' WHERE "productId" = 'p_96f6646c56de4ffca5de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de');
UPDATE "PriceHistory" SET "productId" = 'an_20069' WHERE "productId" = 'p_96f6646c56de4ffca5de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20069', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_96f6646c56de4ffca5de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_96f6646c56de4ffca5de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20069');
UPDATE "CartItem" SET "productId" = 'an_20069' WHERE "productId" = 'p_96f6646c56de4ffca5de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20069' AND a."id" = 'p_96f6646c56de4ffca5de' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de');
DELETE FROM "Product" WHERE "id" = 'p_96f6646c56de4ffca5de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_96f6646c56de4ffca5de');

-- Nescafe p klas 34 g → Nescafe, Clas кофнатраст гр пакет 12x34 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a5bc1f89a09046c88bfb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a5bc1f89a09046c88bfb' AND b."id" = 'zl_10130'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a5bc1f89a09046c88bfb' AND y."productId" = 'zl_10130') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10130' WHERE "productId" = 'p_a5bc1f89a09046c88bfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb');
UPDATE "PriceHistory" SET "productId" = 'zl_10130' WHERE "productId" = 'p_a5bc1f89a09046c88bfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10130', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a5bc1f89a09046c88bfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a5bc1f89a09046c88bfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10130');
UPDATE "CartItem" SET "productId" = 'zl_10130' WHERE "productId" = 'p_a5bc1f89a09046c88bfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10130' AND a."id" = 'p_a5bc1f89a09046c88bfb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb');
DELETE FROM "Product" WHERE "id" = 'p_a5bc1f89a09046c88bfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a5bc1f89a09046c88bfb');

-- Karbon balzam 250 ml → Carbon, Сочларни ювиш учун бальзам, ПЭТ бутилка 250 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0469ab95eb4147b9a8a2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0469ab95eb4147b9a8a2' AND b."id" = 'zl_12850'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0469ab95eb4147b9a8a2' AND y."productId" = 'zl_12850') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12850' WHERE "productId" = 'p_0469ab95eb4147b9a8a2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2');
UPDATE "PriceHistory" SET "productId" = 'zl_12850' WHERE "productId" = 'p_0469ab95eb4147b9a8a2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12850', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0469ab95eb4147b9a8a2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0469ab95eb4147b9a8a2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12850');
UPDATE "CartItem" SET "productId" = 'zl_12850' WHERE "productId" = 'p_0469ab95eb4147b9a8a2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12850' AND a."id" = 'p_0469ab95eb4147b9a8a2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2');
DELETE FROM "Product" WHERE "id" = 'p_0469ab95eb4147b9a8a2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0469ab95eb4147b9a8a2');

-- Plitka Ulker 66 g → плитка улкер 66гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_fa379f5b52704af887c2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fa379f5b52704af887c2' AND b."id" = 'an_19842'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fa379f5b52704af887c2' AND y."productId" = 'an_19842') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19842' WHERE "productId" = 'p_fa379f5b52704af887c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2');
UPDATE "PriceHistory" SET "productId" = 'an_19842' WHERE "productId" = 'p_fa379f5b52704af887c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19842', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fa379f5b52704af887c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fa379f5b52704af887c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19842');
UPDATE "CartItem" SET "productId" = 'an_19842' WHERE "productId" = 'p_fa379f5b52704af887c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19842' AND a."id" = 'p_fa379f5b52704af887c2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2');
DELETE FROM "Product" WHERE "id" = 'p_fa379f5b52704af887c2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa379f5b52704af887c2');

-- Bedana go'sht 400 g → Sifad бедана 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_5ccce617e8fd46fc8777', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5ccce617e8fd46fc8777' AND b."id" = 'zl_21241'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5ccce617e8fd46fc8777' AND y."productId" = 'zl_21241') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21241' WHERE "productId" = 'p_5ccce617e8fd46fc8777' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777');
UPDATE "PriceHistory" SET "productId" = 'zl_21241' WHERE "productId" = 'p_5ccce617e8fd46fc8777' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21241', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5ccce617e8fd46fc8777' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5ccce617e8fd46fc8777' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21241');
UPDATE "CartItem" SET "productId" = 'zl_21241' WHERE "productId" = 'p_5ccce617e8fd46fc8777' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21241' AND a."id" = 'p_5ccce617e8fd46fc8777' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777');
DELETE FROM "Product" WHERE "id" = 'p_5ccce617e8fd46fc8777' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5ccce617e8fd46fc8777');

-- Milka plitka 100 g → Milka Plitka
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_516836c19d384a0d9e1c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_516836c19d384a0d9e1c' AND b."id" = 'bs_10391'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_516836c19d384a0d9e1c' AND y."productId" = 'bs_10391') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10391' WHERE "productId" = 'p_516836c19d384a0d9e1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c');
UPDATE "PriceHistory" SET "productId" = 'bs_10391' WHERE "productId" = 'p_516836c19d384a0d9e1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10391', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_516836c19d384a0d9e1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_516836c19d384a0d9e1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10391');
UPDATE "CartItem" SET "productId" = 'bs_10391' WHERE "productId" = 'p_516836c19d384a0d9e1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10391' AND a."id" = 'p_516836c19d384a0d9e1c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c');
DELETE FROM "Product" WHERE "id" = 'p_516836c19d384a0d9e1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_516836c19d384a0d9e1c');

-- Grass dos 600 ml → Grass Dos-clean
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bb81e7aa81e44b909d63', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bb81e7aa81e44b909d63' AND b."id" = 'zl_11779'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bb81e7aa81e44b909d63' AND y."productId" = 'zl_11779') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11779' WHERE "productId" = 'p_bb81e7aa81e44b909d63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63');
UPDATE "PriceHistory" SET "productId" = 'zl_11779' WHERE "productId" = 'p_bb81e7aa81e44b909d63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11779', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bb81e7aa81e44b909d63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bb81e7aa81e44b909d63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11779');
UPDATE "CartItem" SET "productId" = 'zl_11779' WHERE "productId" = 'p_bb81e7aa81e44b909d63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11779' AND a."id" = 'p_bb81e7aa81e44b909d63' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63');
DELETE FROM "Product" WHERE "id" = 'p_bb81e7aa81e44b909d63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bb81e7aa81e44b909d63');

-- Foks sovun → fox sovun
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c59ad67ed31a4ad9a0e9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c59ad67ed31a4ad9a0e9' AND b."id" = 'zn_r3606'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c59ad67ed31a4ad9a0e9' AND y."productId" = 'zn_r3606') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3606' WHERE "productId" = 'p_c59ad67ed31a4ad9a0e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9');
UPDATE "PriceHistory" SET "productId" = 'zn_r3606' WHERE "productId" = 'p_c59ad67ed31a4ad9a0e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3606', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c59ad67ed31a4ad9a0e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c59ad67ed31a4ad9a0e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3606');
UPDATE "CartItem" SET "productId" = 'zn_r3606' WHERE "productId" = 'p_c59ad67ed31a4ad9a0e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3606' AND a."id" = 'p_c59ad67ed31a4ad9a0e9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9');
DELETE FROM "Product" WHERE "id" = 'p_c59ad67ed31a4ad9a0e9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c59ad67ed31a4ad9a0e9');

-- Bucheron 100 g → Butcheron tunka 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a2eeabf0fa204cfbb620', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a2eeabf0fa204cfbb620' AND b."id" = 'zl_21141'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a2eeabf0fa204cfbb620' AND y."productId" = 'zl_21141') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21141' WHERE "productId" = 'p_a2eeabf0fa204cfbb620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620');
UPDATE "PriceHistory" SET "productId" = 'zl_21141' WHERE "productId" = 'p_a2eeabf0fa204cfbb620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21141', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a2eeabf0fa204cfbb620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a2eeabf0fa204cfbb620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21141');
UPDATE "CartItem" SET "productId" = 'zl_21141' WHERE "productId" = 'p_a2eeabf0fa204cfbb620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21141' AND a."id" = 'p_a2eeabf0fa204cfbb620' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620');
DELETE FROM "Product" WHERE "id" = 'p_a2eeabf0fa204cfbb620' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a2eeabf0fa204cfbb620');

-- Semichka saber 110 g → Semichka saber tuzsiz
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a07d22f338e148ff9889', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a07d22f338e148ff9889' AND b."id" = 'zn_r3286'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a07d22f338e148ff9889' AND y."productId" = 'zn_r3286') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3286' WHERE "productId" = 'p_a07d22f338e148ff9889' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889');
UPDATE "PriceHistory" SET "productId" = 'zn_r3286' WHERE "productId" = 'p_a07d22f338e148ff9889' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3286', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a07d22f338e148ff9889' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a07d22f338e148ff9889' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3286');
UPDATE "CartItem" SET "productId" = 'zn_r3286' WHERE "productId" = 'p_a07d22f338e148ff9889' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3286' AND a."id" = 'p_a07d22f338e148ff9889' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889');
DELETE FROM "Product" WHERE "id" = 'p_a07d22f338e148ff9889' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a07d22f338e148ff9889');

-- Pechenye tvo bite → Two bayt kgli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_fb99420dc8c14ef0a69c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fb99420dc8c14ef0a69c' AND b."id" = 'zl_21051'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fb99420dc8c14ef0a69c' AND y."productId" = 'zl_21051') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21051' WHERE "productId" = 'p_fb99420dc8c14ef0a69c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c');
UPDATE "PriceHistory" SET "productId" = 'zl_21051' WHERE "productId" = 'p_fb99420dc8c14ef0a69c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21051', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fb99420dc8c14ef0a69c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fb99420dc8c14ef0a69c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21051');
UPDATE "CartItem" SET "productId" = 'zl_21051' WHERE "productId" = 'p_fb99420dc8c14ef0a69c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21051' AND a."id" = 'p_fb99420dc8c14ef0a69c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c');
DELETE FROM "Product" WHERE "id" = 'p_fb99420dc8c14ef0a69c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fb99420dc8c14ef0a69c');

-- Tish chutka shore → TISH CHOTKA K -SHORE
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_41265a415d4743098c03', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_41265a415d4743098c03' AND b."id" = 'an_16844'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_41265a415d4743098c03' AND y."productId" = 'an_16844') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16844' WHERE "productId" = 'p_41265a415d4743098c03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03');
UPDATE "PriceHistory" SET "productId" = 'an_16844' WHERE "productId" = 'p_41265a415d4743098c03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16844', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_41265a415d4743098c03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_41265a415d4743098c03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16844');
UPDATE "CartItem" SET "productId" = 'an_16844' WHERE "productId" = 'p_41265a415d4743098c03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16844' AND a."id" = 'p_41265a415d4743098c03' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03');
DELETE FROM "Product" WHERE "id" = 'p_41265a415d4743098c03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_41265a415d4743098c03');

-- Pryanik baronskiye → Пряники Баронские с кунжутом 700г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a75430bc8c1149afbd03', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a75430bc8c1149afbd03' AND b."id" = 'an_13825'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a75430bc8c1149afbd03' AND y."productId" = 'an_13825') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13825' WHERE "productId" = 'p_a75430bc8c1149afbd03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03');
UPDATE "PriceHistory" SET "productId" = 'an_13825' WHERE "productId" = 'p_a75430bc8c1149afbd03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13825', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a75430bc8c1149afbd03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a75430bc8c1149afbd03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13825');
UPDATE "CartItem" SET "productId" = 'an_13825' WHERE "productId" = 'p_a75430bc8c1149afbd03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13825' AND a."id" = 'p_a75430bc8c1149afbd03' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03');
DELETE FROM "Product" WHERE "id" = 'p_a75430bc8c1149afbd03' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a75430bc8c1149afbd03');

-- Pishloq eritilgan President 140 g → Сыр плавленый Чеддер Президент, 140гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3a14949c6f9749b99afd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3a14949c6f9749b99afd' AND b."id" = 'zn_r3511'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3a14949c6f9749b99afd' AND y."productId" = 'zn_r3511') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3511' WHERE "productId" = 'p_3a14949c6f9749b99afd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd');
UPDATE "PriceHistory" SET "productId" = 'zn_r3511' WHERE "productId" = 'p_3a14949c6f9749b99afd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3511', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3a14949c6f9749b99afd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3a14949c6f9749b99afd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3511');
UPDATE "CartItem" SET "productId" = 'zn_r3511' WHERE "productId" = 'p_3a14949c6f9749b99afd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3511' AND a."id" = 'p_3a14949c6f9749b99afd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd');
DELETE FROM "Product" WHERE "id" = 'p_3a14949c6f9749b99afd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3a14949c6f9749b99afd');

-- Mannaya yorma bolajon → Bolajon манная крупа 400гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_861fccd8d79740989b63', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_861fccd8d79740989b63' AND b."id" = 'bs_13955'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_861fccd8d79740989b63' AND y."productId" = 'bs_13955') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13955' WHERE "productId" = 'p_861fccd8d79740989b63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63');
UPDATE "PriceHistory" SET "productId" = 'bs_13955' WHERE "productId" = 'p_861fccd8d79740989b63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13955', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_861fccd8d79740989b63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_861fccd8d79740989b63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13955');
UPDATE "CartItem" SET "productId" = 'bs_13955' WHERE "productId" = 'p_861fccd8d79740989b63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13955' AND a."id" = 'p_861fccd8d79740989b63' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63');
DELETE FROM "Product" WHERE "id" = 'p_861fccd8d79740989b63' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_861fccd8d79740989b63');

-- Kalgon → Calgon kapsula
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_da5d0c02a6404d4fabd8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_da5d0c02a6404d4fabd8' AND b."id" = 'zl_20509'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_da5d0c02a6404d4fabd8' AND y."productId" = 'zl_20509') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20509' WHERE "productId" = 'p_da5d0c02a6404d4fabd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8');
UPDATE "PriceHistory" SET "productId" = 'zl_20509' WHERE "productId" = 'p_da5d0c02a6404d4fabd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20509', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_da5d0c02a6404d4fabd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_da5d0c02a6404d4fabd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20509');
UPDATE "CartItem" SET "productId" = 'zl_20509' WHERE "productId" = 'p_da5d0c02a6404d4fabd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20509' AND a."id" = 'p_da5d0c02a6404d4fabd8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8');
DELETE FROM "Product" WHERE "id" = 'p_da5d0c02a6404d4fabd8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_da5d0c02a6404d4fabd8');

-- Men sovun 100 g → Men sovun
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b0bc183237d14fe9aefa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b0bc183237d14fe9aefa' AND b."id" = 'an_15521'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b0bc183237d14fe9aefa' AND y."productId" = 'an_15521') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15521' WHERE "productId" = 'p_b0bc183237d14fe9aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa');
UPDATE "PriceHistory" SET "productId" = 'an_15521' WHERE "productId" = 'p_b0bc183237d14fe9aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15521', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b0bc183237d14fe9aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b0bc183237d14fe9aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15521');
UPDATE "CartItem" SET "productId" = 'an_15521' WHERE "productId" = 'p_b0bc183237d14fe9aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15521' AND a."id" = 'p_b0bc183237d14fe9aefa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa');
DELETE FROM "Product" WHERE "id" = 'p_b0bc183237d14fe9aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b0bc183237d14fe9aefa');

-- Asl kolbasa vakuum → Колбаса Асл Фарход (ВАК) 200 гр (шт)
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e8d8b972e76d47b2a861', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e8d8b972e76d47b2a861' AND b."id" = 'zn_r258'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e8d8b972e76d47b2a861' AND y."productId" = 'zn_r258') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r258' WHERE "productId" = 'p_e8d8b972e76d47b2a861' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861');
UPDATE "PriceHistory" SET "productId" = 'zn_r258' WHERE "productId" = 'p_e8d8b972e76d47b2a861' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r258', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e8d8b972e76d47b2a861' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e8d8b972e76d47b2a861' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r258');
UPDATE "CartItem" SET "productId" = 'zn_r258' WHERE "productId" = 'p_e8d8b972e76d47b2a861' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r258' AND a."id" = 'p_e8d8b972e76d47b2a861' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861');
DELETE FROM "Product" WHERE "id" = 'p_e8d8b972e76d47b2a861' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e8d8b972e76d47b2a861');

-- Ketchup bolgar Maheev 300 g → Махеевь кетчуп болгарский 300гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4ca7c1e03a9548c7a9c5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4ca7c1e03a9548c7a9c5' AND b."id" = 'an_14119'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4ca7c1e03a9548c7a9c5' AND y."productId" = 'an_14119') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14119' WHERE "productId" = 'p_4ca7c1e03a9548c7a9c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5');
UPDATE "PriceHistory" SET "productId" = 'an_14119' WHERE "productId" = 'p_4ca7c1e03a9548c7a9c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14119', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4ca7c1e03a9548c7a9c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4ca7c1e03a9548c7a9c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14119');
UPDATE "CartItem" SET "productId" = 'an_14119' WHERE "productId" = 'p_4ca7c1e03a9548c7a9c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14119' AND a."id" = 'p_4ca7c1e03a9548c7a9c5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5');
DELETE FROM "Product" WHERE "id" = 'p_4ca7c1e03a9548c7a9c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ca7c1e03a9548c7a9c5');

-- Pistachio muzqaymoq 80 g → Milkool pistachio
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c17d498cfa3a45a9a74c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c17d498cfa3a45a9a74c' AND b."id" = 'bs_20195'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c17d498cfa3a45a9a74c' AND y."productId" = 'bs_20195') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20195' WHERE "productId" = 'p_c17d498cfa3a45a9a74c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c');
UPDATE "PriceHistory" SET "productId" = 'bs_20195' WHERE "productId" = 'p_c17d498cfa3a45a9a74c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20195', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c17d498cfa3a45a9a74c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c17d498cfa3a45a9a74c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20195');
UPDATE "CartItem" SET "productId" = 'bs_20195' WHERE "productId" = 'p_c17d498cfa3a45a9a74c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20195' AND a."id" = 'p_c17d498cfa3a45a9a74c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c');
DELETE FROM "Product" WHERE "id" = 'p_c17d498cfa3a45a9a74c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c17d498cfa3a45a9a74c');

-- Karbon balzam 550 ml → Carbon 550 ml бальзам для волос
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c4b50ce56fb74b018f45', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c4b50ce56fb74b018f45' AND b."id" = 'bs_10661'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c4b50ce56fb74b018f45' AND y."productId" = 'bs_10661') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10661' WHERE "productId" = 'p_c4b50ce56fb74b018f45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45');
UPDATE "PriceHistory" SET "productId" = 'bs_10661' WHERE "productId" = 'p_c4b50ce56fb74b018f45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10661', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c4b50ce56fb74b018f45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c4b50ce56fb74b018f45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10661');
UPDATE "CartItem" SET "productId" = 'bs_10661' WHERE "productId" = 'p_c4b50ce56fb74b018f45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10661' AND a."id" = 'p_c4b50ce56fb74b018f45' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45');
DELETE FROM "Product" WHERE "id" = 'p_c4b50ce56fb74b018f45' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c4b50ce56fb74b018f45');

-- Bis kvi rulet 35 g → бис кви рулет 35гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d6fc46d2b817431593ca', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d6fc46d2b817431593ca' AND b."id" = 'an_20545'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d6fc46d2b817431593ca' AND y."productId" = 'an_20545') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20545' WHERE "productId" = 'p_d6fc46d2b817431593ca' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca');
UPDATE "PriceHistory" SET "productId" = 'an_20545' WHERE "productId" = 'p_d6fc46d2b817431593ca' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20545', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d6fc46d2b817431593ca' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d6fc46d2b817431593ca' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20545');
UPDATE "CartItem" SET "productId" = 'an_20545' WHERE "productId" = 'p_d6fc46d2b817431593ca' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20545' AND a."id" = 'p_d6fc46d2b817431593ca' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca');
DELETE FROM "Product" WHERE "id" = 'p_d6fc46d2b817431593ca' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d6fc46d2b817431593ca');

-- Flash 0.45 → Flash, Темир банка 0,45 лrus
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9083c0860bfa4ea4ad28', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9083c0860bfa4ea4ad28' AND b."id" = 'zl_11136'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9083c0860bfa4ea4ad28' AND y."productId" = 'zl_11136') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11136' WHERE "productId" = 'p_9083c0860bfa4ea4ad28' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28');
UPDATE "PriceHistory" SET "productId" = 'zl_11136' WHERE "productId" = 'p_9083c0860bfa4ea4ad28' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11136', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9083c0860bfa4ea4ad28' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9083c0860bfa4ea4ad28' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11136');
UPDATE "CartItem" SET "productId" = 'zl_11136' WHERE "productId" = 'p_9083c0860bfa4ea4ad28' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11136' AND a."id" = 'p_9083c0860bfa4ea4ad28' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28');
DELETE FROM "Product" WHERE "id" = 'p_9083c0860bfa4ea4ad28' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9083c0860bfa4ea4ad28');

-- Limonhis 250 g → Limonhis gazli limon 250 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f65d8628f5864eb9a268', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f65d8628f5864eb9a268' AND b."id" = 'zl_14402'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f65d8628f5864eb9a268' AND y."productId" = 'zl_14402') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14402' WHERE "productId" = 'p_f65d8628f5864eb9a268' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268');
UPDATE "PriceHistory" SET "productId" = 'zl_14402' WHERE "productId" = 'p_f65d8628f5864eb9a268' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14402', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f65d8628f5864eb9a268' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f65d8628f5864eb9a268' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14402');
UPDATE "CartItem" SET "productId" = 'zl_14402' WHERE "productId" = 'p_f65d8628f5864eb9a268' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14402' AND a."id" = 'p_f65d8628f5864eb9a268' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268');
DELETE FROM "Product" WHERE "id" = 'p_f65d8628f5864eb9a268' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f65d8628f5864eb9a268');

-- Raya 05 → Raya anor 05
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c8c4160f0220444eb8b5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c8c4160f0220444eb8b5' AND b."id" = 'zn_r501'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c8c4160f0220444eb8b5' AND y."productId" = 'zn_r501') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r501' WHERE "productId" = 'p_c8c4160f0220444eb8b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5');
UPDATE "PriceHistory" SET "productId" = 'zn_r501' WHERE "productId" = 'p_c8c4160f0220444eb8b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r501', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c8c4160f0220444eb8b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c8c4160f0220444eb8b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r501');
UPDATE "CartItem" SET "productId" = 'zn_r501' WHERE "productId" = 'p_c8c4160f0220444eb8b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r501' AND a."id" = 'p_c8c4160f0220444eb8b5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5');
DELETE FROM "Product" WHERE "id" = 'p_c8c4160f0220444eb8b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c8c4160f0220444eb8b5');

-- Dorko 5 tali → Dorco camp
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bd5d53ff40cd4b26bcfb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bd5d53ff40cd4b26bcfb' AND b."id" = 'zl_16240'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bd5d53ff40cd4b26bcfb' AND y."productId" = 'zl_16240') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16240' WHERE "productId" = 'p_bd5d53ff40cd4b26bcfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb');
UPDATE "PriceHistory" SET "productId" = 'zl_16240' WHERE "productId" = 'p_bd5d53ff40cd4b26bcfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16240', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bd5d53ff40cd4b26bcfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bd5d53ff40cd4b26bcfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16240');
UPDATE "CartItem" SET "productId" = 'zl_16240' WHERE "productId" = 'p_bd5d53ff40cd4b26bcfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16240' AND a."id" = 'p_bd5d53ff40cd4b26bcfb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb');
DELETE FROM "Product" WHERE "id" = 'p_bd5d53ff40cd4b26bcfb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bd5d53ff40cd4b26bcfb');

-- Skittles 38 g → Skittles smoothies 38g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8ca80f7f498e4601b340', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8ca80f7f498e4601b340' AND b."id" = 'an_23389'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8ca80f7f498e4601b340' AND y."productId" = 'an_23389') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23389' WHERE "productId" = 'p_8ca80f7f498e4601b340' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340');
UPDATE "PriceHistory" SET "productId" = 'an_23389' WHERE "productId" = 'p_8ca80f7f498e4601b340' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23389', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8ca80f7f498e4601b340' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8ca80f7f498e4601b340' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23389');
UPDATE "CartItem" SET "productId" = 'an_23389' WHERE "productId" = 'p_8ca80f7f498e4601b340' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23389' AND a."id" = 'p_8ca80f7f498e4601b340' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340');
DELETE FROM "Product" WHERE "id" = 'p_8ca80f7f498e4601b340' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ca80f7f498e4601b340');

-- Mikko 0.5 L → Micco olcha 0.5
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7d485da7be8f42e99a1c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7d485da7be8f42e99a1c' AND b."id" = 'an_17384'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7d485da7be8f42e99a1c' AND y."productId" = 'an_17384') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17384' WHERE "productId" = 'p_7d485da7be8f42e99a1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c');
UPDATE "PriceHistory" SET "productId" = 'an_17384' WHERE "productId" = 'p_7d485da7be8f42e99a1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17384', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7d485da7be8f42e99a1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7d485da7be8f42e99a1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17384');
UPDATE "CartItem" SET "productId" = 'an_17384' WHERE "productId" = 'p_7d485da7be8f42e99a1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17384' AND a."id" = 'p_7d485da7be8f42e99a1c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c');
DELETE FROM "Product" WHERE "id" = 'p_7d485da7be8f42e99a1c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7d485da7be8f42e99a1c');

-- Aisha → Chuchvara aisha 500g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c2493377b03448fea105', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c2493377b03448fea105' AND b."id" = 'bs_12759'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c2493377b03448fea105' AND y."productId" = 'bs_12759') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12759' WHERE "productId" = 'p_c2493377b03448fea105' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105');
UPDATE "PriceHistory" SET "productId" = 'bs_12759' WHERE "productId" = 'p_c2493377b03448fea105' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12759', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c2493377b03448fea105' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c2493377b03448fea105' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12759');
UPDATE "CartItem" SET "productId" = 'bs_12759' WHERE "productId" = 'p_c2493377b03448fea105' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12759' AND a."id" = 'p_c2493377b03448fea105' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105');
DELETE FROM "Product" WHERE "id" = 'p_c2493377b03448fea105' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c2493377b03448fea105');

-- Sikma xina → Hina siqma 25 gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_260d60b51e804efa8f9d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_260d60b51e804efa8f9d' AND b."id" = 'zn_r3489'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_260d60b51e804efa8f9d' AND y."productId" = 'zn_r3489') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3489' WHERE "productId" = 'p_260d60b51e804efa8f9d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d');
UPDATE "PriceHistory" SET "productId" = 'zn_r3489' WHERE "productId" = 'p_260d60b51e804efa8f9d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3489', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_260d60b51e804efa8f9d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_260d60b51e804efa8f9d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3489');
UPDATE "CartItem" SET "productId" = 'zn_r3489' WHERE "productId" = 'p_260d60b51e804efa8f9d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3489' AND a."id" = 'p_260d60b51e804efa8f9d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d');
DELETE FROM "Product" WHERE "id" = 'p_260d60b51e804efa8f9d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_260d60b51e804efa8f9d');

-- Semichka Jinn 250 g → Джинн семечки соленые 250гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_52fc5a1a3424423d993b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_52fc5a1a3424423d993b' AND b."id" = 'an_13954'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_52fc5a1a3424423d993b' AND y."productId" = 'an_13954') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13954' WHERE "productId" = 'p_52fc5a1a3424423d993b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b');
UPDATE "PriceHistory" SET "productId" = 'an_13954' WHERE "productId" = 'p_52fc5a1a3424423d993b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13954', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_52fc5a1a3424423d993b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_52fc5a1a3424423d993b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13954');
UPDATE "CartItem" SET "productId" = 'an_13954' WHERE "productId" = 'p_52fc5a1a3424423d993b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13954' AND a."id" = 'p_52fc5a1a3424423d993b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b');
DELETE FROM "Product" WHERE "id" = 'p_52fc5a1a3424423d993b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_52fc5a1a3424423d993b');

-- Krem brule 550 g → Krem bryule
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_11b89c02ba3b46798a31', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_11b89c02ba3b46798a31' AND b."id" = 'bs_20697'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_11b89c02ba3b46798a31' AND y."productId" = 'bs_20697') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20697' WHERE "productId" = 'p_11b89c02ba3b46798a31' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31');
UPDATE "PriceHistory" SET "productId" = 'bs_20697' WHERE "productId" = 'p_11b89c02ba3b46798a31' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20697', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_11b89c02ba3b46798a31' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_11b89c02ba3b46798a31' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20697');
UPDATE "CartItem" SET "productId" = 'bs_20697' WHERE "productId" = 'p_11b89c02ba3b46798a31' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20697' AND a."id" = 'p_11b89c02ba3b46798a31' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31');
DELETE FROM "Product" WHERE "id" = 'p_11b89c02ba3b46798a31' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_11b89c02ba3b46798a31');

-- Nesquik kakao 200 g → Какао порошок Nesquik 200гр п/б
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_98d38378d6504d9f9130', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_98d38378d6504d9f9130' AND b."id" = 'an_10817'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_98d38378d6504d9f9130' AND y."productId" = 'an_10817') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_10817' WHERE "productId" = 'p_98d38378d6504d9f9130' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130');
UPDATE "PriceHistory" SET "productId" = 'an_10817' WHERE "productId" = 'p_98d38378d6504d9f9130' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_10817', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_98d38378d6504d9f9130' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_98d38378d6504d9f9130' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_10817');
UPDATE "CartItem" SET "productId" = 'an_10817' WHERE "productId" = 'p_98d38378d6504d9f9130' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_10817' AND a."id" = 'p_98d38378d6504d9f9130' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130');
DELETE FROM "Product" WHERE "id" = 'p_98d38378d6504d9f9130' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_98d38378d6504d9f9130');

-- Pobeda shokolad 65 g → pobeda plitka s
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_aa0da3154e7949af983b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_aa0da3154e7949af983b' AND b."id" = 'bs_10370'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_aa0da3154e7949af983b' AND y."productId" = 'bs_10370') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10370' WHERE "productId" = 'p_aa0da3154e7949af983b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b');
UPDATE "PriceHistory" SET "productId" = 'bs_10370' WHERE "productId" = 'p_aa0da3154e7949af983b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10370', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_aa0da3154e7949af983b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_aa0da3154e7949af983b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10370');
UPDATE "CartItem" SET "productId" = 'bs_10370' WHERE "productId" = 'p_aa0da3154e7949af983b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10370' AND a."id" = 'p_aa0da3154e7949af983b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b');
DELETE FROM "Product" WHERE "id" = 'p_aa0da3154e7949af983b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_aa0da3154e7949af983b');

-- Bo'tqa dobroye utro → Увелка,Dobroye utro, 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_356b921fc5044c6bad54', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_356b921fc5044c6bad54' AND b."id" = 'zl_16290'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_356b921fc5044c6bad54' AND y."productId" = 'zl_16290') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16290' WHERE "productId" = 'p_356b921fc5044c6bad54' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54');
UPDATE "PriceHistory" SET "productId" = 'zl_16290' WHERE "productId" = 'p_356b921fc5044c6bad54' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16290', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_356b921fc5044c6bad54' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_356b921fc5044c6bad54' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16290');
UPDATE "CartItem" SET "productId" = 'zl_16290' WHERE "productId" = 'p_356b921fc5044c6bad54' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16290' AND a."id" = 'p_356b921fc5044c6bad54' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54');
DELETE FROM "Product" WHERE "id" = 'p_356b921fc5044c6bad54' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_356b921fc5044c6bad54');

-- Turbo energetik 450 g → X-Turbo Focus Energy алюминий банка 0,45 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_9a2fbf797e66463882e7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9a2fbf797e66463882e7' AND b."id" = 'zl_22614'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9a2fbf797e66463882e7' AND y."productId" = 'zl_22614') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22614' WHERE "productId" = 'p_9a2fbf797e66463882e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7');
UPDATE "PriceHistory" SET "productId" = 'zl_22614' WHERE "productId" = 'p_9a2fbf797e66463882e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22614', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9a2fbf797e66463882e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9a2fbf797e66463882e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22614');
UPDATE "CartItem" SET "productId" = 'zl_22614' WHERE "productId" = 'p_9a2fbf797e66463882e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22614' AND a."id" = 'p_9a2fbf797e66463882e7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7');
DELETE FROM "Product" WHERE "id" = 'p_9a2fbf797e66463882e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_9a2fbf797e66463882e7');

-- Pinal → Pinal arzon
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f1eca2b0225c46c4b1d3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f1eca2b0225c46c4b1d3' AND b."id" = 'zn_r1319'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f1eca2b0225c46c4b1d3' AND y."productId" = 'zn_r1319') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1319' WHERE "productId" = 'p_f1eca2b0225c46c4b1d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3');
UPDATE "PriceHistory" SET "productId" = 'zn_r1319' WHERE "productId" = 'p_f1eca2b0225c46c4b1d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1319', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f1eca2b0225c46c4b1d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f1eca2b0225c46c4b1d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1319');
UPDATE "CartItem" SET "productId" = 'zn_r1319' WHERE "productId" = 'p_f1eca2b0225c46c4b1d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1319' AND a."id" = 'p_f1eca2b0225c46c4b1d3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3');
DELETE FROM "Product" WHERE "id" = 'p_f1eca2b0225c46c4b1d3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f1eca2b0225c46c4b1d3');

-- Kamalak tualet qog'ozi → камалак туалет когози
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8a26dfdbc41546a99f90', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8a26dfdbc41546a99f90' AND b."id" = 'an_23728'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8a26dfdbc41546a99f90' AND y."productId" = 'an_23728') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23728' WHERE "productId" = 'p_8a26dfdbc41546a99f90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90');
UPDATE "PriceHistory" SET "productId" = 'an_23728' WHERE "productId" = 'p_8a26dfdbc41546a99f90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23728', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8a26dfdbc41546a99f90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8a26dfdbc41546a99f90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23728');
UPDATE "CartItem" SET "productId" = 'an_23728' WHERE "productId" = 'p_8a26dfdbc41546a99f90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23728' AND a."id" = 'p_8a26dfdbc41546a99f90' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90');
DELETE FROM "Product" WHERE "id" = 'p_8a26dfdbc41546a99f90' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8a26dfdbc41546a99f90');

-- Zarqand kokiyes 170 g → Cookies berry Zarqand 170 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1f34f6aadf804b3fb41b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1f34f6aadf804b3fb41b' AND b."id" = 'zl_13339'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1f34f6aadf804b3fb41b' AND y."productId" = 'zl_13339') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13339' WHERE "productId" = 'p_1f34f6aadf804b3fb41b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b');
UPDATE "PriceHistory" SET "productId" = 'zl_13339' WHERE "productId" = 'p_1f34f6aadf804b3fb41b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13339', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1f34f6aadf804b3fb41b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1f34f6aadf804b3fb41b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13339');
UPDATE "CartItem" SET "productId" = 'zl_13339' WHERE "productId" = 'p_1f34f6aadf804b3fb41b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13339' AND a."id" = 'p_1f34f6aadf804b3fb41b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b');
DELETE FROM "Product" WHERE "id" = 'p_1f34f6aadf804b3fb41b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1f34f6aadf804b3fb41b');

-- Ben 50 g kruassan → BEN CROISSANT ASSORTI
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_227b966b6daf451a8bbd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_227b966b6daf451a8bbd' AND b."id" = 'an_21561'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_227b966b6daf451a8bbd' AND y."productId" = 'an_21561') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21561' WHERE "productId" = 'p_227b966b6daf451a8bbd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd');
UPDATE "PriceHistory" SET "productId" = 'an_21561' WHERE "productId" = 'p_227b966b6daf451a8bbd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21561', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_227b966b6daf451a8bbd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_227b966b6daf451a8bbd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21561');
UPDATE "CartItem" SET "productId" = 'an_21561' WHERE "productId" = 'p_227b966b6daf451a8bbd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21561' AND a."id" = 'p_227b966b6daf451a8bbd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd');
DELETE FROM "Product" WHERE "id" = 'p_227b966b6daf451a8bbd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_227b966b6daf451a8bbd');

-- Absolyut shampun 400 ml → Абсолуте Блик шампунь 400 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_294c713bd34a4c8782e5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_294c713bd34a4c8782e5' AND b."id" = 'zl_12264'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_294c713bd34a4c8782e5' AND y."productId" = 'zl_12264') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12264' WHERE "productId" = 'p_294c713bd34a4c8782e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5');
UPDATE "PriceHistory" SET "productId" = 'zl_12264' WHERE "productId" = 'p_294c713bd34a4c8782e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12264', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_294c713bd34a4c8782e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_294c713bd34a4c8782e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12264');
UPDATE "CartItem" SET "productId" = 'zl_12264' WHERE "productId" = 'p_294c713bd34a4c8782e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12264' AND a."id" = 'p_294c713bd34a4c8782e5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5');
DELETE FROM "Product" WHERE "id" = 'p_294c713bd34a4c8782e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_294c713bd34a4c8782e5');

-- Semichka 100 g mega → Mega семечки соленые 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c01cd3c01ec14e1da4ee', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c01cd3c01ec14e1da4ee' AND b."id" = 'an_17939'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c01cd3c01ec14e1da4ee' AND y."productId" = 'an_17939') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17939' WHERE "productId" = 'p_c01cd3c01ec14e1da4ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee');
UPDATE "PriceHistory" SET "productId" = 'an_17939' WHERE "productId" = 'p_c01cd3c01ec14e1da4ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17939', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c01cd3c01ec14e1da4ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c01cd3c01ec14e1da4ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17939');
UPDATE "CartItem" SET "productId" = 'an_17939' WHERE "productId" = 'p_c01cd3c01ec14e1da4ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17939' AND a."id" = 'p_c01cd3c01ec14e1da4ee' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee');
DELETE FROM "Product" WHERE "id" = 'p_c01cd3c01ec14e1da4ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c01cd3c01ec14e1da4ee');

-- Batonchik chio rio 30 g → Чио Рио батончик Яшкино 30 g 1 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_fa85b2b1ce1c460084ec', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fa85b2b1ce1c460084ec' AND b."id" = 'zl_22474'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fa85b2b1ce1c460084ec' AND y."productId" = 'zl_22474') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22474' WHERE "productId" = 'p_fa85b2b1ce1c460084ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec');
UPDATE "PriceHistory" SET "productId" = 'zl_22474' WHERE "productId" = 'p_fa85b2b1ce1c460084ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22474', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fa85b2b1ce1c460084ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fa85b2b1ce1c460084ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22474');
UPDATE "CartItem" SET "productId" = 'zl_22474' WHERE "productId" = 'p_fa85b2b1ce1c460084ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22474' AND a."id" = 'p_fa85b2b1ce1c460084ec' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec');
DELETE FROM "Product" WHERE "id" = 'p_fa85b2b1ce1c460084ec' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fa85b2b1ce1c460084ec');

-- Sersuv dolina apelsin → Сочная долина Апельсин 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d12cf6697f3048a79ed6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d12cf6697f3048a79ed6' AND b."id" = 'zl_22271'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d12cf6697f3048a79ed6' AND y."productId" = 'zl_22271') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22271' WHERE "productId" = 'p_d12cf6697f3048a79ed6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6');
UPDATE "PriceHistory" SET "productId" = 'zl_22271' WHERE "productId" = 'p_d12cf6697f3048a79ed6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22271', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d12cf6697f3048a79ed6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d12cf6697f3048a79ed6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22271');
UPDATE "CartItem" SET "productId" = 'zl_22271' WHERE "productId" = 'p_d12cf6697f3048a79ed6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22271' AND a."id" = 'p_d12cf6697f3048a79ed6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6');
DELETE FROM "Product" WHERE "id" = 'p_d12cf6697f3048a79ed6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d12cf6697f3048a79ed6');

-- Makkajo'xori rara → Кукуруза Нусса, Рара, 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_42fb05f3e9084f9caadb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_42fb05f3e9084f9caadb' AND b."id" = 'zl_22935'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_42fb05f3e9084f9caadb' AND y."productId" = 'zl_22935') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22935' WHERE "productId" = 'p_42fb05f3e9084f9caadb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb');
UPDATE "PriceHistory" SET "productId" = 'zl_22935' WHERE "productId" = 'p_42fb05f3e9084f9caadb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22935', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_42fb05f3e9084f9caadb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_42fb05f3e9084f9caadb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22935');
UPDATE "CartItem" SET "productId" = 'zl_22935' WHERE "productId" = 'p_42fb05f3e9084f9caadb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22935' AND a."id" = 'p_42fb05f3e9084f9caadb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb');
DELETE FROM "Product" WHERE "id" = 'p_42fb05f3e9084f9caadb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_42fb05f3e9084f9caadb');

-- Kent shokoladligi 350 g → Шоколадная паста Kent
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_1c4a50a957e2406684cc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1c4a50a957e2406684cc' AND b."id" = 'zl_16868'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1c4a50a957e2406684cc' AND y."productId" = 'zl_16868') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_16868' WHERE "productId" = 'p_1c4a50a957e2406684cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc');
UPDATE "PriceHistory" SET "productId" = 'zl_16868' WHERE "productId" = 'p_1c4a50a957e2406684cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16868', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1c4a50a957e2406684cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1c4a50a957e2406684cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16868');
UPDATE "CartItem" SET "productId" = 'zl_16868' WHERE "productId" = 'p_1c4a50a957e2406684cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16868' AND a."id" = 'p_1c4a50a957e2406684cc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc');
DELETE FROM "Product" WHERE "id" = 'p_1c4a50a957e2406684cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_1c4a50a957e2406684cc');

-- Bulochka toshken → Toshkent Bulochka bananli 280gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_ba52b98c0ac245dfbc9a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ba52b98c0ac245dfbc9a' AND b."id" = 'an_21450'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ba52b98c0ac245dfbc9a' AND y."productId" = 'an_21450') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_21450' WHERE "productId" = 'p_ba52b98c0ac245dfbc9a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a');
UPDATE "PriceHistory" SET "productId" = 'an_21450' WHERE "productId" = 'p_ba52b98c0ac245dfbc9a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_21450', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ba52b98c0ac245dfbc9a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ba52b98c0ac245dfbc9a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_21450');
UPDATE "CartItem" SET "productId" = 'an_21450' WHERE "productId" = 'p_ba52b98c0ac245dfbc9a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_21450' AND a."id" = 'p_ba52b98c0ac245dfbc9a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a');
DELETE FROM "Product" WHERE "id" = 'p_ba52b98c0ac245dfbc9a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_ba52b98c0ac245dfbc9a');

-- Uvelka grechka 800 g → Гречневая крупа Увелка природный источник витаминов 800гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f66be81be9f240459882', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f66be81be9f240459882' AND b."id" = 'zn_r2578'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f66be81be9f240459882' AND y."productId" = 'zn_r2578') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2578' WHERE "productId" = 'p_f66be81be9f240459882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882');
UPDATE "PriceHistory" SET "productId" = 'zn_r2578' WHERE "productId" = 'p_f66be81be9f240459882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2578', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f66be81be9f240459882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f66be81be9f240459882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2578');
UPDATE "CartItem" SET "productId" = 'zn_r2578' WHERE "productId" = 'p_f66be81be9f240459882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2578' AND a."id" = 'p_f66be81be9f240459882' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882');
DELETE FROM "Product" WHERE "id" = 'p_f66be81be9f240459882' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f66be81be9f240459882');

-- Else olcha choy → Else tea vishniya 125 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_50523635657c43c2a29e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_50523635657c43c2a29e' AND b."id" = 'an_14188'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_50523635657c43c2a29e' AND y."productId" = 'an_14188') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14188' WHERE "productId" = 'p_50523635657c43c2a29e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e');
UPDATE "PriceHistory" SET "productId" = 'an_14188' WHERE "productId" = 'p_50523635657c43c2a29e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14188', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_50523635657c43c2a29e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_50523635657c43c2a29e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14188');
UPDATE "CartItem" SET "productId" = 'an_14188' WHERE "productId" = 'p_50523635657c43c2a29e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14188' AND a."id" = 'p_50523635657c43c2a29e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e');
DELETE FROM "Product" WHERE "id" = 'p_50523635657c43c2a29e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_50523635657c43c2a29e');

-- Limonad kazbegi → Kazbegi, Limonade Feijoa бутилка 0,5 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d5cec998b1874e9691b2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d5cec998b1874e9691b2' AND b."id" = 'an_19398'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d5cec998b1874e9691b2' AND y."productId" = 'an_19398') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19398' WHERE "productId" = 'p_d5cec998b1874e9691b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2');
UPDATE "PriceHistory" SET "productId" = 'an_19398' WHERE "productId" = 'p_d5cec998b1874e9691b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19398', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d5cec998b1874e9691b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d5cec998b1874e9691b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19398');
UPDATE "CartItem" SET "productId" = 'an_19398' WHERE "productId" = 'p_d5cec998b1874e9691b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19398' AND a."id" = 'p_d5cec998b1874e9691b2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2');
DELETE FROM "Product" WHERE "id" = 'p_d5cec998b1874e9691b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d5cec998b1874e9691b2');

-- KitKat batonchik 40 g → Шоколадли батончик Kit-Kat 40 гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4c81bf703bb94061b050', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4c81bf703bb94061b050' AND b."id" = 'bs_20340'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4c81bf703bb94061b050' AND y."productId" = 'bs_20340') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20340' WHERE "productId" = 'p_4c81bf703bb94061b050' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050');
UPDATE "PriceHistory" SET "productId" = 'bs_20340' WHERE "productId" = 'p_4c81bf703bb94061b050' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20340', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4c81bf703bb94061b050' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4c81bf703bb94061b050' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20340');
UPDATE "CartItem" SET "productId" = 'bs_20340' WHERE "productId" = 'p_4c81bf703bb94061b050' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20340' AND a."id" = 'p_4c81bf703bb94061b050' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050');
DELETE FROM "Product" WHERE "id" = 'p_4c81bf703bb94061b050' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4c81bf703bb94061b050');

-- Gugu sovun → Gugu Oq suvin
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3649b83b557d4d24896f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3649b83b557d4d24896f' AND b."id" = 'an_15845'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3649b83b557d4d24896f' AND y."productId" = 'an_15845') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15845' WHERE "productId" = 'p_3649b83b557d4d24896f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f');
UPDATE "PriceHistory" SET "productId" = 'an_15845' WHERE "productId" = 'p_3649b83b557d4d24896f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15845', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3649b83b557d4d24896f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3649b83b557d4d24896f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15845');
UPDATE "CartItem" SET "productId" = 'an_15845' WHERE "productId" = 'p_3649b83b557d4d24896f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15845' AND a."id" = 'p_3649b83b557d4d24896f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f');
DELETE FROM "Product" WHERE "id" = 'p_3649b83b557d4d24896f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3649b83b557d4d24896f');

-- Rapira → Rapira lezva
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_6fafae04945640909b69', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6fafae04945640909b69' AND b."id" = 'zl_12165'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6fafae04945640909b69' AND y."productId" = 'zl_12165') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_12165' WHERE "productId" = 'p_6fafae04945640909b69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69');
UPDATE "PriceHistory" SET "productId" = 'zl_12165' WHERE "productId" = 'p_6fafae04945640909b69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_12165', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6fafae04945640909b69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6fafae04945640909b69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_12165');
UPDATE "CartItem" SET "productId" = 'zl_12165' WHERE "productId" = 'p_6fafae04945640909b69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_12165' AND a."id" = 'p_6fafae04945640909b69' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69');
DELETE FROM "Product" WHERE "id" = 'p_6fafae04945640909b69' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_6fafae04945640909b69');

-- Jo sovun 125 g → Туалетное мыло JO 125гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_16c2ca7bbae1471c90f3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_16c2ca7bbae1471c90f3' AND b."id" = 'an_12793'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_16c2ca7bbae1471c90f3' AND y."productId" = 'an_12793') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12793' WHERE "productId" = 'p_16c2ca7bbae1471c90f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3');
UPDATE "PriceHistory" SET "productId" = 'an_12793' WHERE "productId" = 'p_16c2ca7bbae1471c90f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_12793', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_16c2ca7bbae1471c90f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_16c2ca7bbae1471c90f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12793');
UPDATE "CartItem" SET "productId" = 'an_12793' WHERE "productId" = 'p_16c2ca7bbae1471c90f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12793' AND a."id" = 'p_16c2ca7bbae1471c90f3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3');
DELETE FROM "Product" WHERE "id" = 'p_16c2ca7bbae1471c90f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_16c2ca7bbae1471c90f3');

-- Kappuchino torabika → Tora Bika пакетчада Torabika Капучино 25 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_5d03ec319df842c4837b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5d03ec319df842c4837b' AND b."id" = 'zl_22146'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5d03ec319df842c4837b' AND y."productId" = 'zl_22146') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22146' WHERE "productId" = 'p_5d03ec319df842c4837b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b');
UPDATE "PriceHistory" SET "productId" = 'zl_22146' WHERE "productId" = 'p_5d03ec319df842c4837b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22146', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5d03ec319df842c4837b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5d03ec319df842c4837b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22146');
UPDATE "CartItem" SET "productId" = 'zl_22146' WHERE "productId" = 'p_5d03ec319df842c4837b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22146' AND a."id" = 'p_5d03ec319df842c4837b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b');
DELETE FROM "Product" WHERE "id" = 'p_5d03ec319df842c4837b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5d03ec319df842c4837b');

-- Colgate tish cho'tka premyer → Colgate, premiyer
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_63ab357821e54398aefa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_63ab357821e54398aefa' AND b."id" = 'zl_15170'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_63ab357821e54398aefa' AND y."productId" = 'zl_15170') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15170' WHERE "productId" = 'p_63ab357821e54398aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa');
UPDATE "PriceHistory" SET "productId" = 'zl_15170' WHERE "productId" = 'p_63ab357821e54398aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_15170', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_63ab357821e54398aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_63ab357821e54398aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15170');
UPDATE "CartItem" SET "productId" = 'zl_15170' WHERE "productId" = 'p_63ab357821e54398aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15170' AND a."id" = 'p_63ab357821e54398aefa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa');
DELETE FROM "Product" WHERE "id" = 'p_63ab357821e54398aefa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_63ab357821e54398aefa');

-- Sanfor aroma gel 750 g → Sanfor aroma
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3cea6a05d2f545f283f3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3cea6a05d2f545f283f3' AND b."id" = 'bs_20387'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3cea6a05d2f545f283f3' AND y."productId" = 'bs_20387') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20387' WHERE "productId" = 'p_3cea6a05d2f545f283f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3');
UPDATE "PriceHistory" SET "productId" = 'bs_20387' WHERE "productId" = 'p_3cea6a05d2f545f283f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20387', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3cea6a05d2f545f283f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3cea6a05d2f545f283f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20387');
UPDATE "CartItem" SET "productId" = 'bs_20387' WHERE "productId" = 'p_3cea6a05d2f545f283f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20387' AND a."id" = 'p_3cea6a05d2f545f283f3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3');
DELETE FROM "Product" WHERE "id" = 'p_3cea6a05d2f545f283f3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3cea6a05d2f545f283f3');

-- Kolbasa dlya nonushta shodlik → Shodlik dlya zaftrak
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a91d010d519d4563af7f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a91d010d519d4563af7f' AND b."id" = 'an_16902'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a91d010d519d4563af7f' AND y."productId" = 'an_16902') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16902' WHERE "productId" = 'p_a91d010d519d4563af7f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f');
UPDATE "PriceHistory" SET "productId" = 'an_16902' WHERE "productId" = 'p_a91d010d519d4563af7f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16902', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a91d010d519d4563af7f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a91d010d519d4563af7f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16902');
UPDATE "CartItem" SET "productId" = 'an_16902' WHERE "productId" = 'p_a91d010d519d4563af7f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16902' AND a."id" = 'p_a91d010d519d4563af7f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f');
DELETE FROM "Product" WHERE "id" = 'p_a91d010d519d4563af7f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a91d010d519d4563af7f');

-- Nillo mini keks 200 g → Nillo mini
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a16e872bc8644ed6a041', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a16e872bc8644ed6a041' AND b."id" = 'zn_r4652'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a16e872bc8644ed6a041' AND y."productId" = 'zn_r4652') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4652' WHERE "productId" = 'p_a16e872bc8644ed6a041' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041');
UPDATE "PriceHistory" SET "productId" = 'zn_r4652' WHERE "productId" = 'p_a16e872bc8644ed6a041' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4652', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a16e872bc8644ed6a041' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a16e872bc8644ed6a041' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4652');
UPDATE "CartItem" SET "productId" = 'zn_r4652' WHERE "productId" = 'p_a16e872bc8644ed6a041' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4652' AND a."id" = 'p_a16e872bc8644ed6a041' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041');
DELETE FROM "Product" WHERE "id" = 'p_a16e872bc8644ed6a041' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a16e872bc8644ed6a041');

-- Shokolad sato → Sato kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b9c56972231a43ed83f9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b9c56972231a43ed83f9' AND b."id" = 'zl_13089'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b9c56972231a43ed83f9' AND y."productId" = 'zl_13089') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13089' WHERE "productId" = 'p_b9c56972231a43ed83f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9');
UPDATE "PriceHistory" SET "productId" = 'zl_13089' WHERE "productId" = 'p_b9c56972231a43ed83f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13089', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b9c56972231a43ed83f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b9c56972231a43ed83f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13089');
UPDATE "CartItem" SET "productId" = 'zl_13089' WHERE "productId" = 'p_b9c56972231a43ed83f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13089' AND a."id" = 'p_b9c56972231a43ed83f9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9');
DELETE FROM "Product" WHERE "id" = 'p_b9c56972231a43ed83f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b9c56972231a43ed83f9');

-- Shokolad jeneva → Jeneva
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d54652b7c0ee4b48ad74', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d54652b7c0ee4b48ad74' AND b."id" = 'zl_13087'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d54652b7c0ee4b48ad74' AND y."productId" = 'zl_13087') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13087' WHERE "productId" = 'p_d54652b7c0ee4b48ad74' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74');
UPDATE "PriceHistory" SET "productId" = 'zl_13087' WHERE "productId" = 'p_d54652b7c0ee4b48ad74' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13087', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d54652b7c0ee4b48ad74' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d54652b7c0ee4b48ad74' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13087');
UPDATE "CartItem" SET "productId" = 'zl_13087' WHERE "productId" = 'p_d54652b7c0ee4b48ad74' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13087' AND a."id" = 'p_d54652b7c0ee4b48ad74' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74');
DELETE FROM "Product" WHERE "id" = 'p_d54652b7c0ee4b48ad74' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d54652b7c0ee4b48ad74');

-- Sosiskalar tigr Sherin → Sosiska tigr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_64f181df87df4c65b682', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_64f181df87df4c65b682' AND b."id" = 'zl_21370'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_64f181df87df4c65b682' AND y."productId" = 'zl_21370') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21370' WHERE "productId" = 'p_64f181df87df4c65b682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682');
UPDATE "PriceHistory" SET "productId" = 'zl_21370' WHERE "productId" = 'p_64f181df87df4c65b682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21370', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_64f181df87df4c65b682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_64f181df87df4c65b682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21370');
UPDATE "CartItem" SET "productId" = 'zl_21370' WHERE "productId" = 'p_64f181df87df4c65b682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21370' AND a."id" = 'p_64f181df87df4c65b682' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682');
DELETE FROM "Product" WHERE "id" = 'p_64f181df87df4c65b682' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_64f181df87df4c65b682');

-- Muzqaymoq krem bryule ays → Крем брюLE 85 г.130G
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_076a9bbc6c4448849d10', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_076a9bbc6c4448849d10' AND b."id" = 'zn_r5294'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_076a9bbc6c4448849d10' AND y."productId" = 'zn_r5294') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5294' WHERE "productId" = 'p_076a9bbc6c4448849d10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10');
UPDATE "PriceHistory" SET "productId" = 'zn_r5294' WHERE "productId" = 'p_076a9bbc6c4448849d10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5294', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_076a9bbc6c4448849d10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_076a9bbc6c4448849d10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5294');
UPDATE "CartItem" SET "productId" = 'zn_r5294' WHERE "productId" = 'p_076a9bbc6c4448849d10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5294' AND a."id" = 'p_076a9bbc6c4448849d10' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10');
DELETE FROM "Product" WHERE "id" = 'p_076a9bbc6c4448849d10' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_076a9bbc6c4448849d10');

-- Shokolad marvarid → Marvarid kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4fe651a0a14e4e6ea5a5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4fe651a0a14e4e6ea5a5' AND b."id" = 'zl_13088'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4fe651a0a14e4e6ea5a5' AND y."productId" = 'zl_13088') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13088' WHERE "productId" = 'p_4fe651a0a14e4e6ea5a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5');
UPDATE "PriceHistory" SET "productId" = 'zl_13088' WHERE "productId" = 'p_4fe651a0a14e4e6ea5a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13088', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4fe651a0a14e4e6ea5a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4fe651a0a14e4e6ea5a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13088');
UPDATE "CartItem" SET "productId" = 'zl_13088' WHERE "productId" = 'p_4fe651a0a14e4e6ea5a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13088' AND a."id" = 'p_4fe651a0a14e4e6ea5a5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5');
DELETE FROM "Product" WHERE "id" = 'p_4fe651a0a14e4e6ea5a5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4fe651a0a14e4e6ea5a5');

-- Sosiskalar yegerskiye Sherin → Sosiska egerski
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d58034b1cd4f40f88de2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d58034b1cd4f40f88de2' AND b."id" = 'zl_21338'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d58034b1cd4f40f88de2' AND y."productId" = 'zl_21338') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21338' WHERE "productId" = 'p_d58034b1cd4f40f88de2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2');
UPDATE "PriceHistory" SET "productId" = 'zl_21338' WHERE "productId" = 'p_d58034b1cd4f40f88de2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21338', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d58034b1cd4f40f88de2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d58034b1cd4f40f88de2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21338');
UPDATE "CartItem" SET "productId" = 'zl_21338' WHERE "productId" = 'p_d58034b1cd4f40f88de2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21338' AND a."id" = 'p_d58034b1cd4f40f88de2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2');
DELETE FROM "Product" WHERE "id" = 'p_d58034b1cd4f40f88de2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d58034b1cd4f40f88de2');

-- Kolbasa doktorskaya andalus sher → Andalus doktorskaya
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_32b5f546b7a84c55b90d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_32b5f546b7a84c55b90d' AND b."id" = 'zl_21325'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_32b5f546b7a84c55b90d' AND y."productId" = 'zl_21325') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21325' WHERE "productId" = 'p_32b5f546b7a84c55b90d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d');
UPDATE "PriceHistory" SET "productId" = 'zl_21325' WHERE "productId" = 'p_32b5f546b7a84c55b90d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21325', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_32b5f546b7a84c55b90d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_32b5f546b7a84c55b90d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21325');
UPDATE "CartItem" SET "productId" = 'zl_21325' WHERE "productId" = 'p_32b5f546b7a84c55b90d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21325' AND a."id" = 'p_32b5f546b7a84c55b90d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d');
DELETE FROM "Product" WHERE "id" = 'p_32b5f546b7a84c55b90d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_32b5f546b7a84c55b90d');

-- Muzqaymoq stakan xoshimiy → Hoshimiy мороженое 100г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_f124dbb0281142a6947a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f124dbb0281142a6947a' AND b."id" = 'zn_r765'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f124dbb0281142a6947a' AND y."productId" = 'zn_r765') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r765' WHERE "productId" = 'p_f124dbb0281142a6947a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a');
UPDATE "PriceHistory" SET "productId" = 'zn_r765' WHERE "productId" = 'p_f124dbb0281142a6947a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r765', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f124dbb0281142a6947a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f124dbb0281142a6947a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r765');
UPDATE "CartItem" SET "productId" = 'zn_r765' WHERE "productId" = 'p_f124dbb0281142a6947a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r765' AND a."id" = 'p_f124dbb0281142a6947a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a');
DELETE FROM "Product" WHERE "id" = 'p_f124dbb0281142a6947a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_f124dbb0281142a6947a');

-- Shokolad lyuks → LYUKS
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0ca50a32924e4f0e9c9f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0ca50a32924e4f0e9c9f' AND b."id" = 'zn_r5423'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0ca50a32924e4f0e9c9f' AND y."productId" = 'zn_r5423') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5423' WHERE "productId" = 'p_0ca50a32924e4f0e9c9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f');
UPDATE "PriceHistory" SET "productId" = 'zn_r5423' WHERE "productId" = 'p_0ca50a32924e4f0e9c9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5423', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0ca50a32924e4f0e9c9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0ca50a32924e4f0e9c9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5423');
UPDATE "CartItem" SET "productId" = 'zn_r5423' WHERE "productId" = 'p_0ca50a32924e4f0e9c9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5423' AND a."id" = 'p_0ca50a32924e4f0e9c9f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f');
DELETE FROM "Product" WHERE "id" = 'p_0ca50a32924e4f0e9c9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0ca50a32924e4f0e9c9f');

-- Banoffi vafli 20 g → banoffy
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_dee0702af38443789646', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dee0702af38443789646' AND b."id" = 'an_23713'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dee0702af38443789646' AND y."productId" = 'an_23713') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23713' WHERE "productId" = 'p_dee0702af38443789646' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646');
UPDATE "PriceHistory" SET "productId" = 'an_23713' WHERE "productId" = 'p_dee0702af38443789646' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23713', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dee0702af38443789646' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dee0702af38443789646' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23713');
UPDATE "CartItem" SET "productId" = 'an_23713' WHERE "productId" = 'p_dee0702af38443789646' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23713' AND a."id" = 'p_dee0702af38443789646' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646');
DELETE FROM "Product" WHERE "id" = 'p_dee0702af38443789646' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_dee0702af38443789646');

-- Shokolad Snickers mini → Snickers kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4d0d0e352fe74930bb0b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4d0d0e352fe74930bb0b' AND b."id" = 'zl_13456'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4d0d0e352fe74930bb0b' AND y."productId" = 'zl_13456') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13456' WHERE "productId" = 'p_4d0d0e352fe74930bb0b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b');
UPDATE "PriceHistory" SET "productId" = 'zl_13456' WHERE "productId" = 'p_4d0d0e352fe74930bb0b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13456', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4d0d0e352fe74930bb0b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4d0d0e352fe74930bb0b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13456');
UPDATE "CartItem" SET "productId" = 'zl_13456' WHERE "productId" = 'p_4d0d0e352fe74930bb0b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13456' AND a."id" = 'p_4d0d0e352fe74930bb0b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b');
DELETE FROM "Product" WHERE "id" = 'p_4d0d0e352fe74930bb0b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d0d0e352fe74930bb0b');

-- Pishloq sharq Sherin → Vostochniy sir
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_78744ef7030940309d66', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_78744ef7030940309d66' AND b."id" = 'zl_14506'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_78744ef7030940309d66' AND y."productId" = 'zl_14506') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14506' WHERE "productId" = 'p_78744ef7030940309d66' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66');
UPDATE "PriceHistory" SET "productId" = 'zl_14506' WHERE "productId" = 'p_78744ef7030940309d66' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14506', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_78744ef7030940309d66' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_78744ef7030940309d66' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14506');
UPDATE "CartItem" SET "productId" = 'zl_14506' WHERE "productId" = 'p_78744ef7030940309d66' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14506' AND a."id" = 'p_78744ef7030940309d66' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66');
DELETE FROM "Product" WHERE "id" = 'p_78744ef7030940309d66' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_78744ef7030940309d66');

-- Chortoq suv mevali 0.5 L → Chortoq, пэт бутылка 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c7946442b4094ec1b9fd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c7946442b4094ec1b9fd' AND b."id" = 'zl_10830'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c7946442b4094ec1b9fd' AND y."productId" = 'zl_10830') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10830' WHERE "productId" = 'p_c7946442b4094ec1b9fd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd');
UPDATE "PriceHistory" SET "productId" = 'zl_10830' WHERE "productId" = 'p_c7946442b4094ec1b9fd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10830', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c7946442b4094ec1b9fd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c7946442b4094ec1b9fd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10830');
UPDATE "CartItem" SET "productId" = 'zl_10830' WHERE "productId" = 'p_c7946442b4094ec1b9fd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10830' AND a."id" = 'p_c7946442b4094ec1b9fd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd');
DELETE FROM "Product" WHERE "id" = 'p_c7946442b4094ec1b9fd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7946442b4094ec1b9fd');

-- Muzqaymoq jazzi kivi → Djazzy 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_0e159d7d4c5f498da3a0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0e159d7d4c5f498da3a0' AND b."id" = 'zl_22025'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0e159d7d4c5f498da3a0' AND y."productId" = 'zl_22025') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22025' WHERE "productId" = 'p_0e159d7d4c5f498da3a0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0');
UPDATE "PriceHistory" SET "productId" = 'zl_22025' WHERE "productId" = 'p_0e159d7d4c5f498da3a0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22025', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0e159d7d4c5f498da3a0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0e159d7d4c5f498da3a0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22025');
UPDATE "CartItem" SET "productId" = 'zl_22025' WHERE "productId" = 'p_0e159d7d4c5f498da3a0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22025' AND a."id" = 'p_0e159d7d4c5f498da3a0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0');
DELETE FROM "Product" WHERE "id" = 'p_0e159d7d4c5f498da3a0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_0e159d7d4c5f498da3a0');

-- Tort praga o'rik → Praga kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_893a647de1b14b9abd15', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_893a647de1b14b9abd15' AND b."id" = 'zl_22967'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_893a647de1b14b9abd15' AND y."productId" = 'zl_22967') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22967' WHERE "productId" = 'p_893a647de1b14b9abd15' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15');
UPDATE "PriceHistory" SET "productId" = 'zl_22967' WHERE "productId" = 'p_893a647de1b14b9abd15' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22967', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_893a647de1b14b9abd15' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_893a647de1b14b9abd15' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22967');
UPDATE "CartItem" SET "productId" = 'zl_22967' WHERE "productId" = 'p_893a647de1b14b9abd15' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22967' AND a."id" = 'p_893a647de1b14b9abd15' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15');
DELETE FROM "Product" WHERE "id" = 'p_893a647de1b14b9abd15' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_893a647de1b14b9abd15');

-- Kolbasa alpiyskiy ruz → R/z alpeyski
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_e1d93ec165504e5d99cc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e1d93ec165504e5d99cc' AND b."id" = 'zl_21360'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_e1d93ec165504e5d99cc' AND y."productId" = 'zl_21360') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21360' WHERE "productId" = 'p_e1d93ec165504e5d99cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc');
UPDATE "PriceHistory" SET "productId" = 'zl_21360' WHERE "productId" = 'p_e1d93ec165504e5d99cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21360', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e1d93ec165504e5d99cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e1d93ec165504e5d99cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21360');
UPDATE "CartItem" SET "productId" = 'zl_21360' WHERE "productId" = 'p_e1d93ec165504e5d99cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21360' AND a."id" = 'p_e1d93ec165504e5d99cc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc');
DELETE FROM "Product" WHERE "id" = 'p_e1d93ec165504e5d99cc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_e1d93ec165504e5d99cc');

-- Ofarin yogurt Bomazza 280 g → Ofarin yogurt
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_bf507d223fe140239205', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_bf507d223fe140239205' AND b."id" = 'bs_20856'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_bf507d223fe140239205' AND y."productId" = 'bs_20856') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20856' WHERE "productId" = 'p_bf507d223fe140239205' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205');
UPDATE "PriceHistory" SET "productId" = 'bs_20856' WHERE "productId" = 'p_bf507d223fe140239205' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20856', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_bf507d223fe140239205' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_bf507d223fe140239205' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20856');
UPDATE "CartItem" SET "productId" = 'bs_20856' WHERE "productId" = 'p_bf507d223fe140239205' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20856' AND a."id" = 'p_bf507d223fe140239205' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205');
DELETE FROM "Product" WHERE "id" = 'p_bf507d223fe140239205' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_bf507d223fe140239205');

-- Sosiska Raduga ruz → RADUGA sasiska
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_afe48da6d9b8456eb2c5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_afe48da6d9b8456eb2c5' AND b."id" = 'bs_12095'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_afe48da6d9b8456eb2c5' AND y."productId" = 'bs_12095') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12095' WHERE "productId" = 'p_afe48da6d9b8456eb2c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5');
UPDATE "PriceHistory" SET "productId" = 'bs_12095' WHERE "productId" = 'p_afe48da6d9b8456eb2c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12095', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_afe48da6d9b8456eb2c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_afe48da6d9b8456eb2c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12095');
UPDATE "CartItem" SET "productId" = 'bs_12095' WHERE "productId" = 'p_afe48da6d9b8456eb2c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12095' AND a."id" = 'p_afe48da6d9b8456eb2c5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5');
DELETE FROM "Product" WHERE "id" = 'p_afe48da6d9b8456eb2c5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_afe48da6d9b8456eb2c5');

-- Choko break vafers 50 g → Choco break
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_07bb99e21b1f4bbfa50e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_07bb99e21b1f4bbfa50e' AND b."id" = 'zl_22335'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_07bb99e21b1f4bbfa50e' AND y."productId" = 'zl_22335') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22335' WHERE "productId" = 'p_07bb99e21b1f4bbfa50e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e');
UPDATE "PriceHistory" SET "productId" = 'zl_22335' WHERE "productId" = 'p_07bb99e21b1f4bbfa50e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22335', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_07bb99e21b1f4bbfa50e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_07bb99e21b1f4bbfa50e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22335');
UPDATE "CartItem" SET "productId" = 'zl_22335' WHERE "productId" = 'p_07bb99e21b1f4bbfa50e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22335' AND a."id" = 'p_07bb99e21b1f4bbfa50e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e');
DELETE FROM "Product" WHERE "id" = 'p_07bb99e21b1f4bbfa50e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_07bb99e21b1f4bbfa50e');

-- Nataxtari krem 0.5 L → Nataxtari0.5
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a1a5b305953c4008b75a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a1a5b305953c4008b75a' AND b."id" = 'zn_r7801'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a1a5b305953c4008b75a' AND y."productId" = 'zn_r7801') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7801' WHERE "productId" = 'p_a1a5b305953c4008b75a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a');
UPDATE "PriceHistory" SET "productId" = 'zn_r7801' WHERE "productId" = 'p_a1a5b305953c4008b75a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7801', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a1a5b305953c4008b75a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a1a5b305953c4008b75a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7801');
UPDATE "CartItem" SET "productId" = 'zn_r7801' WHERE "productId" = 'p_a1a5b305953c4008b75a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7801' AND a."id" = 'p_a1a5b305953c4008b75a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a');
DELETE FROM "Product" WHERE "id" = 'p_a1a5b305953c4008b75a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a1a5b305953c4008b75a');

-- Tayoqchalar choko sfad → Choka Palochka kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_952be838e0c848f38d2a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_952be838e0c848f38d2a' AND b."id" = 'zl_18812'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_952be838e0c848f38d2a' AND y."productId" = 'zl_18812') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18812' WHERE "productId" = 'p_952be838e0c848f38d2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a');
UPDATE "PriceHistory" SET "productId" = 'zl_18812' WHERE "productId" = 'p_952be838e0c848f38d2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18812', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_952be838e0c848f38d2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_952be838e0c848f38d2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18812');
UPDATE "CartItem" SET "productId" = 'zl_18812' WHERE "productId" = 'p_952be838e0c848f38d2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18812' AND a."id" = 'p_952be838e0c848f38d2a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a');
DELETE FROM "Product" WHERE "id" = 'p_952be838e0c848f38d2a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_952be838e0c848f38d2a');

-- Nescafe slass kopuchino → Nescafe капучино 18г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_84b42023b2f04be7a85a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_84b42023b2f04be7a85a' AND b."id" = 'zn_r7462'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_84b42023b2f04be7a85a' AND y."productId" = 'zn_r7462') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7462' WHERE "productId" = 'p_84b42023b2f04be7a85a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a');
UPDATE "PriceHistory" SET "productId" = 'zn_r7462' WHERE "productId" = 'p_84b42023b2f04be7a85a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7462', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_84b42023b2f04be7a85a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_84b42023b2f04be7a85a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7462');
UPDATE "CartItem" SET "productId" = 'zn_r7462' WHERE "productId" = 'p_84b42023b2f04be7a85a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7462' AND a."id" = 'p_84b42023b2f04be7a85a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a');
DELETE FROM "Product" WHERE "id" = 'p_84b42023b2f04be7a85a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_84b42023b2f04be7a85a');

-- Pishloq master ruz → Sir master
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7ae287d2855e4bf9bed8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7ae287d2855e4bf9bed8' AND b."id" = 'zl_21374'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7ae287d2855e4bf9bed8' AND y."productId" = 'zl_21374') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21374' WHERE "productId" = 'p_7ae287d2855e4bf9bed8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8');
UPDATE "PriceHistory" SET "productId" = 'zl_21374' WHERE "productId" = 'p_7ae287d2855e4bf9bed8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21374', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7ae287d2855e4bf9bed8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7ae287d2855e4bf9bed8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21374');
UPDATE "CartItem" SET "productId" = 'zl_21374' WHERE "productId" = 'p_7ae287d2855e4bf9bed8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21374' AND a."id" = 'p_7ae287d2855e4bf9bed8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8');
DELETE FROM "Product" WHERE "id" = 'p_7ae287d2855e4bf9bed8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7ae287d2855e4bf9bed8');

-- Olivia shampun 400 g → Olivia
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_23dbdac6e82f4395a063', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_23dbdac6e82f4395a063' AND b."id" = 'bs_13724'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_23dbdac6e82f4395a063' AND y."productId" = 'bs_13724') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13724' WHERE "productId" = 'p_23dbdac6e82f4395a063' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063');
UPDATE "PriceHistory" SET "productId" = 'bs_13724' WHERE "productId" = 'p_23dbdac6e82f4395a063' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13724', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_23dbdac6e82f4395a063' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_23dbdac6e82f4395a063' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13724');
UPDATE "CartItem" SET "productId" = 'bs_13724' WHERE "productId" = 'p_23dbdac6e82f4395a063' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13724' AND a."id" = 'p_23dbdac6e82f4395a063' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063');
DELETE FROM "Product" WHERE "id" = 'p_23dbdac6e82f4395a063' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_23dbdac6e82f4395a063');

-- Kolbasa sharq ruz → R/z vostochnaya
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_3c4386b4338a4aca9716', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_3c4386b4338a4aca9716' AND b."id" = 'zn_r3811'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_3c4386b4338a4aca9716' AND y."productId" = 'zn_r3811') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3811' WHERE "productId" = 'p_3c4386b4338a4aca9716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716');
UPDATE "PriceHistory" SET "productId" = 'zn_r3811' WHERE "productId" = 'p_3c4386b4338a4aca9716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3811', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_3c4386b4338a4aca9716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_3c4386b4338a4aca9716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3811');
UPDATE "CartItem" SET "productId" = 'zn_r3811' WHERE "productId" = 'p_3c4386b4338a4aca9716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3811' AND a."id" = 'p_3c4386b4338a4aca9716' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716');
DELETE FROM "Product" WHERE "id" = 'p_3c4386b4338a4aca9716' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_3c4386b4338a4aca9716');

-- Pirojnoe muborak → Muborak kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7893d32b26ce400bac04', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7893d32b26ce400bac04' AND b."id" = 'an_16681'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7893d32b26ce400bac04' AND y."productId" = 'an_16681') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16681' WHERE "productId" = 'p_7893d32b26ce400bac04' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04');
UPDATE "PriceHistory" SET "productId" = 'an_16681' WHERE "productId" = 'p_7893d32b26ce400bac04' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16681', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7893d32b26ce400bac04' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7893d32b26ce400bac04' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16681');
UPDATE "CartItem" SET "productId" = 'an_16681' WHERE "productId" = 'p_7893d32b26ce400bac04' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16681' AND a."id" = 'p_7893d32b26ce400bac04' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04');
DELETE FROM "Product" WHERE "id" = 'p_7893d32b26ce400bac04' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7893d32b26ce400bac04');

-- Saqich stix donali → жевательная.резинка.шт
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4d2e3e344c354baf91cd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4d2e3e344c354baf91cd' AND b."id" = 'an_14178'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4d2e3e344c354baf91cd' AND y."productId" = 'an_14178') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14178' WHERE "productId" = 'p_4d2e3e344c354baf91cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd');
UPDATE "PriceHistory" SET "productId" = 'an_14178' WHERE "productId" = 'p_4d2e3e344c354baf91cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14178', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4d2e3e344c354baf91cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4d2e3e344c354baf91cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14178');
UPDATE "CartItem" SET "productId" = 'an_14178' WHERE "productId" = 'p_4d2e3e344c354baf91cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14178' AND a."id" = 'p_4d2e3e344c354baf91cd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd');
DELETE FROM "Product" WHERE "id" = 'p_4d2e3e344c354baf91cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d2e3e344c354baf91cd');

-- Un 1sort 2 kg karima → Un 1 sort 2 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_01e77ed66b744022866e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_01e77ed66b744022866e' AND b."id" = 'an_24215'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_01e77ed66b744022866e' AND y."productId" = 'an_24215') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_24215' WHERE "productId" = 'p_01e77ed66b744022866e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e');
UPDATE "PriceHistory" SET "productId" = 'an_24215' WHERE "productId" = 'p_01e77ed66b744022866e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_24215', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_01e77ed66b744022866e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_01e77ed66b744022866e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_24215');
UPDATE "CartItem" SET "productId" = 'an_24215' WHERE "productId" = 'p_01e77ed66b744022866e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_24215' AND a."id" = 'p_01e77ed66b744022866e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e');
DELETE FROM "Product" WHERE "id" = 'p_01e77ed66b744022866e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_01e77ed66b744022866e');

-- Un 1sort 1 kg karima → Un 1 sort 1 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c7d5a482a253441caa37', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c7d5a482a253441caa37' AND b."id" = 'an_24216'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c7d5a482a253441caa37' AND y."productId" = 'an_24216') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_24216' WHERE "productId" = 'p_c7d5a482a253441caa37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37');
UPDATE "PriceHistory" SET "productId" = 'an_24216' WHERE "productId" = 'p_c7d5a482a253441caa37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_24216', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c7d5a482a253441caa37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c7d5a482a253441caa37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_24216');
UPDATE "CartItem" SET "productId" = 'an_24216' WHERE "productId" = 'p_c7d5a482a253441caa37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_24216' AND a."id" = 'p_c7d5a482a253441caa37' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37');
DELETE FROM "Product" WHERE "id" = 'p_c7d5a482a253441caa37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c7d5a482a253441caa37');

-- Muz stokan Mojito → Moxito muz
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_c45ce9cf98384c168e22', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c45ce9cf98384c168e22' AND b."id" = 'zl_14919'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c45ce9cf98384c168e22' AND y."productId" = 'zl_14919') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14919' WHERE "productId" = 'p_c45ce9cf98384c168e22' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22');
UPDATE "PriceHistory" SET "productId" = 'zl_14919' WHERE "productId" = 'p_c45ce9cf98384c168e22' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14919', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c45ce9cf98384c168e22' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c45ce9cf98384c168e22' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14919');
UPDATE "CartItem" SET "productId" = 'zl_14919' WHERE "productId" = 'p_c45ce9cf98384c168e22' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14919' AND a."id" = 'p_c45ce9cf98384c168e22' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22');
DELETE FROM "Product" WHERE "id" = 'p_c45ce9cf98384c168e22' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_c45ce9cf98384c168e22');

-- Nisholdi qimmat → Nisholdi
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_8ae703c9e4cf4a79bff1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8ae703c9e4cf4a79bff1' AND b."id" = 'zn_r4941'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8ae703c9e4cf4a79bff1' AND y."productId" = 'zn_r4941') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4941' WHERE "productId" = 'p_8ae703c9e4cf4a79bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1');
UPDATE "PriceHistory" SET "productId" = 'zn_r4941' WHERE "productId" = 'p_8ae703c9e4cf4a79bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4941', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8ae703c9e4cf4a79bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8ae703c9e4cf4a79bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4941');
UPDATE "CartItem" SET "productId" = 'zn_r4941' WHERE "productId" = 'p_8ae703c9e4cf4a79bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4941' AND a."id" = 'p_8ae703c9e4cf4a79bff1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1');
DELETE FROM "Product" WHERE "id" = 'p_8ae703c9e4cf4a79bff1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_8ae703c9e4cf4a79bff1');

-- Isko limon pechenni → limon pechenye
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4ac72a55052b4015941e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4ac72a55052b4015941e' AND b."id" = 'bs_12197'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4ac72a55052b4015941e' AND y."productId" = 'bs_12197') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12197' WHERE "productId" = 'p_4ac72a55052b4015941e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e');
UPDATE "PriceHistory" SET "productId" = 'bs_12197' WHERE "productId" = 'p_4ac72a55052b4015941e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12197', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4ac72a55052b4015941e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4ac72a55052b4015941e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12197');
UPDATE "CartItem" SET "productId" = 'bs_12197' WHERE "productId" = 'p_4ac72a55052b4015941e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12197' AND a."id" = 'p_4ac72a55052b4015941e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e');
DELETE FROM "Product" WHERE "id" = 'p_4ac72a55052b4015941e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4ac72a55052b4015941e');

-- Azelit formula → azelit
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_5a0b6030312a40f5a3b5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5a0b6030312a40f5a3b5' AND b."id" = 'zn_r3452'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5a0b6030312a40f5a3b5' AND y."productId" = 'zn_r3452') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3452' WHERE "productId" = 'p_5a0b6030312a40f5a3b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5');
UPDATE "PriceHistory" SET "productId" = 'zn_r3452' WHERE "productId" = 'p_5a0b6030312a40f5a3b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3452', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5a0b6030312a40f5a3b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5a0b6030312a40f5a3b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3452');
UPDATE "CartItem" SET "productId" = 'zn_r3452' WHERE "productId" = 'p_5a0b6030312a40f5a3b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3452' AND a."id" = 'p_5a0b6030312a40f5a3b5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5');
DELETE FROM "Product" WHERE "id" = 'p_5a0b6030312a40f5a3b5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5a0b6030312a40f5a3b5');

-- Svetpay snikersli pechenye → snkersli pechenye
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_b559e108f6844a20ab78', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b559e108f6844a20ab78' AND b."id" = 'bs_12253'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b559e108f6844a20ab78' AND y."productId" = 'bs_12253') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12253' WHERE "productId" = 'p_b559e108f6844a20ab78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78');
UPDATE "PriceHistory" SET "productId" = 'bs_12253' WHERE "productId" = 'p_b559e108f6844a20ab78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12253', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b559e108f6844a20ab78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b559e108f6844a20ab78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12253');
UPDATE "CartItem" SET "productId" = 'bs_12253' WHERE "productId" = 'p_b559e108f6844a20ab78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12253' AND a."id" = 'p_b559e108f6844a20ab78' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78');
DELETE FROM "Product" WHERE "id" = 'p_b559e108f6844a20ab78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_b559e108f6844a20ab78');

-- Pampers dafna 4 → dafna 4
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_7eebf1baa3dc496298a9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7eebf1baa3dc496298a9' AND b."id" = 'an_18562'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7eebf1baa3dc496298a9' AND y."productId" = 'an_18562') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18562' WHERE "productId" = 'p_7eebf1baa3dc496298a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9');
UPDATE "PriceHistory" SET "productId" = 'an_18562' WHERE "productId" = 'p_7eebf1baa3dc496298a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18562', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7eebf1baa3dc496298a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7eebf1baa3dc496298a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18562');
UPDATE "CartItem" SET "productId" = 'an_18562' WHERE "productId" = 'p_7eebf1baa3dc496298a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18562' AND a."id" = 'p_7eebf1baa3dc496298a9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9');
DELETE FROM "Product" WHERE "id" = 'p_7eebf1baa3dc496298a9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_7eebf1baa3dc496298a9');

-- Piprava adjika Maheev → maxeevi adjika 190g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_2d748e8ad4c040a68d4b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2d748e8ad4c040a68d4b' AND b."id" = 'zn_r4623'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2d748e8ad4c040a68d4b' AND y."productId" = 'zn_r4623') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4623' WHERE "productId" = 'p_2d748e8ad4c040a68d4b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b');
UPDATE "PriceHistory" SET "productId" = 'zn_r4623' WHERE "productId" = 'p_2d748e8ad4c040a68d4b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4623', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2d748e8ad4c040a68d4b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2d748e8ad4c040a68d4b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4623');
UPDATE "CartItem" SET "productId" = 'zn_r4623' WHERE "productId" = 'p_2d748e8ad4c040a68d4b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4623' AND a."id" = 'p_2d748e8ad4c040a68d4b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b');
DELETE FROM "Product" WHERE "id" = 'p_2d748e8ad4c040a68d4b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_2d748e8ad4c040a68d4b');

-- Golden kake → GOLDEN KG
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_02131fbc88904fffbe2e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_02131fbc88904fffbe2e' AND b."id" = 'an_14784'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_02131fbc88904fffbe2e' AND y."productId" = 'an_14784') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14784' WHERE "productId" = 'p_02131fbc88904fffbe2e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e');
UPDATE "PriceHistory" SET "productId" = 'an_14784' WHERE "productId" = 'p_02131fbc88904fffbe2e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14784', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_02131fbc88904fffbe2e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_02131fbc88904fffbe2e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14784');
UPDATE "CartItem" SET "productId" = 'an_14784' WHERE "productId" = 'p_02131fbc88904fffbe2e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14784' AND a."id" = 'p_02131fbc88904fffbe2e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e');
DELETE FROM "Product" WHERE "id" = 'p_02131fbc88904fffbe2e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_02131fbc88904fffbe2e');

-- Dom zastolye → Zastoliya 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_a76d5a2f97584d48946c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a76d5a2f97584d48946c' AND b."id" = 'zl_21228'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a76d5a2f97584d48946c' AND y."productId" = 'zl_21228') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21228' WHERE "productId" = 'p_a76d5a2f97584d48946c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c');
UPDATE "PriceHistory" SET "productId" = 'zl_21228' WHERE "productId" = 'p_a76d5a2f97584d48946c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21228', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a76d5a2f97584d48946c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a76d5a2f97584d48946c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21228');
UPDATE "CartItem" SET "productId" = 'zl_21228' WHERE "productId" = 'p_a76d5a2f97584d48946c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21228' AND a."id" = 'p_a76d5a2f97584d48946c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c');
DELETE FROM "Product" WHERE "id" = 'p_a76d5a2f97584d48946c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_a76d5a2f97584d48946c');

-- Akarachka uychi → Akarachka kgli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_99e7cd2f3fb348139d72', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_99e7cd2f3fb348139d72' AND b."id" = 'zl_14827'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_99e7cd2f3fb348139d72' AND y."productId" = 'zl_14827') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14827' WHERE "productId" = 'p_99e7cd2f3fb348139d72' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72');
UPDATE "PriceHistory" SET "productId" = 'zl_14827' WHERE "productId" = 'p_99e7cd2f3fb348139d72' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14827', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_99e7cd2f3fb348139d72' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_99e7cd2f3fb348139d72' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14827');
UPDATE "CartItem" SET "productId" = 'zl_14827' WHERE "productId" = 'p_99e7cd2f3fb348139d72' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14827' AND a."id" = 'p_99e7cd2f3fb348139d72' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72');
DELETE FROM "Product" WHERE "id" = 'p_99e7cd2f3fb348139d72' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_99e7cd2f3fb348139d72');

-- Kokteyl Nesquik 1 L → Nesquik  1л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_5335d2d49d484c4b8b34', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5335d2d49d484c4b8b34' AND b."id" = 'an_12884'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5335d2d49d484c4b8b34' AND y."productId" = 'an_12884') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12884' WHERE "productId" = 'p_5335d2d49d484c4b8b34' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34');
UPDATE "PriceHistory" SET "productId" = 'an_12884' WHERE "productId" = 'p_5335d2d49d484c4b8b34' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_12884', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5335d2d49d484c4b8b34' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5335d2d49d484c4b8b34' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12884');
UPDATE "CartItem" SET "productId" = 'an_12884' WHERE "productId" = 'p_5335d2d49d484c4b8b34' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12884' AND a."id" = 'p_5335d2d49d484c4b8b34' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34');
DELETE FROM "Product" WHERE "id" = 'p_5335d2d49d484c4b8b34' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_5335d2d49d484c4b8b34');

-- Golen uychi → Golen kgli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_4d3b2654e4184d5d9228', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4d3b2654e4184d5d9228' AND b."id" = 'zl_14825'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4d3b2654e4184d5d9228' AND y."productId" = 'zl_14825') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14825' WHERE "productId" = 'p_4d3b2654e4184d5d9228' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228');
UPDATE "PriceHistory" SET "productId" = 'zl_14825' WHERE "productId" = 'p_4d3b2654e4184d5d9228' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14825', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4d3b2654e4184d5d9228' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4d3b2654e4184d5d9228' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14825');
UPDATE "CartItem" SET "productId" = 'zl_14825' WHERE "productId" = 'p_4d3b2654e4184d5d9228' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14825' AND a."id" = 'p_4d3b2654e4184d5d9228' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228');
DELETE FROM "Product" WHERE "id" = 'p_4d3b2654e4184d5d9228' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_4d3b2654e4184d5d9228');

-- Mandarin mayda → MANDARIN KG
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_d51fb2f226f44ec0beab', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d51fb2f226f44ec0beab' AND b."id" = 'an_14654'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d51fb2f226f44ec0beab' AND y."productId" = 'an_14654') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14654' WHERE "productId" = 'p_d51fb2f226f44ec0beab' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab');
UPDATE "PriceHistory" SET "productId" = 'an_14654' WHERE "productId" = 'p_d51fb2f226f44ec0beab' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14654', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d51fb2f226f44ec0beab' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d51fb2f226f44ec0beab' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14654');
UPDATE "CartItem" SET "productId" = 'an_14654' WHERE "productId" = 'p_d51fb2f226f44ec0beab' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14654' AND a."id" = 'p_d51fb2f226f44ec0beab' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab');
DELETE FROM "Product" WHERE "id" = 'p_d51fb2f226f44ec0beab' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_d51fb2f226f44ec0beab');

-- Vetchina navruz → Vetchina
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv2_p_fc9326785d124e859ab5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fc9326785d124e859ab5' AND b."id" = 'zn_r5141'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fc9326785d124e859ab5' AND y."productId" = 'zn_r5141') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5141' WHERE "productId" = 'p_fc9326785d124e859ab5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5');
UPDATE "PriceHistory" SET "productId" = 'zn_r5141' WHERE "productId" = 'p_fc9326785d124e859ab5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5141', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fc9326785d124e859ab5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fc9326785d124e859ab5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5141');
UPDATE "CartItem" SET "productId" = 'zn_r5141' WHERE "productId" = 'p_fc9326785d124e859ab5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5141' AND a."id" = 'p_fc9326785d124e859ab5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5');
DELETE FROM "Product" WHERE "id" = 'p_fc9326785d124e859ab5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv2_p_fc9326785d124e859ab5');

-- In-store pairs: 18

-- Sirok engil 35 g → Engil sirok
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_9e56f76eb9894f95a216', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9e56f76eb9894f95a216' AND b."id" = 'an_16933'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_9e56f76eb9894f95a216') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_9e56f76eb9894f95a216' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'an_16933' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_9e56f76eb9894f95a216' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216');
DELETE FROM "Price" WHERE "productId" = 'p_9e56f76eb9894f95a216' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16933', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9e56f76eb9894f95a216' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9e56f76eb9894f95a216' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16933');
UPDATE "CartItem" SET "productId" = 'an_16933' WHERE "productId" = 'p_9e56f76eb9894f95a216' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16933' AND a."id" = 'p_9e56f76eb9894f95a216' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216');
DELETE FROM "Product" WHERE "id" = 'p_9e56f76eb9894f95a216' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_9e56f76eb9894f95a216');

-- Lal anar 1 L → Lal Anaar, апельсинли пэт бутилка 1 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_89896ef4e43b4e3584f6', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_89896ef4e43b4e3584f6' AND b."id" = 'an_22917'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_89896ef4e43b4e3584f6') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_89896ef4e43b4e3584f6' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'an_22917' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_89896ef4e43b4e3584f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6');
DELETE FROM "Price" WHERE "productId" = 'p_89896ef4e43b4e3584f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22917', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_89896ef4e43b4e3584f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_89896ef4e43b4e3584f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22917');
UPDATE "CartItem" SET "productId" = 'an_22917' WHERE "productId" = 'p_89896ef4e43b4e3584f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22917' AND a."id" = 'p_89896ef4e43b4e3584f6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6');
DELETE FROM "Product" WHERE "id" = 'p_89896ef4e43b4e3584f6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_89896ef4e43b4e3584f6');

-- Tish chutka demaks → Demaks tish chutka
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_88366bae7da440fcb2cd', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_88366bae7da440fcb2cd' AND b."id" = 'p_0bcd39e3997c46c48c6e'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_88366bae7da440fcb2cd') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_88366bae7da440fcb2cd' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_0bcd39e3997c46c48c6e' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_88366bae7da440fcb2cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd');
DELETE FROM "Price" WHERE "productId" = 'p_88366bae7da440fcb2cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_0bcd39e3997c46c48c6e', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_88366bae7da440fcb2cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_88366bae7da440fcb2cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_0bcd39e3997c46c48c6e');
UPDATE "CartItem" SET "productId" = 'p_0bcd39e3997c46c48c6e' WHERE "productId" = 'p_88366bae7da440fcb2cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_0bcd39e3997c46c48c6e' AND a."id" = 'p_88366bae7da440fcb2cd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd');
DELETE FROM "Product" WHERE "id" = 'p_88366bae7da440fcb2cd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_88366bae7da440fcb2cd');

-- Nestle pyure 90 g → Pyure Nestle 90 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_5996f904846141669c41', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5996f904846141669c41' AND b."id" = 'p_b90b6172ccf1482987d6'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_5996f904846141669c41') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_5996f904846141669c41' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_b90b6172ccf1482987d6' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_5996f904846141669c41' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41');
DELETE FROM "Price" WHERE "productId" = 'p_5996f904846141669c41' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_b90b6172ccf1482987d6', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5996f904846141669c41' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5996f904846141669c41' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_b90b6172ccf1482987d6');
UPDATE "CartItem" SET "productId" = 'p_b90b6172ccf1482987d6' WHERE "productId" = 'p_5996f904846141669c41' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_b90b6172ccf1482987d6' AND a."id" = 'p_5996f904846141669c41' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41');
DELETE FROM "Product" WHERE "id" = 'p_5996f904846141669c41' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_5996f904846141669c41');

-- Milliy tuz 3 kg → Tuz Milliy 3 kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_94c69e953ba34f0a96e8', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_94c69e953ba34f0a96e8' AND b."id" = 'p_c27f1125e7904c0aa7f8'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_94c69e953ba34f0a96e8') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_94c69e953ba34f0a96e8' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_c27f1125e7904c0aa7f8' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_94c69e953ba34f0a96e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8');
DELETE FROM "Price" WHERE "productId" = 'p_94c69e953ba34f0a96e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_c27f1125e7904c0aa7f8', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_94c69e953ba34f0a96e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_94c69e953ba34f0a96e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_c27f1125e7904c0aa7f8');
UPDATE "CartItem" SET "productId" = 'p_c27f1125e7904c0aa7f8' WHERE "productId" = 'p_94c69e953ba34f0a96e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_c27f1125e7904c0aa7f8' AND a."id" = 'p_94c69e953ba34f0a96e8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8');
DELETE FROM "Product" WHERE "id" = 'p_94c69e953ba34f0a96e8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_94c69e953ba34f0a96e8');

-- Dadu 110 g muzqaymoq → Dadu ice cream
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_65ad22587c314084bfc7', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_65ad22587c314084bfc7' AND b."id" = 'bs_21213'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_65ad22587c314084bfc7') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_65ad22587c314084bfc7' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'bs_21213' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_65ad22587c314084bfc7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7');
DELETE FROM "Price" WHERE "productId" = 'p_65ad22587c314084bfc7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21213', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_65ad22587c314084bfc7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_65ad22587c314084bfc7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21213');
UPDATE "CartItem" SET "productId" = 'bs_21213' WHERE "productId" = 'p_65ad22587c314084bfc7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21213' AND a."id" = 'p_65ad22587c314084bfc7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7');
DELETE FROM "Product" WHERE "id" = 'p_65ad22587c314084bfc7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_65ad22587c314084bfc7');

-- Nutrilak 300 g sariq → Nutrilak sariq 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_95e9f46f5c8a4f84aa8f', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_95e9f46f5c8a4f84aa8f' AND b."id" = 'p_f413c35d35064af18bdb'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_95e9f46f5c8a4f84aa8f') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_95e9f46f5c8a4f84aa8f' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_f413c35d35064af18bdb' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_95e9f46f5c8a4f84aa8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f');
DELETE FROM "Price" WHERE "productId" = 'p_95e9f46f5c8a4f84aa8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_f413c35d35064af18bdb', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_95e9f46f5c8a4f84aa8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_95e9f46f5c8a4f84aa8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_f413c35d35064af18bdb');
UPDATE "CartItem" SET "productId" = 'p_f413c35d35064af18bdb' WHERE "productId" = 'p_95e9f46f5c8a4f84aa8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_f413c35d35064af18bdb' AND a."id" = 'p_95e9f46f5c8a4f84aa8f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f');
DELETE FROM "Product" WHERE "id" = 'p_95e9f46f5c8a4f84aa8f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_95e9f46f5c8a4f84aa8f');

-- Registaratsiya a5 → Registratsiya a5
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_a9f383f9af54464bb45a', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a9f383f9af54464bb45a' AND b."id" = 'p_ee2046d142414647a8e4'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_a9f383f9af54464bb45a') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_a9f383f9af54464bb45a' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_ee2046d142414647a8e4' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_a9f383f9af54464bb45a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a');
DELETE FROM "Price" WHERE "productId" = 'p_a9f383f9af54464bb45a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_ee2046d142414647a8e4', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a9f383f9af54464bb45a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a9f383f9af54464bb45a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_ee2046d142414647a8e4');
UPDATE "CartItem" SET "productId" = 'p_ee2046d142414647a8e4' WHERE "productId" = 'p_a9f383f9af54464bb45a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_ee2046d142414647a8e4' AND a."id" = 'p_a9f383f9af54464bb45a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a');
DELETE FROM "Product" WHERE "id" = 'p_a9f383f9af54464bb45a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a9f383f9af54464bb45a');

-- Vitagum → Vitogum
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_a32aef22f5ee4ce7bacf', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a32aef22f5ee4ce7bacf' AND b."id" = 'p_4c5cc9b888da4cf6b598'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_a32aef22f5ee4ce7bacf') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_a32aef22f5ee4ce7bacf' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_4c5cc9b888da4cf6b598' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_a32aef22f5ee4ce7bacf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf');
DELETE FROM "Price" WHERE "productId" = 'p_a32aef22f5ee4ce7bacf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_4c5cc9b888da4cf6b598', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a32aef22f5ee4ce7bacf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a32aef22f5ee4ce7bacf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_4c5cc9b888da4cf6b598');
UPDATE "CartItem" SET "productId" = 'p_4c5cc9b888da4cf6b598' WHERE "productId" = 'p_a32aef22f5ee4ce7bacf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_4c5cc9b888da4cf6b598' AND a."id" = 'p_a32aef22f5ee4ce7bacf' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf');
DELETE FROM "Product" WHERE "id" = 'p_a32aef22f5ee4ce7bacf' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_a32aef22f5ee4ce7bacf');

-- Trup kg → Turup
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_d04bf91d456148608f3a', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d04bf91d456148608f3a' AND b."id" = 'zl_22905'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_d04bf91d456148608f3a') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_d04bf91d456148608f3a' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_22905' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_d04bf91d456148608f3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a');
DELETE FROM "Price" WHERE "productId" = 'p_d04bf91d456148608f3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22905', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d04bf91d456148608f3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d04bf91d456148608f3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22905');
UPDATE "CartItem" SET "productId" = 'zl_22905' WHERE "productId" = 'p_d04bf91d456148608f3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22905' AND a."id" = 'p_d04bf91d456148608f3a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a');
DELETE FROM "Product" WHERE "id" = 'p_d04bf91d456148608f3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_d04bf91d456148608f3a');

-- Sirok Musaffo 40 g → Musaffo sirok
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_66a350f1ce954d4f839f', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_66a350f1ce954d4f839f' AND b."id" = 'zl_16325'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_66a350f1ce954d4f839f') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_66a350f1ce954d4f839f' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_16325' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_66a350f1ce954d4f839f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f');
DELETE FROM "Price" WHERE "productId" = 'p_66a350f1ce954d4f839f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_16325', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_66a350f1ce954d4f839f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_66a350f1ce954d4f839f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_16325');
UPDATE "CartItem" SET "productId" = 'zl_16325' WHERE "productId" = 'p_66a350f1ce954d4f839f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_16325' AND a."id" = 'p_66a350f1ce954d4f839f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f');
DELETE FROM "Product" WHERE "id" = 'p_66a350f1ce954d4f839f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_66a350f1ce954d4f839f');

-- Is oladigan 2mt → Is oladigan
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_faea23af333341218d78', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_faea23af333341218d78' AND b."id" = 'p_6b65faaef46844aebb89'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_faea23af333341218d78') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_faea23af333341218d78' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_6b65faaef46844aebb89' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_faea23af333341218d78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78');
DELETE FROM "Price" WHERE "productId" = 'p_faea23af333341218d78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_6b65faaef46844aebb89', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_faea23af333341218d78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_faea23af333341218d78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_6b65faaef46844aebb89');
UPDATE "CartItem" SET "productId" = 'p_6b65faaef46844aebb89' WHERE "productId" = 'p_faea23af333341218d78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_6b65faaef46844aebb89' AND a."id" = 'p_faea23af333341218d78' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78');
DELETE FROM "Product" WHERE "id" = 'p_faea23af333341218d78' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_faea23af333341218d78');

-- Atlas muzqaymoq → Atlas muzqaymoq 80 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_34d3364891ff4f7085bd', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_34d3364891ff4f7085bd' AND b."id" = 'p_0af897d4e3be43299c3d'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_34d3364891ff4f7085bd') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_34d3364891ff4f7085bd' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_0af897d4e3be43299c3d' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_34d3364891ff4f7085bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd');
DELETE FROM "Price" WHERE "productId" = 'p_34d3364891ff4f7085bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_0af897d4e3be43299c3d', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_34d3364891ff4f7085bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_34d3364891ff4f7085bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_0af897d4e3be43299c3d');
UPDATE "CartItem" SET "productId" = 'p_0af897d4e3be43299c3d' WHERE "productId" = 'p_34d3364891ff4f7085bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_0af897d4e3be43299c3d' AND a."id" = 'p_34d3364891ff4f7085bd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd');
DELETE FROM "Product" WHERE "id" = 'p_34d3364891ff4f7085bd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_34d3364891ff4f7085bd');

-- Fresh lemonade 045 → Fresh lemonade
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_368039a051d64822b967', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_368039a051d64822b967' AND b."id" = 'p_3ddeff00ca0e4804a0b9'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_368039a051d64822b967') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_368039a051d64822b967' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_3ddeff00ca0e4804a0b9' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_368039a051d64822b967' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967');
DELETE FROM "Price" WHERE "productId" = 'p_368039a051d64822b967' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_3ddeff00ca0e4804a0b9', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_368039a051d64822b967' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_368039a051d64822b967' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_3ddeff00ca0e4804a0b9');
UPDATE "CartItem" SET "productId" = 'p_3ddeff00ca0e4804a0b9' WHERE "productId" = 'p_368039a051d64822b967' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_3ddeff00ca0e4804a0b9' AND a."id" = 'p_368039a051d64822b967' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967');
DELETE FROM "Product" WHERE "id" = 'p_368039a051d64822b967' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_368039a051d64822b967');

-- Lady speyed stik → Lady speyed stisk 45 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_c59bfaff8ef74833838c', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c59bfaff8ef74833838c' AND b."id" = 'p_05053cf382144347bf21'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_c59bfaff8ef74833838c') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_c59bfaff8ef74833838c' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_05053cf382144347bf21' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_c59bfaff8ef74833838c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c');
DELETE FROM "Price" WHERE "productId" = 'p_c59bfaff8ef74833838c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_05053cf382144347bf21', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c59bfaff8ef74833838c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c59bfaff8ef74833838c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_05053cf382144347bf21');
UPDATE "CartItem" SET "productId" = 'p_05053cf382144347bf21' WHERE "productId" = 'p_c59bfaff8ef74833838c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_05053cf382144347bf21' AND a."id" = 'p_c59bfaff8ef74833838c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c');
DELETE FROM "Product" WHERE "id" = 'p_c59bfaff8ef74833838c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_c59bfaff8ef74833838c');

-- Kids xeppi → Xeppi kids 1
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_169586b4f0714c77a70b', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_169586b4f0714c77a70b' AND b."id" = 'p_4874abb8045443ceb92c'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_169586b4f0714c77a70b') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_169586b4f0714c77a70b' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_4874abb8045443ceb92c' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_169586b4f0714c77a70b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b');
DELETE FROM "Price" WHERE "productId" = 'p_169586b4f0714c77a70b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'p_4874abb8045443ceb92c', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_169586b4f0714c77a70b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_169586b4f0714c77a70b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'p_4874abb8045443ceb92c');
UPDATE "CartItem" SET "productId" = 'p_4874abb8045443ceb92c' WHERE "productId" = 'p_169586b4f0714c77a70b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'p_4874abb8045443ceb92c' AND a."id" = 'p_169586b4f0714c77a70b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b');
DELETE FROM "Product" WHERE "id" = 'p_169586b4f0714c77a70b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_169586b4f0714c77a70b');

-- Naturella garox → Naturale gorox 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_0c92ec174f9541e4bd7d', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0c92ec174f9541e4bd7d' AND b."id" = 'zl_22875'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_0c92ec174f9541e4bd7d') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_0c92ec174f9541e4bd7d' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_22875' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_0c92ec174f9541e4bd7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d');
DELETE FROM "Price" WHERE "productId" = 'p_0c92ec174f9541e4bd7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22875', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0c92ec174f9541e4bd7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0c92ec174f9541e4bd7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22875');
UPDATE "CartItem" SET "productId" = 'zl_22875' WHERE "productId" = 'p_0c92ec174f9541e4bd7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22875' AND a."id" = 'p_0c92ec174f9541e4bd7d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d');
DELETE FROM "Product" WHERE "id" = 'p_0c92ec174f9541e4bd7d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_0c92ec174f9541e4bd7d');

-- Krember vafli → Krember vafli 280 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgi_p_e8cfb43a595a4fb0abb2', a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_e8cfb43a595a4fb0abb2' AND b."id" = 'zl_22051'
  AND (SELECT count(*) FROM "Price" WHERE "productId" = 'p_e8cfb43a595a4fb0abb2') = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'p_e8cfb43a595a4fb0abb2' AND "storeId" = 'vodiy-market')
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = 'zl_22051' AND "storeId" = 'vodiy-market') ON CONFLICT ("id") DO NOTHING;
DELETE FROM "PriceHistory" WHERE "productId" = 'p_e8cfb43a595a4fb0abb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2');
DELETE FROM "Price" WHERE "productId" = 'p_e8cfb43a595a4fb0abb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22051', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_e8cfb43a595a4fb0abb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_e8cfb43a595a4fb0abb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22051');
UPDATE "CartItem" SET "productId" = 'zl_22051' WHERE "productId" = 'p_e8cfb43a595a4fb0abb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22051' AND a."id" = 'p_e8cfb43a595a4fb0abb2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2');
DELETE FROM "Product" WHERE "id" = 'p_e8cfb43a595a4fb0abb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgi_p_e8cfb43a595a4fb0abb2');
