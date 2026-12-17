-- Vodiy Market listed these products under its own short Latin names, so the import
-- made separate cards for products other stores already had ("Chips Lay's 70 g" / "Lay's 70 g").
-- Each pair: same brand, size and flavour, price close. Vodiy's price moves to the existing card
-- together with its price history; the Vodiy-only card is removed (kept in ProductMerge, can be undone).

-- Dr pepper → DR PEPPER, 330ML
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_d1a62f5deaa84ef081d2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d1a62f5deaa84ef081d2' AND b."id" = 'zn_r8062'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d1a62f5deaa84ef081d2' AND y."productId" = 'zn_r8062') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r8062' WHERE "productId" = 'p_d1a62f5deaa84ef081d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2');
UPDATE "PriceHistory" SET "productId" = 'zn_r8062' WHERE "productId" = 'p_d1a62f5deaa84ef081d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r8062', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d1a62f5deaa84ef081d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d1a62f5deaa84ef081d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r8062');
UPDATE "CartItem" SET "productId" = 'zn_r8062' WHERE "productId" = 'p_d1a62f5deaa84ef081d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r8062' AND a."id" = 'p_d1a62f5deaa84ef081d2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2');
DELETE FROM "Product" WHERE "id" = 'p_d1a62f5deaa84ef081d2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d1a62f5deaa84ef081d2');

-- Qahva qora karta 95 g → КОФЕ ЧЕРНАЯ КАРТА 95Г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_4227572ca4294c42ab95', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4227572ca4294c42ab95' AND b."id" = 'bs_12129'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4227572ca4294c42ab95' AND y."productId" = 'bs_12129') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12129' WHERE "productId" = 'p_4227572ca4294c42ab95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95');
UPDATE "PriceHistory" SET "productId" = 'bs_12129' WHERE "productId" = 'p_4227572ca4294c42ab95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12129', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4227572ca4294c42ab95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4227572ca4294c42ab95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12129');
UPDATE "CartItem" SET "productId" = 'bs_12129' WHERE "productId" = 'p_4227572ca4294c42ab95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12129' AND a."id" = 'p_4227572ca4294c42ab95' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95');
DELETE FROM "Product" WHERE "id" = 'p_4227572ca4294c42ab95' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4227572ca4294c42ab95');

-- Konti jivinka 1 kg → KONTI JEVINKA
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_eb3ad400dab749ec81ba', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_eb3ad400dab749ec81ba' AND b."id" = 'an_18784'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_eb3ad400dab749ec81ba' AND y."productId" = 'an_18784') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_18784' WHERE "productId" = 'p_eb3ad400dab749ec81ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba');
UPDATE "PriceHistory" SET "productId" = 'an_18784' WHERE "productId" = 'p_eb3ad400dab749ec81ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_18784', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_eb3ad400dab749ec81ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_eb3ad400dab749ec81ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_18784');
UPDATE "CartItem" SET "productId" = 'an_18784' WHERE "productId" = 'p_eb3ad400dab749ec81ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_18784' AND a."id" = 'p_eb3ad400dab749ec81ba' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba');
DELETE FROM "Product" WHERE "id" = 'p_eb3ad400dab749ec81ba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eb3ad400dab749ec81ba');

-- Nanji pergamentaya qog'oz → nanji pergamentnaya bumaga
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_7fe00ccb368843a0b8e3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7fe00ccb368843a0b8e3' AND b."id" = 'bs_20649'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7fe00ccb368843a0b8e3' AND y."productId" = 'bs_20649') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20649' WHERE "productId" = 'p_7fe00ccb368843a0b8e3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3');
UPDATE "PriceHistory" SET "productId" = 'bs_20649' WHERE "productId" = 'p_7fe00ccb368843a0b8e3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20649', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7fe00ccb368843a0b8e3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7fe00ccb368843a0b8e3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20649');
UPDATE "CartItem" SET "productId" = 'bs_20649' WHERE "productId" = 'p_7fe00ccb368843a0b8e3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20649' AND a."id" = 'p_7fe00ccb368843a0b8e3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3');
DELETE FROM "Product" WHERE "id" = 'p_7fe00ccb368843a0b8e3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7fe00ccb368843a0b8e3');

-- Sting 449 g → Sting, алюминий банка 0.449 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_ea304f4af5764418b131', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ea304f4af5764418b131' AND b."id" = 'zl_18320'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ea304f4af5764418b131' AND y."productId" = 'zl_18320') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18320' WHERE "productId" = 'p_ea304f4af5764418b131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131');
UPDATE "PriceHistory" SET "productId" = 'zl_18320' WHERE "productId" = 'p_ea304f4af5764418b131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18320', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ea304f4af5764418b131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ea304f4af5764418b131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18320');
UPDATE "CartItem" SET "productId" = 'zl_18320' WHERE "productId" = 'p_ea304f4af5764418b131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18320' AND a."id" = 'p_ea304f4af5764418b131' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131');
DELETE FROM "Product" WHERE "id" = 'p_ea304f4af5764418b131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ea304f4af5764418b131');

-- Ak 45 500 ml → AK45 500ML
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_85ff714bee8845ba8374', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_85ff714bee8845ba8374' AND b."id" = 'an_22301'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_85ff714bee8845ba8374' AND y."productId" = 'an_22301') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22301' WHERE "productId" = 'p_85ff714bee8845ba8374' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374');
UPDATE "PriceHistory" SET "productId" = 'an_22301' WHERE "productId" = 'p_85ff714bee8845ba8374' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22301', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_85ff714bee8845ba8374' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_85ff714bee8845ba8374' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22301');
UPDATE "CartItem" SET "productId" = 'an_22301' WHERE "productId" = 'p_85ff714bee8845ba8374' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22301' AND a."id" = 'p_85ff714bee8845ba8374' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374');
DELETE FROM "Product" WHERE "id" = 'p_85ff714bee8845ba8374' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_85ff714bee8845ba8374');

-- Dizzi 450 g → Dizzy Original алюминий банка 0,45 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_7a33c260757c4d158ece', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7a33c260757c4d158ece' AND b."id" = 'zl_21516'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7a33c260757c4d158ece' AND y."productId" = 'zl_21516') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21516' WHERE "productId" = 'p_7a33c260757c4d158ece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece');
UPDATE "PriceHistory" SET "productId" = 'zl_21516' WHERE "productId" = 'p_7a33c260757c4d158ece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21516', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7a33c260757c4d158ece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7a33c260757c4d158ece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21516');
UPDATE "CartItem" SET "productId" = 'zl_21516' WHERE "productId" = 'p_7a33c260757c4d158ece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21516' AND a."id" = 'p_7a33c260757c4d158ece' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece');
DELETE FROM "Product" WHERE "id" = 'p_7a33c260757c4d158ece' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7a33c260757c4d158ece');

-- Verita → Verita 3tali
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_c7c10c878a64439d9ad3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c7c10c878a64439d9ad3' AND b."id" = 'zn_r6039'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c7c10c878a64439d9ad3' AND y."productId" = 'zn_r6039') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6039' WHERE "productId" = 'p_c7c10c878a64439d9ad3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3');
UPDATE "PriceHistory" SET "productId" = 'zn_r6039' WHERE "productId" = 'p_c7c10c878a64439d9ad3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6039', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c7c10c878a64439d9ad3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c7c10c878a64439d9ad3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6039');
UPDATE "CartItem" SET "productId" = 'zn_r6039' WHERE "productId" = 'p_c7c10c878a64439d9ad3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6039' AND a."id" = 'p_c7c10c878a64439d9ad3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3');
DELETE FROM "Product" WHERE "id" = 'p_c7c10c878a64439d9ad3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c7c10c878a64439d9ad3');

-- Bruni mini 19 g → Bruni mini kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a1dc1b07ddf14e6382c8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a1dc1b07ddf14e6382c8' AND b."id" = 'zl_13055'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a1dc1b07ddf14e6382c8' AND y."productId" = 'zl_13055') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13055' WHERE "productId" = 'p_a1dc1b07ddf14e6382c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8');
UPDATE "PriceHistory" SET "productId" = 'zl_13055' WHERE "productId" = 'p_a1dc1b07ddf14e6382c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13055', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a1dc1b07ddf14e6382c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a1dc1b07ddf14e6382c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13055');
UPDATE "CartItem" SET "productId" = 'zl_13055' WHERE "productId" = 'p_a1dc1b07ddf14e6382c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13055' AND a."id" = 'p_a1dc1b07ddf14e6382c8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8');
DELETE FROM "Product" WHERE "id" = 'p_a1dc1b07ddf14e6382c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a1dc1b07ddf14e6382c8');

-- Xopster 450 ml → Hopster 0.45
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_1bcf073a0360429babb7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1bcf073a0360429babb7' AND b."id" = 'zl_22699'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1bcf073a0360429babb7' AND y."productId" = 'zl_22699') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22699' WHERE "productId" = 'p_1bcf073a0360429babb7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7');
UPDATE "PriceHistory" SET "productId" = 'zl_22699' WHERE "productId" = 'p_1bcf073a0360429babb7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22699', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1bcf073a0360429babb7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1bcf073a0360429babb7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22699');
UPDATE "CartItem" SET "productId" = 'zl_22699' WHERE "productId" = 'p_1bcf073a0360429babb7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22699' AND a."id" = 'p_1bcf073a0360429babb7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7');
DELETE FROM "Product" WHERE "id" = 'p_1bcf073a0360429babb7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1bcf073a0360429babb7');

-- Nastenka 265 g → Настенька
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_2f4fd75e51bb41f3ba37', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2f4fd75e51bb41f3ba37' AND b."id" = 'an_17895'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2f4fd75e51bb41f3ba37' AND y."productId" = 'an_17895') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17895' WHERE "productId" = 'p_2f4fd75e51bb41f3ba37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37');
UPDATE "PriceHistory" SET "productId" = 'an_17895' WHERE "productId" = 'p_2f4fd75e51bb41f3ba37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17895', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2f4fd75e51bb41f3ba37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2f4fd75e51bb41f3ba37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17895');
UPDATE "CartItem" SET "productId" = 'an_17895' WHERE "productId" = 'p_2f4fd75e51bb41f3ba37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17895' AND a."id" = 'p_2f4fd75e51bb41f3ba37' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37');
DELETE FROM "Product" WHERE "id" = 'p_2f4fd75e51bb41f3ba37' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2f4fd75e51bb41f3ba37');

-- Vazelin → Vazelin 20 мл.
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_416d73976d3840118e5c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_416d73976d3840118e5c' AND b."id" = 'zn_r6246'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_416d73976d3840118e5c' AND y."productId" = 'zn_r6246') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6246' WHERE "productId" = 'p_416d73976d3840118e5c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c');
UPDATE "PriceHistory" SET "productId" = 'zn_r6246' WHERE "productId" = 'p_416d73976d3840118e5c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6246', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_416d73976d3840118e5c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_416d73976d3840118e5c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6246');
UPDATE "CartItem" SET "productId" = 'zn_r6246' WHERE "productId" = 'p_416d73976d3840118e5c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6246' AND a."id" = 'p_416d73976d3840118e5c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c');
DELETE FROM "Product" WHERE "id" = 'p_416d73976d3840118e5c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_416d73976d3840118e5c');

-- Pinchuza katta → PINCHUZA KATTA 5 TALI DONA
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_2112a291099e4cbda7ae', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2112a291099e4cbda7ae' AND b."id" = 'an_14589'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2112a291099e4cbda7ae' AND y."productId" = 'an_14589') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14589' WHERE "productId" = 'p_2112a291099e4cbda7ae' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae');
UPDATE "PriceHistory" SET "productId" = 'an_14589' WHERE "productId" = 'p_2112a291099e4cbda7ae' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14589', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2112a291099e4cbda7ae' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2112a291099e4cbda7ae' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14589');
UPDATE "CartItem" SET "productId" = 'an_14589' WHERE "productId" = 'p_2112a291099e4cbda7ae' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14589' AND a."id" = 'p_2112a291099e4cbda7ae' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae');
DELETE FROM "Product" WHERE "id" = 'p_2112a291099e4cbda7ae' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2112a291099e4cbda7ae');

-- Kafe pele b 50 g → Cafe Pele 50гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_57b53ecbcf244484b4fc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_57b53ecbcf244484b4fc' AND b."id" = 'zn_r6513'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_57b53ecbcf244484b4fc' AND y."productId" = 'zn_r6513') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6513' WHERE "productId" = 'p_57b53ecbcf244484b4fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc');
UPDATE "PriceHistory" SET "productId" = 'zn_r6513' WHERE "productId" = 'p_57b53ecbcf244484b4fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6513', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_57b53ecbcf244484b4fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_57b53ecbcf244484b4fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6513');
UPDATE "CartItem" SET "productId" = 'zn_r6513' WHERE "productId" = 'p_57b53ecbcf244484b4fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6513' AND a."id" = 'p_57b53ecbcf244484b4fc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc');
DELETE FROM "Product" WHERE "id" = 'p_57b53ecbcf244484b4fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_57b53ecbcf244484b4fc');

-- Kafe pele b 100 g → CAFE PELE 100гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_00ae15f14a3047cd8e0e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_00ae15f14a3047cd8e0e' AND b."id" = 'zn_r6511'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_00ae15f14a3047cd8e0e' AND y."productId" = 'zn_r6511') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6511' WHERE "productId" = 'p_00ae15f14a3047cd8e0e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e');
UPDATE "PriceHistory" SET "productId" = 'zn_r6511' WHERE "productId" = 'p_00ae15f14a3047cd8e0e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6511', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_00ae15f14a3047cd8e0e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_00ae15f14a3047cd8e0e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6511');
UPDATE "CartItem" SET "productId" = 'zn_r6511' WHERE "productId" = 'p_00ae15f14a3047cd8e0e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6511' AND a."id" = 'p_00ae15f14a3047cd8e0e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e');
DELETE FROM "Product" WHERE "id" = 'p_00ae15f14a3047cd8e0e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_00ae15f14a3047cd8e0e');

-- Chokokrem 500 g → Chococream 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_47efafe292d347079df6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_47efafe292d347079df6' AND b."id" = 'zl_10015'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_47efafe292d347079df6' AND y."productId" = 'zl_10015') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10015' WHERE "productId" = 'p_47efafe292d347079df6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6');
UPDATE "PriceHistory" SET "productId" = 'zl_10015' WHERE "productId" = 'p_47efafe292d347079df6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10015', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_47efafe292d347079df6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_47efafe292d347079df6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10015');
UPDATE "CartItem" SET "productId" = 'zl_10015' WHERE "productId" = 'p_47efafe292d347079df6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10015' AND a."id" = 'p_47efafe292d347079df6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6');
DELETE FROM "Product" WHERE "id" = 'p_47efafe292d347079df6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_47efafe292d347079df6');

-- Ole kg li → OLE 14gr  kgli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_4e1da0633f0747b6954d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4e1da0633f0747b6954d' AND b."id" = 'zn_r7474'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4e1da0633f0747b6954d' AND y."productId" = 'zn_r7474') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7474' WHERE "productId" = 'p_4e1da0633f0747b6954d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d');
UPDATE "PriceHistory" SET "productId" = 'zn_r7474' WHERE "productId" = 'p_4e1da0633f0747b6954d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7474', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4e1da0633f0747b6954d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4e1da0633f0747b6954d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7474');
UPDATE "CartItem" SET "productId" = 'zn_r7474' WHERE "productId" = 'p_4e1da0633f0747b6954d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7474' AND a."id" = 'p_4e1da0633f0747b6954d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d');
DELETE FROM "Product" WHERE "id" = 'p_4e1da0633f0747b6954d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e1da0633f0747b6954d');

-- Kelechek 450 g → Kelechek, шиша бутилка 0.45 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_95996e72ed5647b68eaa', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_95996e72ed5647b68eaa' AND b."id" = 'zl_11094'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_95996e72ed5647b68eaa' AND y."productId" = 'zl_11094') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11094' WHERE "productId" = 'p_95996e72ed5647b68eaa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa');
UPDATE "PriceHistory" SET "productId" = 'zl_11094' WHERE "productId" = 'p_95996e72ed5647b68eaa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11094', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_95996e72ed5647b68eaa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_95996e72ed5647b68eaa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11094');
UPDATE "CartItem" SET "productId" = 'zl_11094' WHERE "productId" = 'p_95996e72ed5647b68eaa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11094' AND a."id" = 'p_95996e72ed5647b68eaa' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa');
DELETE FROM "Product" WHERE "id" = 'p_95996e72ed5647b68eaa' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_95996e72ed5647b68eaa');

-- Kulupnay → КЛУБНИКА
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_761ba30e2c8740faa795', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_761ba30e2c8740faa795' AND b."id" = 'an_17295'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_761ba30e2c8740faa795' AND y."productId" = 'an_17295') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17295' WHERE "productId" = 'p_761ba30e2c8740faa795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795');
UPDATE "PriceHistory" SET "productId" = 'an_17295' WHERE "productId" = 'p_761ba30e2c8740faa795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17295', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_761ba30e2c8740faa795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_761ba30e2c8740faa795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17295');
UPDATE "CartItem" SET "productId" = 'an_17295' WHERE "productId" = 'p_761ba30e2c8740faa795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17295' AND a."id" = 'p_761ba30e2c8740faa795' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795');
DELETE FROM "Product" WHERE "id" = 'p_761ba30e2c8740faa795' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_761ba30e2c8740faa795');

-- Bexamad 500 g → Behamad 0,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b0d1c4e037684edeb753', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b0d1c4e037684edeb753' AND b."id" = 'zl_22126'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b0d1c4e037684edeb753' AND y."productId" = 'zl_22126') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22126' WHERE "productId" = 'p_b0d1c4e037684edeb753' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753');
UPDATE "PriceHistory" SET "productId" = 'zl_22126' WHERE "productId" = 'p_b0d1c4e037684edeb753' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22126', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b0d1c4e037684edeb753' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b0d1c4e037684edeb753' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22126');
UPDATE "CartItem" SET "productId" = 'zl_22126' WHERE "productId" = 'p_b0d1c4e037684edeb753' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22126' AND a."id" = 'p_b0d1c4e037684edeb753' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753');
DELETE FROM "Product" WHERE "id" = 'p_b0d1c4e037684edeb753' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b0d1c4e037684edeb753');

-- Pinchuza → PINCHUZA  5 TALI
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_aebf1935bf09406a87f9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_aebf1935bf09406a87f9' AND b."id" = 'an_13528'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_aebf1935bf09406a87f9' AND y."productId" = 'an_13528') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13528' WHERE "productId" = 'p_aebf1935bf09406a87f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9');
UPDATE "PriceHistory" SET "productId" = 'an_13528' WHERE "productId" = 'p_aebf1935bf09406a87f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_13528', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_aebf1935bf09406a87f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_aebf1935bf09406a87f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13528');
UPDATE "CartItem" SET "productId" = 'an_13528' WHERE "productId" = 'p_aebf1935bf09406a87f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13528' AND a."id" = 'p_aebf1935bf09406a87f9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9');
DELETE FROM "Product" WHERE "id" = 'p_aebf1935bf09406a87f9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_aebf1935bf09406a87f9');

-- Mitti pop kake → Mitti pop cake
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_f49598dabcde4d29a3de', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f49598dabcde4d29a3de' AND b."id" = 'zl_17862'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f49598dabcde4d29a3de' AND y."productId" = 'zl_17862') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17862' WHERE "productId" = 'p_f49598dabcde4d29a3de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de');
UPDATE "PriceHistory" SET "productId" = 'zl_17862' WHERE "productId" = 'p_f49598dabcde4d29a3de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_17862', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f49598dabcde4d29a3de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f49598dabcde4d29a3de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17862');
UPDATE "CartItem" SET "productId" = 'zl_17862' WHERE "productId" = 'p_f49598dabcde4d29a3de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17862' AND a."id" = 'p_f49598dabcde4d29a3de' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de');
DELETE FROM "Product" WHERE "id" = 'p_f49598dabcde4d29a3de' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f49598dabcde4d29a3de');

-- Picnic 80 g → пикник 80 гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_9eeb7bd0c3814f9f8466', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9eeb7bd0c3814f9f8466' AND b."id" = 'an_19290'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9eeb7bd0c3814f9f8466' AND y."productId" = 'an_19290') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19290' WHERE "productId" = 'p_9eeb7bd0c3814f9f8466' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466');
UPDATE "PriceHistory" SET "productId" = 'an_19290' WHERE "productId" = 'p_9eeb7bd0c3814f9f8466' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19290', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9eeb7bd0c3814f9f8466' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9eeb7bd0c3814f9f8466' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19290');
UPDATE "CartItem" SET "productId" = 'an_19290' WHERE "productId" = 'p_9eeb7bd0c3814f9f8466' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19290' AND a."id" = 'p_9eeb7bd0c3814f9f8466' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466');
DELETE FROM "Product" WHERE "id" = 'p_9eeb7bd0c3814f9f8466' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9eeb7bd0c3814f9f8466');

-- Chokokrem 300 g → Chococream, 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6835567542744870b4e4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6835567542744870b4e4' AND b."id" = 'zl_10011'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6835567542744870b4e4' AND y."productId" = 'zl_10011') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10011' WHERE "productId" = 'p_6835567542744870b4e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4');
UPDATE "PriceHistory" SET "productId" = 'zl_10011' WHERE "productId" = 'p_6835567542744870b4e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10011', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6835567542744870b4e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6835567542744870b4e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10011');
UPDATE "CartItem" SET "productId" = 'zl_10011' WHERE "productId" = 'p_6835567542744870b4e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10011' AND a."id" = 'p_6835567542744870b4e4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4');
DELETE FROM "Product" WHERE "id" = 'p_6835567542744870b4e4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6835567542744870b4e4');

-- Chokokrem 400 g → Chococream 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_2b34e46ec91e4a1096c6', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2b34e46ec91e4a1096c6' AND b."id" = 'zl_19917'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2b34e46ec91e4a1096c6' AND y."productId" = 'zl_19917') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19917' WHERE "productId" = 'p_2b34e46ec91e4a1096c6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6');
UPDATE "PriceHistory" SET "productId" = 'zl_19917' WHERE "productId" = 'p_2b34e46ec91e4a1096c6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_19917', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2b34e46ec91e4a1096c6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2b34e46ec91e4a1096c6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19917');
UPDATE "CartItem" SET "productId" = 'zl_19917' WHERE "productId" = 'p_2b34e46ec91e4a1096c6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19917' AND a."id" = 'p_2b34e46ec91e4a1096c6' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6');
DELETE FROM "Product" WHERE "id" = 'p_2b34e46ec91e4a1096c6' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2b34e46ec91e4a1096c6');

-- Chokokrem 600 g → Chococream, 600 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a080306435d547668d5e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a080306435d547668d5e' AND b."id" = 'zl_10016'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a080306435d547668d5e' AND y."productId" = 'zl_10016') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10016' WHERE "productId" = 'p_a080306435d547668d5e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e');
UPDATE "PriceHistory" SET "productId" = 'zl_10016' WHERE "productId" = 'p_a080306435d547668d5e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10016', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a080306435d547668d5e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a080306435d547668d5e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10016');
UPDATE "CartItem" SET "productId" = 'zl_10016' WHERE "productId" = 'p_a080306435d547668d5e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10016' AND a."id" = 'p_a080306435d547668d5e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e');
DELETE FROM "Product" WHERE "id" = 'p_a080306435d547668d5e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a080306435d547668d5e');

-- Chokokrem 900 g → Chococream, 900 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_5d5a96b678fe496fa7e5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5d5a96b678fe496fa7e5' AND b."id" = 'zl_10017'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5d5a96b678fe496fa7e5' AND y."productId" = 'zl_10017') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10017' WHERE "productId" = 'p_5d5a96b678fe496fa7e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5');
UPDATE "PriceHistory" SET "productId" = 'zl_10017' WHERE "productId" = 'p_5d5a96b678fe496fa7e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10017', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5d5a96b678fe496fa7e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5d5a96b678fe496fa7e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10017');
UPDATE "CartItem" SET "productId" = 'zl_10017' WHERE "productId" = 'p_5d5a96b678fe496fa7e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10017' AND a."id" = 'p_5d5a96b678fe496fa7e5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5');
DELETE FROM "Product" WHERE "id" = 'p_5d5a96b678fe496fa7e5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5d5a96b678fe496fa7e5');

-- Ketchup moravka 300 g → Kepchut ''moravka'' 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_c999a820ea724004b935', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c999a820ea724004b935' AND b."id" = 'zl_20597'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c999a820ea724004b935' AND y."productId" = 'zl_20597') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20597' WHERE "productId" = 'p_c999a820ea724004b935' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935');
UPDATE "PriceHistory" SET "productId" = 'zl_20597' WHERE "productId" = 'p_c999a820ea724004b935' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20597', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c999a820ea724004b935' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c999a820ea724004b935' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20597');
UPDATE "CartItem" SET "productId" = 'zl_20597' WHERE "productId" = 'p_c999a820ea724004b935' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20597' AND a."id" = 'p_c999a820ea724004b935' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935');
DELETE FROM "Product" WHERE "id" = 'p_c999a820ea724004b935' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c999a820ea724004b935');

-- Balam kruassan → БАЛАМ КУРАССАН 45 Г
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_714a855be2f647e7b924', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_714a855be2f647e7b924' AND b."id" = 'an_23398'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_714a855be2f647e7b924' AND y."productId" = 'an_23398') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23398' WHERE "productId" = 'p_714a855be2f647e7b924' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924');
UPDATE "PriceHistory" SET "productId" = 'an_23398' WHERE "productId" = 'p_714a855be2f647e7b924' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23398', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_714a855be2f647e7b924' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_714a855be2f647e7b924' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23398');
UPDATE "CartItem" SET "productId" = 'an_23398' WHERE "productId" = 'p_714a855be2f647e7b924' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23398' AND a."id" = 'p_714a855be2f647e7b924' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924');
DELETE FROM "Product" WHERE "id" = 'p_714a855be2f647e7b924' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_714a855be2f647e7b924');

-- Muzqaymoq italiano 450 g → Italyano marojna
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_dd3bcccd42764d68a837', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_dd3bcccd42764d68a837' AND b."id" = 'zn_r1145'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_dd3bcccd42764d68a837' AND y."productId" = 'zn_r1145') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1145' WHERE "productId" = 'p_dd3bcccd42764d68a837' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837');
UPDATE "PriceHistory" SET "productId" = 'zn_r1145' WHERE "productId" = 'p_dd3bcccd42764d68a837' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1145', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_dd3bcccd42764d68a837' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_dd3bcccd42764d68a837' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1145');
UPDATE "CartItem" SET "productId" = 'zn_r1145' WHERE "productId" = 'p_dd3bcccd42764d68a837' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1145' AND a."id" = 'p_dd3bcccd42764d68a837' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837');
DELETE FROM "Product" WHERE "id" = 'p_dd3bcccd42764d68a837' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_dd3bcccd42764d68a837');

-- Tvorog Bomazza → BOMAZZA TVORIGI
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_c63f3a2e649b41c6a862', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c63f3a2e649b41c6a862' AND b."id" = 'zn_r1711'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c63f3a2e649b41c6a862' AND y."productId" = 'zn_r1711') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1711' WHERE "productId" = 'p_c63f3a2e649b41c6a862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862');
UPDATE "PriceHistory" SET "productId" = 'zn_r1711' WHERE "productId" = 'p_c63f3a2e649b41c6a862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1711', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c63f3a2e649b41c6a862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c63f3a2e649b41c6a862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1711');
UPDATE "CartItem" SET "productId" = 'zn_r1711' WHERE "productId" = 'p_c63f3a2e649b41c6a862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1711' AND a."id" = 'p_c63f3a2e649b41c6a862' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862');
DELETE FROM "Product" WHERE "id" = 'p_c63f3a2e649b41c6a862' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c63f3a2e649b41c6a862');

-- Pistachio 80 g → Pistachio
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_831b0d2f3e5344bfa9dc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_831b0d2f3e5344bfa9dc' AND b."id" = 'bs_13931'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_831b0d2f3e5344bfa9dc' AND y."productId" = 'bs_13931') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13931' WHERE "productId" = 'p_831b0d2f3e5344bfa9dc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc');
UPDATE "PriceHistory" SET "productId" = 'bs_13931' WHERE "productId" = 'p_831b0d2f3e5344bfa9dc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13931', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_831b0d2f3e5344bfa9dc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_831b0d2f3e5344bfa9dc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13931');
UPDATE "CartItem" SET "productId" = 'bs_13931' WHERE "productId" = 'p_831b0d2f3e5344bfa9dc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13931' AND a."id" = 'p_831b0d2f3e5344bfa9dc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc');
DELETE FROM "Product" WHERE "id" = 'p_831b0d2f3e5344bfa9dc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_831b0d2f3e5344bfa9dc');

-- Mr bite choko → Choco Mr.bite
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6c54e68e2f1d46ad8724', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6c54e68e2f1d46ad8724' AND b."id" = 'an_17298'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6c54e68e2f1d46ad8724' AND y."productId" = 'an_17298') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17298' WHERE "productId" = 'p_6c54e68e2f1d46ad8724' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724');
UPDATE "PriceHistory" SET "productId" = 'an_17298' WHERE "productId" = 'p_6c54e68e2f1d46ad8724' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17298', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6c54e68e2f1d46ad8724' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6c54e68e2f1d46ad8724' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17298');
UPDATE "CartItem" SET "productId" = 'an_17298' WHERE "productId" = 'p_6c54e68e2f1d46ad8724' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17298' AND a."id" = 'p_6c54e68e2f1d46ad8724' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724');
DELETE FROM "Product" WHERE "id" = 'p_6c54e68e2f1d46ad8724' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6c54e68e2f1d46ad8724');

-- Colgate 75 ml max vxite → colget max white
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b2de66aac8b2429e9dff', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b2de66aac8b2429e9dff' AND b."id" = 'zn_r2028'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b2de66aac8b2429e9dff' AND y."productId" = 'zn_r2028') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2028' WHERE "productId" = 'p_b2de66aac8b2429e9dff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff');
UPDATE "PriceHistory" SET "productId" = 'zn_r2028' WHERE "productId" = 'p_b2de66aac8b2429e9dff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2028', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b2de66aac8b2429e9dff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b2de66aac8b2429e9dff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2028');
UPDATE "CartItem" SET "productId" = 'zn_r2028' WHERE "productId" = 'p_b2de66aac8b2429e9dff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2028' AND a."id" = 'p_b2de66aac8b2429e9dff' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff');
DELETE FROM "Product" WHERE "id" = 'p_b2de66aac8b2429e9dff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b2de66aac8b2429e9dff');

-- Sirok bez saxara 45 g → Sirok bez saxr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_45476f7692c041d387d5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_45476f7692c041d387d5' AND b."id" = 'an_17034'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_45476f7692c041d387d5' AND y."productId" = 'an_17034') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17034' WHERE "productId" = 'p_45476f7692c041d387d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5');
UPDATE "PriceHistory" SET "productId" = 'an_17034' WHERE "productId" = 'p_45476f7692c041d387d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17034', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_45476f7692c041d387d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_45476f7692c041d387d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17034');
UPDATE "CartItem" SET "productId" = 'an_17034' WHERE "productId" = 'p_45476f7692c041d387d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17034' AND a."id" = 'p_45476f7692c041d387d5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5');
DELETE FROM "Product" WHERE "id" = 'p_45476f7692c041d387d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_45476f7692c041d387d5');

-- Pishloq asl Baraka kolbasniy → asl baraka kalbasni sir
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_965209b10dec43a2858b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_965209b10dec43a2858b' AND b."id" = 'an_16611'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_965209b10dec43a2858b' AND y."productId" = 'an_16611') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_16611' WHERE "productId" = 'p_965209b10dec43a2858b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b');
UPDATE "PriceHistory" SET "productId" = 'an_16611' WHERE "productId" = 'p_965209b10dec43a2858b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_16611', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_965209b10dec43a2858b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_965209b10dec43a2858b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_16611');
UPDATE "CartItem" SET "productId" = 'an_16611' WHERE "productId" = 'p_965209b10dec43a2858b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_16611' AND a."id" = 'p_965209b10dec43a2858b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b');
DELETE FROM "Product" WHERE "id" = 'p_965209b10dec43a2858b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_965209b10dec43a2858b');

-- Eskimo anjon 80 g → Anjan eskimo
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_382cd09b920f4b3dac8e', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_382cd09b920f4b3dac8e' AND b."id" = 'zl_21275'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_382cd09b920f4b3dac8e' AND y."productId" = 'zl_21275') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21275' WHERE "productId" = 'p_382cd09b920f4b3dac8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e');
UPDATE "PriceHistory" SET "productId" = 'zl_21275' WHERE "productId" = 'p_382cd09b920f4b3dac8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21275', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_382cd09b920f4b3dac8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_382cd09b920f4b3dac8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21275');
UPDATE "CartItem" SET "productId" = 'zl_21275' WHERE "productId" = 'p_382cd09b920f4b3dac8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21275' AND a."id" = 'p_382cd09b920f4b3dac8e' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e');
DELETE FROM "Product" WHERE "id" = 'p_382cd09b920f4b3dac8e' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_382cd09b920f4b3dac8e');

-- Baraka pishloq 40% → Sir baraka 40% rm
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_d604eebd2e964c2d813a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d604eebd2e964c2d813a' AND b."id" = 'zl_14391'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d604eebd2e964c2d813a' AND y."productId" = 'zl_14391') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14391' WHERE "productId" = 'p_d604eebd2e964c2d813a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a');
UPDATE "PriceHistory" SET "productId" = 'zl_14391' WHERE "productId" = 'p_d604eebd2e964c2d813a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14391', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d604eebd2e964c2d813a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d604eebd2e964c2d813a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14391');
UPDATE "CartItem" SET "productId" = 'zl_14391' WHERE "productId" = 'p_d604eebd2e964c2d813a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14391' AND a."id" = 'p_d604eebd2e964c2d813a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a');
DELETE FROM "Product" WHERE "id" = 'p_d604eebd2e964c2d813a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d604eebd2e964c2d813a');

-- Biskolata mood → BISKOLATA mood 115гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_7f4d402393a14418978c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7f4d402393a14418978c' AND b."id" = 'zn_r1689'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7f4d402393a14418978c' AND y."productId" = 'zn_r1689') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1689' WHERE "productId" = 'p_7f4d402393a14418978c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c');
UPDATE "PriceHistory" SET "productId" = 'zn_r1689' WHERE "productId" = 'p_7f4d402393a14418978c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1689', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7f4d402393a14418978c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7f4d402393a14418978c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1689');
UPDATE "CartItem" SET "productId" = 'zn_r1689' WHERE "productId" = 'p_7f4d402393a14418978c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1689' AND a."id" = 'p_7f4d402393a14418978c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c');
DELETE FROM "Product" WHERE "id" = 'p_7f4d402393a14418978c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7f4d402393a14418978c');

-- Kinder keke → Cece kinder 90gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_11fdff97b8c7492bb94b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_11fdff97b8c7492bb94b' AND b."id" = 'bs_20016'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_11fdff97b8c7492bb94b' AND y."productId" = 'bs_20016') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20016' WHERE "productId" = 'p_11fdff97b8c7492bb94b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b');
UPDATE "PriceHistory" SET "productId" = 'bs_20016' WHERE "productId" = 'p_11fdff97b8c7492bb94b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20016', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_11fdff97b8c7492bb94b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_11fdff97b8c7492bb94b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20016');
UPDATE "CartItem" SET "productId" = 'bs_20016' WHERE "productId" = 'p_11fdff97b8c7492bb94b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20016' AND a."id" = 'p_11fdff97b8c7492bb94b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b');
DELETE FROM "Product" WHERE "id" = 'p_11fdff97b8c7492bb94b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_11fdff97b8c7492bb94b');

-- Milliy osh tuzi → MILLIY OSH TUZI 600 GR
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_4e734ca7386e45719ccb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4e734ca7386e45719ccb' AND b."id" = 'an_14716'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4e734ca7386e45719ccb' AND y."productId" = 'an_14716') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_14716' WHERE "productId" = 'p_4e734ca7386e45719ccb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb');
UPDATE "PriceHistory" SET "productId" = 'an_14716' WHERE "productId" = 'p_4e734ca7386e45719ccb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_14716', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4e734ca7386e45719ccb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4e734ca7386e45719ccb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_14716');
UPDATE "CartItem" SET "productId" = 'an_14716' WHERE "productId" = 'p_4e734ca7386e45719ccb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_14716' AND a."id" = 'p_4e734ca7386e45719ccb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb');
DELETE FROM "Product" WHERE "id" = 'p_4e734ca7386e45719ccb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4e734ca7386e45719ccb');

-- Zizi saqich → Zizi 5tali
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_5f26661c75fa46e88c7a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5f26661c75fa46e88c7a' AND b."id" = 'zl_21138'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5f26661c75fa46e88c7a' AND y."productId" = 'zl_21138') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21138' WHERE "productId" = 'p_5f26661c75fa46e88c7a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a');
UPDATE "PriceHistory" SET "productId" = 'zl_21138' WHERE "productId" = 'p_5f26661c75fa46e88c7a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21138', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5f26661c75fa46e88c7a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5f26661c75fa46e88c7a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21138');
UPDATE "CartItem" SET "productId" = 'zl_21138' WHERE "productId" = 'p_5f26661c75fa46e88c7a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21138' AND a."id" = 'p_5f26661c75fa46e88c7a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a');
DELETE FROM "Product" WHERE "id" = 'p_5f26661c75fa46e88c7a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5f26661c75fa46e88c7a');

-- Velona vafli → Velona, Вафли 30 г.
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_5fc4a76e93e545cda034', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_5fc4a76e93e545cda034' AND b."id" = 'zn_r7088'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_5fc4a76e93e545cda034' AND y."productId" = 'zn_r7088') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7088' WHERE "productId" = 'p_5fc4a76e93e545cda034' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034');
UPDATE "PriceHistory" SET "productId" = 'zn_r7088' WHERE "productId" = 'p_5fc4a76e93e545cda034' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7088', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_5fc4a76e93e545cda034' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_5fc4a76e93e545cda034' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7088');
UPDATE "CartItem" SET "productId" = 'zn_r7088' WHERE "productId" = 'p_5fc4a76e93e545cda034' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7088' AND a."id" = 'p_5fc4a76e93e545cda034' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034');
DELETE FROM "Product" WHERE "id" = 'p_5fc4a76e93e545cda034' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_5fc4a76e93e545cda034');

-- Femili 1.5 L → Family, ПЭТ бутилка 1,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_74b19d753ef24984afc9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_74b19d753ef24984afc9' AND b."id" = 'zl_15278'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_74b19d753ef24984afc9' AND y."productId" = 'zl_15278') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15278' WHERE "productId" = 'p_74b19d753ef24984afc9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9');
UPDATE "PriceHistory" SET "productId" = 'zl_15278' WHERE "productId" = 'p_74b19d753ef24984afc9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_15278', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_74b19d753ef24984afc9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_74b19d753ef24984afc9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15278');
UPDATE "CartItem" SET "productId" = 'zl_15278' WHERE "productId" = 'p_74b19d753ef24984afc9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15278' AND a."id" = 'p_74b19d753ef24984afc9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9');
DELETE FROM "Product" WHERE "id" = 'p_74b19d753ef24984afc9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_74b19d753ef24984afc9');

-- Femili 1.0 L → Family, ПЭТ бутилка 1 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a9b07dd772bc4261b6b2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a9b07dd772bc4261b6b2' AND b."id" = 'zl_11297'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a9b07dd772bc4261b6b2' AND y."productId" = 'zl_11297') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11297' WHERE "productId" = 'p_a9b07dd772bc4261b6b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2');
UPDATE "PriceHistory" SET "productId" = 'zl_11297' WHERE "productId" = 'p_a9b07dd772bc4261b6b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11297', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a9b07dd772bc4261b6b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a9b07dd772bc4261b6b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11297');
UPDATE "CartItem" SET "productId" = 'zl_11297' WHERE "productId" = 'p_a9b07dd772bc4261b6b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11297' AND a."id" = 'p_a9b07dd772bc4261b6b2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2');
DELETE FROM "Product" WHERE "id" = 'p_a9b07dd772bc4261b6b2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a9b07dd772bc4261b6b2');

-- Muzqaymoq golden 9999 → мороженое голден 9999
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b94f0443fabf4b238fb2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b94f0443fabf4b238fb2' AND b."id" = 'zn_r4578'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b94f0443fabf4b238fb2' AND y."productId" = 'zn_r4578') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r4578' WHERE "productId" = 'p_b94f0443fabf4b238fb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2');
UPDATE "PriceHistory" SET "productId" = 'zn_r4578' WHERE "productId" = 'p_b94f0443fabf4b238fb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r4578', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b94f0443fabf4b238fb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b94f0443fabf4b238fb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r4578');
UPDATE "CartItem" SET "productId" = 'zn_r4578' WHERE "productId" = 'p_b94f0443fabf4b238fb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r4578' AND a."id" = 'p_b94f0443fabf4b238fb2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2');
DELETE FROM "Product" WHERE "id" = 'p_b94f0443fabf4b238fb2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b94f0443fabf4b238fb2');

-- Chips Lay's 37 g → LEYS 37G
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a16823135b9c4273aff8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a16823135b9c4273aff8' AND b."id" = 'bs_10075'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a16823135b9c4273aff8' AND y."productId" = 'bs_10075') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10075' WHERE "productId" = 'p_a16823135b9c4273aff8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8');
UPDATE "PriceHistory" SET "productId" = 'bs_10075' WHERE "productId" = 'p_a16823135b9c4273aff8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10075', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a16823135b9c4273aff8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a16823135b9c4273aff8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10075');
UPDATE "CartItem" SET "productId" = 'bs_10075' WHERE "productId" = 'p_a16823135b9c4273aff8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10075' AND a."id" = 'p_a16823135b9c4273aff8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8');
DELETE FROM "Product" WHERE "id" = 'p_a16823135b9c4273aff8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a16823135b9c4273aff8');

-- Saber Cola 1.5 L → SABER, COLA пэт бутилка 1.5 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6906d2c7185f4b3d984b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6906d2c7185f4b3d984b' AND b."id" = 'an_20301'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6906d2c7185f4b3d984b' AND y."productId" = 'an_20301') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20301' WHERE "productId" = 'p_6906d2c7185f4b3d984b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b');
UPDATE "PriceHistory" SET "productId" = 'an_20301' WHERE "productId" = 'p_6906d2c7185f4b3d984b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20301', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6906d2c7185f4b3d984b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6906d2c7185f4b3d984b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20301');
UPDATE "CartItem" SET "productId" = 'an_20301' WHERE "productId" = 'p_6906d2c7185f4b3d984b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20301' AND a."id" = 'p_6906d2c7185f4b3d984b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b');
DELETE FROM "Product" WHERE "id" = 'p_6906d2c7185f4b3d984b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6906d2c7185f4b3d984b');

-- No'xat naturella → Naturale gorox 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6f5fca7cd49c4ea8b0ff', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6f5fca7cd49c4ea8b0ff' AND b."id" = 'zl_22875'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6f5fca7cd49c4ea8b0ff' AND y."productId" = 'zl_22875') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22875' WHERE "productId" = 'p_6f5fca7cd49c4ea8b0ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff');
UPDATE "PriceHistory" SET "productId" = 'zl_22875' WHERE "productId" = 'p_6f5fca7cd49c4ea8b0ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22875', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6f5fca7cd49c4ea8b0ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6f5fca7cd49c4ea8b0ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22875');
UPDATE "CartItem" SET "productId" = 'zl_22875' WHERE "productId" = 'p_6f5fca7cd49c4ea8b0ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22875' AND a."id" = 'p_6f5fca7cd49c4ea8b0ff' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff');
DELETE FROM "Product" WHERE "id" = 'p_6f5fca7cd49c4ea8b0ff' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6f5fca7cd49c4ea8b0ff');

-- Chips grizli 55 g → Grizzly 55 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_84c51ef30b3d46d197cb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_84c51ef30b3d46d197cb' AND b."id" = 'zl_17344'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_84c51ef30b3d46d197cb' AND y."productId" = 'zl_17344') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17344' WHERE "productId" = 'p_84c51ef30b3d46d197cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb');
UPDATE "PriceHistory" SET "productId" = 'zl_17344' WHERE "productId" = 'p_84c51ef30b3d46d197cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_17344', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_84c51ef30b3d46d197cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_84c51ef30b3d46d197cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17344');
UPDATE "CartItem" SET "productId" = 'zl_17344' WHERE "productId" = 'p_84c51ef30b3d46d197cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17344' AND a."id" = 'p_84c51ef30b3d46d197cb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb');
DELETE FROM "Product" WHERE "id" = 'p_84c51ef30b3d46d197cb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_84c51ef30b3d46d197cb');

-- No'xat → Gorox kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_16a3e9aadc324ab29b99', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_16a3e9aadc324ab29b99' AND b."id" = 'zl_14859'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_16a3e9aadc324ab29b99' AND y."productId" = 'zl_14859') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14859' WHERE "productId" = 'p_16a3e9aadc324ab29b99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99');
UPDATE "PriceHistory" SET "productId" = 'zl_14859' WHERE "productId" = 'p_16a3e9aadc324ab29b99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14859', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_16a3e9aadc324ab29b99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_16a3e9aadc324ab29b99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14859');
UPDATE "CartItem" SET "productId" = 'zl_14859' WHERE "productId" = 'p_16a3e9aadc324ab29b99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14859' AND a."id" = 'p_16a3e9aadc324ab29b99' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99');
DELETE FROM "Product" WHERE "id" = 'p_16a3e9aadc324ab29b99' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_16a3e9aadc324ab29b99');

-- Vafli ajoyib panda → Vafli  ajoyib panda 250gr KOKOCOM
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_7cb3b66ef0fd43be91a3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7cb3b66ef0fd43be91a3' AND b."id" = 'an_12328'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7cb3b66ef0fd43be91a3' AND y."productId" = 'an_12328') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_12328' WHERE "productId" = 'p_7cb3b66ef0fd43be91a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3');
UPDATE "PriceHistory" SET "productId" = 'an_12328' WHERE "productId" = 'p_7cb3b66ef0fd43be91a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_12328', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7cb3b66ef0fd43be91a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7cb3b66ef0fd43be91a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_12328');
UPDATE "CartItem" SET "productId" = 'an_12328' WHERE "productId" = 'p_7cb3b66ef0fd43be91a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_12328' AND a."id" = 'p_7cb3b66ef0fd43be91a3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3');
DELETE FROM "Product" WHERE "id" = 'p_7cb3b66ef0fd43be91a3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7cb3b66ef0fd43be91a3');

-- Dinay ban 0.330 L → Dinay 0,33 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_ed4ddd721d4e48fea72a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ed4ddd721d4e48fea72a' AND b."id" = 'zl_10958'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ed4ddd721d4e48fea72a' AND y."productId" = 'zl_10958') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10958' WHERE "productId" = 'p_ed4ddd721d4e48fea72a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a');
UPDATE "PriceHistory" SET "productId" = 'zl_10958' WHERE "productId" = 'p_ed4ddd721d4e48fea72a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10958', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ed4ddd721d4e48fea72a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ed4ddd721d4e48fea72a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10958');
UPDATE "CartItem" SET "productId" = 'zl_10958' WHERE "productId" = 'p_ed4ddd721d4e48fea72a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10958' AND a."id" = 'p_ed4ddd721d4e48fea72a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a');
DELETE FROM "Product" WHERE "id" = 'p_ed4ddd721d4e48fea72a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ed4ddd721d4e48fea72a');

-- Suzma 700 g roxatijon → Suzma roxatijon
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b80e8d5a5b8d4285b57c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b80e8d5a5b8d4285b57c' AND b."id" = 'zl_22286'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b80e8d5a5b8d4285b57c' AND y."productId" = 'zl_22286') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22286' WHERE "productId" = 'p_b80e8d5a5b8d4285b57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c');
UPDATE "PriceHistory" SET "productId" = 'zl_22286' WHERE "productId" = 'p_b80e8d5a5b8d4285b57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22286', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b80e8d5a5b8d4285b57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b80e8d5a5b8d4285b57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22286');
UPDATE "CartItem" SET "productId" = 'zl_22286' WHERE "productId" = 'p_b80e8d5a5b8d4285b57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22286' AND a."id" = 'p_b80e8d5a5b8d4285b57c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c');
DELETE FROM "Product" WHERE "id" = 'p_b80e8d5a5b8d4285b57c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b80e8d5a5b8d4285b57c');

-- Suli bo'tqasi pechenye Isko 300 g → Овсянка печенье Isko 300 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_c5fb29117ad14ac4b19d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c5fb29117ad14ac4b19d' AND b."id" = 'zl_13798'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c5fb29117ad14ac4b19d' AND y."productId" = 'zl_13798') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13798' WHERE "productId" = 'p_c5fb29117ad14ac4b19d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d');
UPDATE "PriceHistory" SET "productId" = 'zl_13798' WHERE "productId" = 'p_c5fb29117ad14ac4b19d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13798', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c5fb29117ad14ac4b19d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c5fb29117ad14ac4b19d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13798');
UPDATE "CartItem" SET "productId" = 'zl_13798' WHERE "productId" = 'p_c5fb29117ad14ac4b19d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13798' AND a."id" = 'p_c5fb29117ad14ac4b19d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d');
DELETE FROM "Product" WHERE "id" = 'p_c5fb29117ad14ac4b19d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c5fb29117ad14ac4b19d');

-- Gubka bumble 7 ta → Bumble Gubka
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_074a546f5f654445a717', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_074a546f5f654445a717' AND b."id" = 'zl_19548'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_074a546f5f654445a717' AND y."productId" = 'zl_19548') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19548' WHERE "productId" = 'p_074a546f5f654445a717' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717');
UPDATE "PriceHistory" SET "productId" = 'zl_19548' WHERE "productId" = 'p_074a546f5f654445a717' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_19548', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_074a546f5f654445a717' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_074a546f5f654445a717' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19548');
UPDATE "CartItem" SET "productId" = 'zl_19548' WHERE "productId" = 'p_074a546f5f654445a717' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19548' AND a."id" = 'p_074a546f5f654445a717' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717');
DELETE FROM "Product" WHERE "id" = 'p_074a546f5f654445a717' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_074a546f5f654445a717');

-- Lapsha Makiz → Makiz лапша 1кг
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_4ff83f34d9634b2e9b55', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4ff83f34d9634b2e9b55' AND b."id" = 'zn_r6999'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4ff83f34d9634b2e9b55' AND y."productId" = 'zn_r6999') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6999' WHERE "productId" = 'p_4ff83f34d9634b2e9b55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55');
UPDATE "PriceHistory" SET "productId" = 'zn_r6999' WHERE "productId" = 'p_4ff83f34d9634b2e9b55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r6999', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4ff83f34d9634b2e9b55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4ff83f34d9634b2e9b55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6999');
UPDATE "CartItem" SET "productId" = 'zn_r6999' WHERE "productId" = 'p_4ff83f34d9634b2e9b55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6999' AND a."id" = 'p_4ff83f34d9634b2e9b55' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55');
DELETE FROM "Product" WHERE "id" = 'p_4ff83f34d9634b2e9b55' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4ff83f34d9634b2e9b55');

-- Briket muzqaymoq → BRIKET ORGINAL 136 мл
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_9006e42c4cde4f60b5e7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9006e42c4cde4f60b5e7' AND b."id" = 'zn_r5189'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9006e42c4cde4f60b5e7' AND y."productId" = 'zn_r5189') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5189' WHERE "productId" = 'p_9006e42c4cde4f60b5e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7');
UPDATE "PriceHistory" SET "productId" = 'zn_r5189' WHERE "productId" = 'p_9006e42c4cde4f60b5e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5189', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9006e42c4cde4f60b5e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9006e42c4cde4f60b5e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5189');
UPDATE "CartItem" SET "productId" = 'zn_r5189' WHERE "productId" = 'p_9006e42c4cde4f60b5e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5189' AND a."id" = 'p_9006e42c4cde4f60b5e7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7');
DELETE FROM "Product" WHERE "id" = 'p_9006e42c4cde4f60b5e7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9006e42c4cde4f60b5e7');

-- Makfa no'xat 800 g → Makfa gorox
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_9360383c5750437cbe60', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9360383c5750437cbe60' AND b."id" = 'zl_22682'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9360383c5750437cbe60' AND y."productId" = 'zl_22682') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22682' WHERE "productId" = 'p_9360383c5750437cbe60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60');
UPDATE "PriceHistory" SET "productId" = 'zl_22682' WHERE "productId" = 'p_9360383c5750437cbe60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22682', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9360383c5750437cbe60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9360383c5750437cbe60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22682');
UPDATE "CartItem" SET "productId" = 'zl_22682' WHERE "productId" = 'p_9360383c5750437cbe60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22682' AND a."id" = 'p_9360383c5750437cbe60' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60');
DELETE FROM "Product" WHERE "id" = 'p_9360383c5750437cbe60' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9360383c5750437cbe60');

-- Guruch O'zbegim → Uzbgim guruch
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b6f8c6f9c8b5492b9f9f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b6f8c6f9c8b5492b9f9f' AND b."id" = 'zl_20166'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b6f8c6f9c8b5492b9f9f' AND y."productId" = 'zl_20166') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20166' WHERE "productId" = 'p_b6f8c6f9c8b5492b9f9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f');
UPDATE "PriceHistory" SET "productId" = 'zl_20166' WHERE "productId" = 'p_b6f8c6f9c8b5492b9f9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20166', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b6f8c6f9c8b5492b9f9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b6f8c6f9c8b5492b9f9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20166');
UPDATE "CartItem" SET "productId" = 'zl_20166' WHERE "productId" = 'p_b6f8c6f9c8b5492b9f9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20166' AND a."id" = 'p_b6f8c6f9c8b5492b9f9f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f');
DELETE FROM "Product" WHERE "id" = 'p_b6f8c6f9c8b5492b9f9f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b6f8c6f9c8b5492b9f9f');

-- Koka Cola 2 L → Coca-Cola, ПЭТ бутилка 2 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_c4ecad0a69884ff1a20f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c4ecad0a69884ff1a20f' AND b."id" = 'zl_11351'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c4ecad0a69884ff1a20f' AND y."productId" = 'zl_11351') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11351' WHERE "productId" = 'p_c4ecad0a69884ff1a20f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f');
UPDATE "PriceHistory" SET "productId" = 'zl_11351' WHERE "productId" = 'p_c4ecad0a69884ff1a20f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11351', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c4ecad0a69884ff1a20f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c4ecad0a69884ff1a20f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11351');
UPDATE "CartItem" SET "productId" = 'zl_11351' WHERE "productId" = 'p_c4ecad0a69884ff1a20f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11351' AND a."id" = 'p_c4ecad0a69884ff1a20f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f');
DELETE FROM "Product" WHERE "id" = 'p_c4ecad0a69884ff1a20f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c4ecad0a69884ff1a20f');

-- Yasmiq → Chechevitsa
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_f274cec311a24c789481', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f274cec311a24c789481' AND b."id" = 'zl_14851'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f274cec311a24c789481' AND y."productId" = 'zl_14851') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14851' WHERE "productId" = 'p_f274cec311a24c789481' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481');
UPDATE "PriceHistory" SET "productId" = 'zl_14851' WHERE "productId" = 'p_f274cec311a24c789481' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14851', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f274cec311a24c789481' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f274cec311a24c789481' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14851');
UPDATE "CartItem" SET "productId" = 'zl_14851' WHERE "productId" = 'p_f274cec311a24c789481' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14851' AND a."id" = 'p_f274cec311a24c789481' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481');
DELETE FROM "Product" WHERE "id" = 'p_f274cec311a24c789481' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f274cec311a24c789481');

-- Popkorn amerikaner150 g → Попкорн Американский 150 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_51c1688e01ad48b8bff0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_51c1688e01ad48b8bff0' AND b."id" = 'zl_14753'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_51c1688e01ad48b8bff0' AND y."productId" = 'zl_14753') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14753' WHERE "productId" = 'p_51c1688e01ad48b8bff0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0');
UPDATE "PriceHistory" SET "productId" = 'zl_14753' WHERE "productId" = 'p_51c1688e01ad48b8bff0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14753', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_51c1688e01ad48b8bff0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_51c1688e01ad48b8bff0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14753');
UPDATE "CartItem" SET "productId" = 'zl_14753' WHERE "productId" = 'p_51c1688e01ad48b8bff0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14753' AND a."id" = 'p_51c1688e01ad48b8bff0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0');
DELETE FROM "Product" WHERE "id" = 'p_51c1688e01ad48b8bff0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_51c1688e01ad48b8bff0');

-- Xamirturush fariman 500 g → Фаримон дрожа 500 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6a946ac148154be6b224', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6a946ac148154be6b224' AND b."id" = 'zl_22763'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6a946ac148154be6b224' AND y."productId" = 'zl_22763') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22763' WHERE "productId" = 'p_6a946ac148154be6b224' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224');
UPDATE "PriceHistory" SET "productId" = 'zl_22763' WHERE "productId" = 'p_6a946ac148154be6b224' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22763', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6a946ac148154be6b224' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6a946ac148154be6b224' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22763');
UPDATE "CartItem" SET "productId" = 'zl_22763' WHERE "productId" = 'p_6a946ac148154be6b224' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22763' AND a."id" = 'p_6a946ac148154be6b224' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224');
DELETE FROM "Product" WHERE "id" = 'p_6a946ac148154be6b224' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a946ac148154be6b224');

-- Quyultirilgan sut zarechiye1.5 kg → сгушёное молоко заречие1,5кг
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_eca870960fdc4f0b9cc8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_eca870960fdc4f0b9cc8' AND b."id" = 'zn_r1301'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_eca870960fdc4f0b9cc8' AND y."productId" = 'zn_r1301') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r1301' WHERE "productId" = 'p_eca870960fdc4f0b9cc8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8');
UPDATE "PriceHistory" SET "productId" = 'zn_r1301' WHERE "productId" = 'p_eca870960fdc4f0b9cc8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r1301', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_eca870960fdc4f0b9cc8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_eca870960fdc4f0b9cc8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r1301');
UPDATE "CartItem" SET "productId" = 'zn_r1301' WHERE "productId" = 'p_eca870960fdc4f0b9cc8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r1301' AND a."id" = 'p_eca870960fdc4f0b9cc8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8');
DELETE FROM "Product" WHERE "id" = 'p_eca870960fdc4f0b9cc8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_eca870960fdc4f0b9cc8');

-- Jek semichka kg → Jec semichka kgli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_9aee4d76358747cd93ac', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9aee4d76358747cd93ac' AND b."id" = 'zl_14622'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9aee4d76358747cd93ac' AND y."productId" = 'zl_14622') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14622' WHERE "productId" = 'p_9aee4d76358747cd93ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac');
UPDATE "PriceHistory" SET "productId" = 'zl_14622' WHERE "productId" = 'p_9aee4d76358747cd93ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14622', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9aee4d76358747cd93ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9aee4d76358747cd93ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14622');
UPDATE "CartItem" SET "productId" = 'zl_14622' WHERE "productId" = 'p_9aee4d76358747cd93ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14622' AND a."id" = 'p_9aee4d76358747cd93ac' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac');
DELETE FROM "Product" WHERE "id" = 'p_9aee4d76358747cd93ac' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9aee4d76358747cd93ac');

-- Sariyog' donna 82.0% → Donna 82% kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_cd37480bdecc4dce8971', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_cd37480bdecc4dce8971' AND b."id" = 'zl_14456'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_cd37480bdecc4dce8971' AND y."productId" = 'zl_14456') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14456' WHERE "productId" = 'p_cd37480bdecc4dce8971' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971');
UPDATE "PriceHistory" SET "productId" = 'zl_14456' WHERE "productId" = 'p_cd37480bdecc4dce8971' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14456', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_cd37480bdecc4dce8971' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_cd37480bdecc4dce8971' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14456');
UPDATE "CartItem" SET "productId" = 'zl_14456' WHERE "productId" = 'p_cd37480bdecc4dce8971' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14456' AND a."id" = 'p_cd37480bdecc4dce8971' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971');
DELETE FROM "Product" WHERE "id" = 'p_cd37480bdecc4dce8971' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_cd37480bdecc4dce8971');

-- Konfetlar timi → Timi kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_4a63c7380e894f07bbe7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_4a63c7380e894f07bbe7' AND b."id" = 'zl_13589'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_4a63c7380e894f07bbe7' AND y."productId" = 'zl_13589') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13589' WHERE "productId" = 'p_4a63c7380e894f07bbe7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7');
UPDATE "PriceHistory" SET "productId" = 'zl_13589' WHERE "productId" = 'p_4a63c7380e894f07bbe7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13589', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_4a63c7380e894f07bbe7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_4a63c7380e894f07bbe7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13589');
UPDATE "CartItem" SET "productId" = 'zl_13589' WHERE "productId" = 'p_4a63c7380e894f07bbe7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13589' AND a."id" = 'p_4a63c7380e894f07bbe7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7');
DELETE FROM "Product" WHERE "id" = 'p_4a63c7380e894f07bbe7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_4a63c7380e894f07bbe7');

-- Konfetlar mone 1 kg → Mone kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_d6dc1d185d5b4b03bab2', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d6dc1d185d5b4b03bab2' AND b."id" = 'zl_13595'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d6dc1d185d5b4b03bab2' AND y."productId" = 'zl_13595') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_13595' WHERE "productId" = 'p_d6dc1d185d5b4b03bab2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2');
UPDATE "PriceHistory" SET "productId" = 'zl_13595' WHERE "productId" = 'p_d6dc1d185d5b4b03bab2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_13595', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d6dc1d185d5b4b03bab2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d6dc1d185d5b4b03bab2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_13595');
UPDATE "CartItem" SET "productId" = 'zl_13595' WHERE "productId" = 'p_d6dc1d185d5b4b03bab2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_13595' AND a."id" = 'p_d6dc1d185d5b4b03bab2' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2');
DELETE FROM "Product" WHERE "id" = 'p_d6dc1d185d5b4b03bab2' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d6dc1d185d5b4b03bab2');

-- Vermishel Makiz → Вермишель Макиз, 1000гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_7b65b76b788a495d869a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_7b65b76b788a495d869a' AND b."id" = 'zn_r7000'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_7b65b76b788a495d869a' AND y."productId" = 'zn_r7000') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7000' WHERE "productId" = 'p_7b65b76b788a495d869a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a');
UPDATE "PriceHistory" SET "productId" = 'zn_r7000' WHERE "productId" = 'p_7b65b76b788a495d869a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7000', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_7b65b76b788a495d869a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_7b65b76b788a495d869a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7000');
UPDATE "CartItem" SET "productId" = 'zn_r7000' WHERE "productId" = 'p_7b65b76b788a495d869a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7000' AND a."id" = 'p_7b65b76b788a495d869a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a');
DELETE FROM "Product" WHERE "id" = 'p_7b65b76b788a495d869a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_7b65b76b788a495d869a');

-- Quyultirilgan sut doren 1000 g → Молоко сгущенное Doren 1000 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6608f58ebb174d5d9857', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6608f58ebb174d5d9857' AND b."id" = 'zl_21122'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6608f58ebb174d5d9857' AND y."productId" = 'zl_21122') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21122' WHERE "productId" = 'p_6608f58ebb174d5d9857' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857');
UPDATE "PriceHistory" SET "productId" = 'zl_21122' WHERE "productId" = 'p_6608f58ebb174d5d9857' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21122', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6608f58ebb174d5d9857' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6608f58ebb174d5d9857' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21122');
UPDATE "CartItem" SET "productId" = 'zl_21122' WHERE "productId" = 'p_6608f58ebb174d5d9857' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21122' AND a."id" = 'p_6608f58ebb174d5d9857' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857');
DELETE FROM "Product" WHERE "id" = 'p_6608f58ebb174d5d9857' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6608f58ebb174d5d9857');

-- Biskolate → бисколате
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_1a7a4fd3eaa64fed8102', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1a7a4fd3eaa64fed8102' AND b."id" = 'an_22162'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1a7a4fd3eaa64fed8102' AND y."productId" = 'an_22162') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_22162' WHERE "productId" = 'p_1a7a4fd3eaa64fed8102' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102');
UPDATE "PriceHistory" SET "productId" = 'an_22162' WHERE "productId" = 'p_1a7a4fd3eaa64fed8102' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_22162', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1a7a4fd3eaa64fed8102' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1a7a4fd3eaa64fed8102' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_22162');
UPDATE "CartItem" SET "productId" = 'an_22162' WHERE "productId" = 'p_1a7a4fd3eaa64fed8102' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_22162' AND a."id" = 'p_1a7a4fd3eaa64fed8102' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102');
DELETE FROM "Product" WHERE "id" = 'p_1a7a4fd3eaa64fed8102' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1a7a4fd3eaa64fed8102');

-- Musa sirok jiyan 90 g → MUSA jiyan sirok
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_05bc15b9a64b480182b3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_05bc15b9a64b480182b3' AND b."id" = 'zn_r5110'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_05bc15b9a64b480182b3' AND y."productId" = 'zn_r5110') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5110' WHERE "productId" = 'p_05bc15b9a64b480182b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3');
UPDATE "PriceHistory" SET "productId" = 'zn_r5110' WHERE "productId" = 'p_05bc15b9a64b480182b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5110', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_05bc15b9a64b480182b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_05bc15b9a64b480182b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5110');
UPDATE "CartItem" SET "productId" = 'zn_r5110' WHERE "productId" = 'p_05bc15b9a64b480182b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5110' AND a."id" = 'p_05bc15b9a64b480182b3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3');
DELETE FROM "Product" WHERE "id" = 'p_05bc15b9a64b480182b3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_05bc15b9a64b480182b3');

-- Musa kotlet → Котлеты Musa 50 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_013ec74b588c4406bad5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_013ec74b588c4406bad5' AND b."id" = 'zl_14481'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_013ec74b588c4406bad5' AND y."productId" = 'zl_14481') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_14481' WHERE "productId" = 'p_013ec74b588c4406bad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5');
UPDATE "PriceHistory" SET "productId" = 'zl_14481' WHERE "productId" = 'p_013ec74b588c4406bad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_14481', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_013ec74b588c4406bad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_013ec74b588c4406bad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_14481');
UPDATE "CartItem" SET "productId" = 'zl_14481' WHERE "productId" = 'p_013ec74b588c4406bad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_14481' AND a."id" = 'p_013ec74b588c4406bad5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5');
DELETE FROM "Product" WHERE "id" = 'p_013ec74b588c4406bad5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_013ec74b588c4406bad5');

-- Karamel enerji → карамель энержи 1кг
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_1c6b7f24ab0943808bd7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_1c6b7f24ab0943808bd7' AND b."id" = 'an_19114'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_1c6b7f24ab0943808bd7' AND y."productId" = 'an_19114') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_19114' WHERE "productId" = 'p_1c6b7f24ab0943808bd7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7');
UPDATE "PriceHistory" SET "productId" = 'an_19114' WHERE "productId" = 'p_1c6b7f24ab0943808bd7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_19114', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_1c6b7f24ab0943808bd7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_1c6b7f24ab0943808bd7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_19114');
UPDATE "CartItem" SET "productId" = 'an_19114' WHERE "productId" = 'p_1c6b7f24ab0943808bd7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_19114' AND a."id" = 'p_1c6b7f24ab0943808bd7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7');
DELETE FROM "Product" WHERE "id" = 'p_1c6b7f24ab0943808bd7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_1c6b7f24ab0943808bd7');

-- Sosiskalar pishloqli Ro'zmetov → Sosiska sirniy Ro'zmetov pochkali
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_12413a304268408a8496', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_12413a304268408a8496' AND b."id" = 'bs_13976'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_12413a304268408a8496' AND y."productId" = 'bs_13976') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_13976' WHERE "productId" = 'p_12413a304268408a8496' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496');
UPDATE "PriceHistory" SET "productId" = 'bs_13976' WHERE "productId" = 'p_12413a304268408a8496' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_13976', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_12413a304268408a8496' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_12413a304268408a8496' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_13976');
UPDATE "CartItem" SET "productId" = 'bs_13976' WHERE "productId" = 'p_12413a304268408a8496' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_13976' AND a."id" = 'p_12413a304268408a8496' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496');
DELETE FROM "Product" WHERE "id" = 'p_12413a304268408a8496' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_12413a304268408a8496');

-- Bodring → Bodiring
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_214c4153485c4f448eba', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_214c4153485c4f448eba' AND b."id" = 'zl_21482'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_214c4153485c4f448eba' AND y."productId" = 'zl_21482') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21482' WHERE "productId" = 'p_214c4153485c4f448eba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba');
UPDATE "PriceHistory" SET "productId" = 'zl_21482' WHERE "productId" = 'p_214c4153485c4f448eba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21482', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_214c4153485c4f448eba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_214c4153485c4f448eba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21482');
UPDATE "CartItem" SET "productId" = 'zl_21482' WHERE "productId" = 'p_214c4153485c4f448eba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21482' AND a."id" = 'p_214c4153485c4f448eba' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba');
DELETE FROM "Product" WHERE "id" = 'p_214c4153485c4f448eba' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_214c4153485c4f448eba');

-- Maselko 200 g → Maselko
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_0521bd23cdfb4f6596ee', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_0521bd23cdfb4f6596ee' AND b."id" = 'zl_20881'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_0521bd23cdfb4f6596ee' AND y."productId" = 'zl_20881') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_20881' WHERE "productId" = 'p_0521bd23cdfb4f6596ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee');
UPDATE "PriceHistory" SET "productId" = 'zl_20881' WHERE "productId" = 'p_0521bd23cdfb4f6596ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_20881', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_0521bd23cdfb4f6596ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_0521bd23cdfb4f6596ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_20881');
UPDATE "CartItem" SET "productId" = 'zl_20881' WHERE "productId" = 'p_0521bd23cdfb4f6596ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_20881' AND a."id" = 'p_0521bd23cdfb4f6596ee' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee');
DELETE FROM "Product" WHERE "id" = 'p_0521bd23cdfb4f6596ee' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_0521bd23cdfb4f6596ee');

-- Shatot 450 g banka → Shatot  0.450
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_2a156cc334ed4f7f9083', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2a156cc334ed4f7f9083' AND b."id" = 'zn_r718'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2a156cc334ed4f7f9083' AND y."productId" = 'zn_r718') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r718' WHERE "productId" = 'p_2a156cc334ed4f7f9083' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083');
UPDATE "PriceHistory" SET "productId" = 'zn_r718' WHERE "productId" = 'p_2a156cc334ed4f7f9083' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r718', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2a156cc334ed4f7f9083' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2a156cc334ed4f7f9083' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r718');
UPDATE "CartItem" SET "productId" = 'zn_r718' WHERE "productId" = 'p_2a156cc334ed4f7f9083' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r718' AND a."id" = 'p_2a156cc334ed4f7f9083' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083');
DELETE FROM "Product" WHERE "id" = 'p_2a156cc334ed4f7f9083' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a156cc334ed4f7f9083');

-- Sanfor chlorum750 ml → Sanfor chlorum, 750 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_358405187b4844a385f7', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_358405187b4844a385f7' AND b."id" = 'zl_19751'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_358405187b4844a385f7' AND y."productId" = 'zl_19751') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19751' WHERE "productId" = 'p_358405187b4844a385f7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7');
UPDATE "PriceHistory" SET "productId" = 'zl_19751' WHERE "productId" = 'p_358405187b4844a385f7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_19751', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_358405187b4844a385f7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_358405187b4844a385f7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19751');
UPDATE "CartItem" SET "productId" = 'zl_19751' WHERE "productId" = 'p_358405187b4844a385f7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19751' AND a."id" = 'p_358405187b4844a385f7' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7');
DELETE FROM "Product" WHERE "id" = 'p_358405187b4844a385f7' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_358405187b4844a385f7');

-- Malyuk standart → Malyuk Standart 350 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_26823afcf5974f39a02d', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_26823afcf5974f39a02d' AND b."id" = 'zl_21902'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_26823afcf5974f39a02d' AND y."productId" = 'zl_21902') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21902' WHERE "productId" = 'p_26823afcf5974f39a02d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d');
UPDATE "PriceHistory" SET "productId" = 'zl_21902' WHERE "productId" = 'p_26823afcf5974f39a02d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21902', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_26823afcf5974f39a02d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_26823afcf5974f39a02d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21902');
UPDATE "CartItem" SET "productId" = 'zl_21902' WHERE "productId" = 'p_26823afcf5974f39a02d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21902' AND a."id" = 'p_26823afcf5974f39a02d' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d');
DELETE FROM "Product" WHERE "id" = 'p_26823afcf5974f39a02d' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_26823afcf5974f39a02d');

-- Anjan pistachio muzqaymoq → ANJAN ST PISTA
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_2a23c3891f1742c09e65', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_2a23c3891f1742c09e65' AND b."id" = 'zn_r5255'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_2a23c3891f1742c09e65' AND y."productId" = 'zn_r5255') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r5255' WHERE "productId" = 'p_2a23c3891f1742c09e65' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65');
UPDATE "PriceHistory" SET "productId" = 'zn_r5255' WHERE "productId" = 'p_2a23c3891f1742c09e65' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r5255', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_2a23c3891f1742c09e65' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_2a23c3891f1742c09e65' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r5255');
UPDATE "CartItem" SET "productId" = 'zn_r5255' WHERE "productId" = 'p_2a23c3891f1742c09e65' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r5255' AND a."id" = 'p_2a23c3891f1742c09e65' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65');
DELETE FROM "Product" WHERE "id" = 'p_2a23c3891f1742c09e65' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_2a23c3891f1742c09e65');

-- Sosiskalar xayrli tong Sherin → sherin xayirlitong sosiska
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_283fa7f9d6cb4247b25c', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_283fa7f9d6cb4247b25c' AND b."id" = 'zn_r2784'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_283fa7f9d6cb4247b25c' AND y."productId" = 'zn_r2784') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2784' WHERE "productId" = 'p_283fa7f9d6cb4247b25c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c');
UPDATE "PriceHistory" SET "productId" = 'zn_r2784' WHERE "productId" = 'p_283fa7f9d6cb4247b25c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2784', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_283fa7f9d6cb4247b25c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_283fa7f9d6cb4247b25c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2784');
UPDATE "CartItem" SET "productId" = 'zn_r2784' WHERE "productId" = 'p_283fa7f9d6cb4247b25c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2784' AND a."id" = 'p_283fa7f9d6cb4247b25c' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c');
DELETE FROM "Product" WHERE "id" = 'p_283fa7f9d6cb4247b25c' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_283fa7f9d6cb4247b25c');

-- Gazeta rojok muzqaymoq 100 g → Газета рожок
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_62004b535a0944c3920a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_62004b535a0944c3920a' AND b."id" = 'zl_19915'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_62004b535a0944c3920a' AND y."productId" = 'zl_19915') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_19915' WHERE "productId" = 'p_62004b535a0944c3920a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a');
UPDATE "PriceHistory" SET "productId" = 'zl_19915' WHERE "productId" = 'p_62004b535a0944c3920a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_19915', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_62004b535a0944c3920a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_62004b535a0944c3920a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_19915');
UPDATE "CartItem" SET "productId" = 'zl_19915' WHERE "productId" = 'p_62004b535a0944c3920a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_19915' AND a."id" = 'p_62004b535a0944c3920a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a');
DELETE FROM "Product" WHERE "id" = 'p_62004b535a0944c3920a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_62004b535a0944c3920a');

-- Lavash xamir dumalok → Лаваш хамир думалок 10 dona
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6a618fd3a8bf49b19247', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6a618fd3a8bf49b19247' AND b."id" = 'zl_15422'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6a618fd3a8bf49b19247' AND y."productId" = 'zl_15422') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_15422' WHERE "productId" = 'p_6a618fd3a8bf49b19247' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247');
UPDATE "PriceHistory" SET "productId" = 'zl_15422' WHERE "productId" = 'p_6a618fd3a8bf49b19247' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_15422', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6a618fd3a8bf49b19247' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6a618fd3a8bf49b19247' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_15422');
UPDATE "CartItem" SET "productId" = 'zl_15422' WHERE "productId" = 'p_6a618fd3a8bf49b19247' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_15422' AND a."id" = 'p_6a618fd3a8bf49b19247' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247');
DELETE FROM "Product" WHERE "id" = 'p_6a618fd3a8bf49b19247' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6a618fd3a8bf49b19247');

-- Monster energetik 500 g → Monster Energy, 0.5 л
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_509c9ffb01f744219c91', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_509c9ffb01f744219c91' AND b."id" = 'an_23025'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_509c9ffb01f744219c91' AND y."productId" = 'an_23025') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_23025' WHERE "productId" = 'p_509c9ffb01f744219c91' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91');
UPDATE "PriceHistory" SET "productId" = 'an_23025' WHERE "productId" = 'p_509c9ffb01f744219c91' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_23025', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_509c9ffb01f744219c91' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_509c9ffb01f744219c91' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_23025');
UPDATE "CartItem" SET "productId" = 'an_23025' WHERE "productId" = 'p_509c9ffb01f744219c91' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_23025' AND a."id" = 'p_509c9ffb01f744219c91' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91');
DELETE FROM "Product" WHERE "id" = 'p_509c9ffb01f744219c91' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_509c9ffb01f744219c91');

-- Totli kulcha → Totli kulchatoy
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_637b880c46dc4c5388fc', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_637b880c46dc4c5388fc' AND b."id" = 'bs_21243'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_637b880c46dc4c5388fc' AND y."productId" = 'bs_21243') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21243' WHERE "productId" = 'p_637b880c46dc4c5388fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc');
UPDATE "PriceHistory" SET "productId" = 'bs_21243' WHERE "productId" = 'p_637b880c46dc4c5388fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21243', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_637b880c46dc4c5388fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_637b880c46dc4c5388fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21243');
UPDATE "CartItem" SET "productId" = 'bs_21243' WHERE "productId" = 'p_637b880c46dc4c5388fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21243' AND a."id" = 'p_637b880c46dc4c5388fc' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc');
DELETE FROM "Product" WHERE "id" = 'p_637b880c46dc4c5388fc' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_637b880c46dc4c5388fc');

-- Ayron Rash Milk 900 ml → Akron rash milk.
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_675e5214227e43b192d5', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_675e5214227e43b192d5' AND b."id" = 'an_20958'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_675e5214227e43b192d5' AND y."productId" = 'an_20958') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_20958' WHERE "productId" = 'p_675e5214227e43b192d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5');
UPDATE "PriceHistory" SET "productId" = 'an_20958' WHERE "productId" = 'p_675e5214227e43b192d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_20958', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_675e5214227e43b192d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_675e5214227e43b192d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_20958');
UPDATE "CartItem" SET "productId" = 'an_20958' WHERE "productId" = 'p_675e5214227e43b192d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_20958' AND a."id" = 'p_675e5214227e43b192d5' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5');
DELETE FROM "Product" WHERE "id" = 'p_675e5214227e43b192d5' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_675e5214227e43b192d5');

-- Sut Lactel 6% → Lactel молоко твердый шт 6%
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_677540d767634f3abd3a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_677540d767634f3abd3a' AND b."id" = 'bs_20530'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_677540d767634f3abd3a' AND y."productId" = 'bs_20530') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20530' WHERE "productId" = 'p_677540d767634f3abd3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a');
UPDATE "PriceHistory" SET "productId" = 'bs_20530' WHERE "productId" = 'p_677540d767634f3abd3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20530', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_677540d767634f3abd3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_677540d767634f3abd3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20530');
UPDATE "CartItem" SET "productId" = 'bs_20530' WHERE "productId" = 'p_677540d767634f3abd3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20530' AND a."id" = 'p_677540d767634f3abd3a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a');
DELETE FROM "Product" WHERE "id" = 'p_677540d767634f3abd3a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_677540d767634f3abd3a');

-- Shokolad kartoshka 1 kg → Kartoshka shokolad
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_665b8741bd4a41869ad1', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_665b8741bd4a41869ad1' AND b."id" = 'zl_21699'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_665b8741bd4a41869ad1' AND y."productId" = 'zl_21699') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_21699' WHERE "productId" = 'p_665b8741bd4a41869ad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1');
UPDATE "PriceHistory" SET "productId" = 'zl_21699' WHERE "productId" = 'p_665b8741bd4a41869ad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_21699', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_665b8741bd4a41869ad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_665b8741bd4a41869ad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_21699');
UPDATE "CartItem" SET "productId" = 'zl_21699' WHERE "productId" = 'p_665b8741bd4a41869ad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_21699' AND a."id" = 'p_665b8741bd4a41869ad1' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1');
DELETE FROM "Product" WHERE "id" = 'p_665b8741bd4a41869ad1' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_665b8741bd4a41869ad1');

-- Sok qayin 3000 g → Berezoviy sok 3 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_6ac0499c86b54916bd1a', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_6ac0499c86b54916bd1a' AND b."id" = 'zl_18315'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_6ac0499c86b54916bd1a' AND y."productId" = 'zl_18315') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_18315' WHERE "productId" = 'p_6ac0499c86b54916bd1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a');
UPDATE "PriceHistory" SET "productId" = 'zl_18315' WHERE "productId" = 'p_6ac0499c86b54916bd1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_18315', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_6ac0499c86b54916bd1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_6ac0499c86b54916bd1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_18315');
UPDATE "CartItem" SET "productId" = 'zl_18315' WHERE "productId" = 'p_6ac0499c86b54916bd1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_18315' AND a."id" = 'p_6ac0499c86b54916bd1a' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a');
DELETE FROM "Product" WHERE "id" = 'p_6ac0499c86b54916bd1a' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_6ac0499c86b54916bd1a');

-- Chips Lay's 70 g → Lay's 70 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_8461d4f613ed48c285e0', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8461d4f613ed48c285e0' AND b."id" = 'zl_10809'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8461d4f613ed48c285e0' AND y."productId" = 'zl_10809') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10809' WHERE "productId" = 'p_8461d4f613ed48c285e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0');
UPDATE "PriceHistory" SET "productId" = 'zl_10809' WHERE "productId" = 'p_8461d4f613ed48c285e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10809', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8461d4f613ed48c285e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8461d4f613ed48c285e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10809');
UPDATE "CartItem" SET "productId" = 'zl_10809' WHERE "productId" = 'p_8461d4f613ed48c285e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10809' AND a."id" = 'p_8461d4f613ed48c285e0' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0');
DELETE FROM "Product" WHERE "id" = 'p_8461d4f613ed48c285e0' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8461d4f613ed48c285e0');

-- Sosiska sutli Ro'zmetov → Sosiska Ro'zmetov sutli 400 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_8ac6787c91f24359a649', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_8ac6787c91f24359a649' AND b."id" = 'zl_22629'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_8ac6787c91f24359a649' AND y."productId" = 'zl_22629') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22629' WHERE "productId" = 'p_8ac6787c91f24359a649' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649');
UPDATE "PriceHistory" SET "productId" = 'zl_22629' WHERE "productId" = 'p_8ac6787c91f24359a649' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22629', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_8ac6787c91f24359a649' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_8ac6787c91f24359a649' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22629');
UPDATE "CartItem" SET "productId" = 'zl_22629' WHERE "productId" = 'p_8ac6787c91f24359a649' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22629' AND a."id" = 'p_8ac6787c91f24359a649' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649');
DELETE FROM "Product" WHERE "id" = 'p_8ac6787c91f24359a649' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_8ac6787c91f24359a649');

-- Muzqaymoq qora kum 80 g → мороженое кора кум 80гр
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_874e17a62a5e4f8aa7c8', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_874e17a62a5e4f8aa7c8' AND b."id" = 'zn_r3251'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_874e17a62a5e4f8aa7c8' AND y."productId" = 'zn_r3251') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r3251' WHERE "productId" = 'p_874e17a62a5e4f8aa7c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8');
UPDATE "PriceHistory" SET "productId" = 'zn_r3251' WHERE "productId" = 'p_874e17a62a5e4f8aa7c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r3251', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_874e17a62a5e4f8aa7c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_874e17a62a5e4f8aa7c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r3251');
UPDATE "CartItem" SET "productId" = 'zn_r3251' WHERE "productId" = 'p_874e17a62a5e4f8aa7c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r3251' AND a."id" = 'p_874e17a62a5e4f8aa7c8' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8');
DELETE FROM "Product" WHERE "id" = 'p_874e17a62a5e4f8aa7c8' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_874e17a62a5e4f8aa7c8');

-- Muzqaymoq Sherin eskimo 80 g → SHERIN ESKIMO
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_9a94960a72934cb08f23', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9a94960a72934cb08f23' AND b."id" = 'zn_r2044'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9a94960a72934cb08f23' AND y."productId" = 'zn_r2044') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r2044' WHERE "productId" = 'p_9a94960a72934cb08f23' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23');
UPDATE "PriceHistory" SET "productId" = 'zn_r2044' WHERE "productId" = 'p_9a94960a72934cb08f23' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r2044', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9a94960a72934cb08f23' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9a94960a72934cb08f23' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r2044');
UPDATE "CartItem" SET "productId" = 'zn_r2044' WHERE "productId" = 'p_9a94960a72934cb08f23' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r2044' AND a."id" = 'p_9a94960a72934cb08f23' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23');
DELETE FROM "Product" WHERE "id" = 'p_9a94960a72934cb08f23' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9a94960a72934cb08f23');

-- Charos sovun 5 tali → Charos soap
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_99721deb1d0a431f854b', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_99721deb1d0a431f854b' AND b."id" = 'bs_21030'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_99721deb1d0a431f854b' AND y."productId" = 'bs_21030') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_21030' WHERE "productId" = 'p_99721deb1d0a431f854b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b');
UPDATE "PriceHistory" SET "productId" = 'bs_21030' WHERE "productId" = 'p_99721deb1d0a431f854b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_21030', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_99721deb1d0a431f854b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_99721deb1d0a431f854b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_21030');
UPDATE "CartItem" SET "productId" = 'bs_21030' WHERE "productId" = 'p_99721deb1d0a431f854b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_21030' AND a."id" = 'p_99721deb1d0a431f854b' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b');
DELETE FROM "Product" WHERE "id" = 'p_99721deb1d0a431f854b' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_99721deb1d0a431f854b');

-- Mandarin yashikli → Mandarin yashikli
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b974b5ab08274b2aaa77', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b974b5ab08274b2aaa77' AND b."id" = 'an_17121'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b974b5ab08274b2aaa77' AND y."productId" = 'an_17121') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17121' WHERE "productId" = 'p_b974b5ab08274b2aaa77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77');
UPDATE "PriceHistory" SET "productId" = 'an_17121' WHERE "productId" = 'p_b974b5ab08274b2aaa77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17121', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b974b5ab08274b2aaa77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b974b5ab08274b2aaa77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17121');
UPDATE "CartItem" SET "productId" = 'an_17121' WHERE "productId" = 'p_b974b5ab08274b2aaa77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17121' AND a."id" = 'p_b974b5ab08274b2aaa77' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77');
DELETE FROM "Product" WHERE "id" = 'p_b974b5ab08274b2aaa77' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b974b5ab08274b2aaa77');

-- Juss suv 250 g → Juss suv
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a13aba2b9e8843e1bbf3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a13aba2b9e8843e1bbf3' AND b."id" = 'an_15637'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a13aba2b9e8843e1bbf3' AND y."productId" = 'an_15637') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15637' WHERE "productId" = 'p_a13aba2b9e8843e1bbf3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3');
UPDATE "PriceHistory" SET "productId" = 'an_15637' WHERE "productId" = 'p_a13aba2b9e8843e1bbf3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15637', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a13aba2b9e8843e1bbf3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a13aba2b9e8843e1bbf3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15637');
UPDATE "CartItem" SET "productId" = 'an_15637' WHERE "productId" = 'p_a13aba2b9e8843e1bbf3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15637' AND a."id" = 'p_a13aba2b9e8843e1bbf3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3');
DELETE FROM "Product" WHERE "id" = 'p_a13aba2b9e8843e1bbf3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a13aba2b9e8843e1bbf3');

-- Kuddus 700 g muzqaymoq → QUDDUS ICE CREM
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_b250477f9e9f4eeb8bce', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_b250477f9e9f4eeb8bce' AND b."id" = 'an_15405'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_b250477f9e9f4eeb8bce' AND y."productId" = 'an_15405') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_15405' WHERE "productId" = 'p_b250477f9e9f4eeb8bce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce');
UPDATE "PriceHistory" SET "productId" = 'an_15405' WHERE "productId" = 'p_b250477f9e9f4eeb8bce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_15405', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_b250477f9e9f4eeb8bce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_b250477f9e9f4eeb8bce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_15405');
UPDATE "CartItem" SET "productId" = 'an_15405' WHERE "productId" = 'p_b250477f9e9f4eeb8bce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_15405' AND a."id" = 'p_b250477f9e9f4eeb8bce' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce');
DELETE FROM "Product" WHERE "id" = 'p_b250477f9e9f4eeb8bce' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_b250477f9e9f4eeb8bce');

-- Kopcha 1 kg muzqaymoq → Qopcha 1kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a6525a9a553749c5b703', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a6525a9a553749c5b703' AND b."id" = 'bs_20849'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a6525a9a553749c5b703' AND y."productId" = 'bs_20849') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20849' WHERE "productId" = 'p_a6525a9a553749c5b703' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703');
UPDATE "PriceHistory" SET "productId" = 'bs_20849' WHERE "productId" = 'p_a6525a9a553749c5b703' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20849', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a6525a9a553749c5b703' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a6525a9a553749c5b703' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20849');
UPDATE "CartItem" SET "productId" = 'bs_20849' WHERE "productId" = 'p_a6525a9a553749c5b703' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20849' AND a."id" = 'p_a6525a9a553749c5b703' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703');
DELETE FROM "Product" WHERE "id" = 'p_a6525a9a553749c5b703' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a6525a9a553749c5b703');

-- Oneo saqich → oneo zvachka 14 gr
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a846347e45bd4fa38c87', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a846347e45bd4fa38c87' AND b."id" = 'an_17017'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a846347e45bd4fa38c87' AND y."productId" = 'an_17017') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17017' WHERE "productId" = 'p_a846347e45bd4fa38c87' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87');
UPDATE "PriceHistory" SET "productId" = 'an_17017' WHERE "productId" = 'p_a846347e45bd4fa38c87' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17017', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a846347e45bd4fa38c87' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a846347e45bd4fa38c87' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17017');
UPDATE "CartItem" SET "productId" = 'an_17017' WHERE "productId" = 'p_a846347e45bd4fa38c87' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17017' AND a."id" = 'p_a846347e45bd4fa38c87' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87');
DELETE FROM "Product" WHERE "id" = 'p_a846347e45bd4fa38c87' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a846347e45bd4fa38c87');

-- Muzqaymoq grand → мороженое гранд
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a06bbea2546d448b97dd', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a06bbea2546d448b97dd' AND b."id" = 'bs_20120'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a06bbea2546d448b97dd' AND y."productId" = 'bs_20120') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20120' WHERE "productId" = 'p_a06bbea2546d448b97dd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd');
UPDATE "PriceHistory" SET "productId" = 'bs_20120' WHERE "productId" = 'p_a06bbea2546d448b97dd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20120', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a06bbea2546d448b97dd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a06bbea2546d448b97dd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20120');
UPDATE "CartItem" SET "productId" = 'bs_20120' WHERE "productId" = 'p_a06bbea2546d448b97dd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20120' AND a."id" = 'p_a06bbea2546d448b97dd' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd');
DELETE FROM "Product" WHERE "id" = 'p_a06bbea2546d448b97dd' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a06bbea2546d448b97dd');

-- Mayonez chigatoy 0.25 ml → Chig'atoy mayanez 0.25g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_9bfe75b398484512b052', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_9bfe75b398484512b052' AND b."id" = 'zn_r7787'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_9bfe75b398484512b052' AND y."productId" = 'zn_r7787') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7787' WHERE "productId" = 'p_9bfe75b398484512b052' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052');
UPDATE "PriceHistory" SET "productId" = 'zn_r7787' WHERE "productId" = 'p_9bfe75b398484512b052' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zn_r7787', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_9bfe75b398484512b052' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_9bfe75b398484512b052' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7787');
UPDATE "CartItem" SET "productId" = 'zn_r7787' WHERE "productId" = 'p_9bfe75b398484512b052' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7787' AND a."id" = 'p_9bfe75b398484512b052' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052');
DELETE FROM "Product" WHERE "id" = 'p_9bfe75b398484512b052' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_9bfe75b398484512b052');

-- Kinder bueno → Kinder Bueno 39g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a93b3659bfc249ddb8a4', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a93b3659bfc249ddb8a4' AND b."id" = 'bs_10622'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a93b3659bfc249ddb8a4' AND y."productId" = 'bs_10622') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_10622' WHERE "productId" = 'p_a93b3659bfc249ddb8a4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4');
UPDATE "PriceHistory" SET "productId" = 'bs_10622' WHERE "productId" = 'p_a93b3659bfc249ddb8a4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_10622', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a93b3659bfc249ddb8a4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a93b3659bfc249ddb8a4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_10622');
UPDATE "CartItem" SET "productId" = 'bs_10622' WHERE "productId" = 'p_a93b3659bfc249ddb8a4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_10622' AND a."id" = 'p_a93b3659bfc249ddb8a4' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4');
DELETE FROM "Product" WHERE "id" = 'p_a93b3659bfc249ddb8a4' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a93b3659bfc249ddb8a4');

-- Chupli novvot → Novvot cho'plik kg
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_a7b78bf1c80a401c8578', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_a7b78bf1c80a401c8578' AND b."id" = 'bs_12339'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_a7b78bf1c80a401c8578' AND y."productId" = 'bs_12339') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12339' WHERE "productId" = 'p_a7b78bf1c80a401c8578' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578');
UPDATE "PriceHistory" SET "productId" = 'bs_12339' WHERE "productId" = 'p_a7b78bf1c80a401c8578' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_12339', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_a7b78bf1c80a401c8578' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_a7b78bf1c80a401c8578' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_12339');
UPDATE "CartItem" SET "productId" = 'bs_12339' WHERE "productId" = 'p_a7b78bf1c80a401c8578' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_12339' AND a."id" = 'p_a7b78bf1c80a401c8578' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578');
DELETE FROM "Product" WHERE "id" = 'p_a7b78bf1c80a401c8578' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_a7b78bf1c80a401c8578');

-- Banana muzqaymoq 70 g → Banan morojna
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_d473e123ba6546a89be3', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d473e123ba6546a89be3' AND b."id" = 'bs_20200'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d473e123ba6546a89be3' AND y."productId" = 'bs_20200') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20200' WHERE "productId" = 'p_d473e123ba6546a89be3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3');
UPDATE "PriceHistory" SET "productId" = 'bs_20200' WHERE "productId" = 'p_d473e123ba6546a89be3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'bs_20200', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d473e123ba6546a89be3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d473e123ba6546a89be3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'bs_20200');
UPDATE "CartItem" SET "productId" = 'bs_20200' WHERE "productId" = 'p_d473e123ba6546a89be3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'bs_20200' AND a."id" = 'p_d473e123ba6546a89be3' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3');
DELETE FROM "Product" WHERE "id" = 'p_d473e123ba6546a89be3' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d473e123ba6546a89be3');

-- Smetana 25% Sadaf 450 g → Smetana Sadaf 25%
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_d261fabb25884aa7867f', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d261fabb25884aa7867f' AND b."id" = 'zl_17854'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d261fabb25884aa7867f' AND y."productId" = 'zl_17854') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_17854' WHERE "productId" = 'p_d261fabb25884aa7867f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f');
UPDATE "PriceHistory" SET "productId" = 'zl_17854' WHERE "productId" = 'p_d261fabb25884aa7867f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_17854', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d261fabb25884aa7867f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d261fabb25884aa7867f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_17854');
UPDATE "CartItem" SET "productId" = 'zl_17854' WHERE "productId" = 'p_d261fabb25884aa7867f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_17854' AND a."id" = 'p_d261fabb25884aa7867f' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f');
DELETE FROM "Product" WHERE "id" = 'p_d261fabb25884aa7867f' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d261fabb25884aa7867f');

-- Koka Cola 1.0 L → Coca-Cola, ширин, ПЭТ бутилка 1,0 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_d4b56fc2a2574a3899c9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_d4b56fc2a2574a3899c9' AND b."id" = 'zl_11380'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_d4b56fc2a2574a3899c9' AND y."productId" = 'zl_11380') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11380' WHERE "productId" = 'p_d4b56fc2a2574a3899c9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9');
UPDATE "PriceHistory" SET "productId" = 'zl_11380' WHERE "productId" = 'p_d4b56fc2a2574a3899c9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11380', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_d4b56fc2a2574a3899c9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_d4b56fc2a2574a3899c9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11380');
UPDATE "CartItem" SET "productId" = 'zl_11380' WHERE "productId" = 'p_d4b56fc2a2574a3899c9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11380' AND a."id" = 'p_d4b56fc2a2574a3899c9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9');
DELETE FROM "Product" WHERE "id" = 'p_d4b56fc2a2574a3899c9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_d4b56fc2a2574a3899c9');

-- Chips Lay's 225 g → Lay's 225 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_c1ce8cec8e2d4d02b0b9', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_c1ce8cec8e2d4d02b0b9' AND b."id" = 'zl_10804'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_c1ce8cec8e2d4d02b0b9' AND y."productId" = 'zl_10804') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10804' WHERE "productId" = 'p_c1ce8cec8e2d4d02b0b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9');
UPDATE "PriceHistory" SET "productId" = 'zl_10804' WHERE "productId" = 'p_c1ce8cec8e2d4d02b0b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10804', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_c1ce8cec8e2d4d02b0b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_c1ce8cec8e2d4d02b0b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10804');
UPDATE "CartItem" SET "productId" = 'zl_10804' WHERE "productId" = 'p_c1ce8cec8e2d4d02b0b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10804' AND a."id" = 'p_c1ce8cec8e2d4d02b0b9' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9');
DELETE FROM "Product" WHERE "id" = 'p_c1ce8cec8e2d4d02b0b9' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_c1ce8cec8e2d4d02b0b9');

-- Omaf 0.35 L → Omaf 0.35
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_ebee8ba615b34b8e9131', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_ebee8ba615b34b8e9131' AND b."id" = 'zl_22644'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_ebee8ba615b34b8e9131' AND y."productId" = 'zl_22644') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_22644' WHERE "productId" = 'p_ebee8ba615b34b8e9131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131');
UPDATE "PriceHistory" SET "productId" = 'zl_22644' WHERE "productId" = 'p_ebee8ba615b34b8e9131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_22644', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_ebee8ba615b34b8e9131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_ebee8ba615b34b8e9131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_22644');
UPDATE "CartItem" SET "productId" = 'zl_22644' WHERE "productId" = 'p_ebee8ba615b34b8e9131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_22644' AND a."id" = 'p_ebee8ba615b34b8e9131' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131');
DELETE FROM "Product" WHERE "id" = 'p_ebee8ba615b34b8e9131' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_ebee8ba615b34b8e9131');

-- Pech pech kruassan 280 g → pech pech kurasan
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_f9e6410917c04536bdde', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_f9e6410917c04536bdde' AND b."id" = 'an_17231'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_f9e6410917c04536bdde' AND y."productId" = 'an_17231') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_17231' WHERE "productId" = 'p_f9e6410917c04536bdde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde');
UPDATE "PriceHistory" SET "productId" = 'an_17231' WHERE "productId" = 'p_f9e6410917c04536bdde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'an_17231', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_f9e6410917c04536bdde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_f9e6410917c04536bdde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_17231');
UPDATE "CartItem" SET "productId" = 'an_17231' WHERE "productId" = 'p_f9e6410917c04536bdde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_17231' AND a."id" = 'p_f9e6410917c04536bdde' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde');
DELETE FROM "Product" WHERE "id" = 'p_f9e6410917c04536bdde' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_f9e6410917c04536bdde');

-- Pepsi Cola 1.5 L → Pepsi, ПЭТ бутилка 1,5 L
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_fab87bd112d248bda689', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fab87bd112d248bda689' AND b."id" = 'zl_11386'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fab87bd112d248bda689' AND y."productId" = 'zl_11386') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_11386' WHERE "productId" = 'p_fab87bd112d248bda689' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689');
UPDATE "PriceHistory" SET "productId" = 'zl_11386' WHERE "productId" = 'p_fab87bd112d248bda689' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_11386', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fab87bd112d248bda689' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fab87bd112d248bda689' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_11386');
UPDATE "CartItem" SET "productId" = 'zl_11386' WHERE "productId" = 'p_fab87bd112d248bda689' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_11386' AND a."id" = 'p_fab87bd112d248bda689' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689');
DELETE FROM "Product" WHERE "id" = 'p_fab87bd112d248bda689' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fab87bd112d248bda689');

-- Shirin makkajo'xori naturel → Naturella Кукуруза сахарная 425 ml
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_fbfcd3e6bb8246dab1fb', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fbfcd3e6bb8246dab1fb' AND b."id" = 'zl_10114'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fbfcd3e6bb8246dab1fb' AND y."productId" = 'zl_10114') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10114' WHERE "productId" = 'p_fbfcd3e6bb8246dab1fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb');
UPDATE "PriceHistory" SET "productId" = 'zl_10114' WHERE "productId" = 'p_fbfcd3e6bb8246dab1fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10114', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fbfcd3e6bb8246dab1fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fbfcd3e6bb8246dab1fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10114');
UPDATE "CartItem" SET "productId" = 'zl_10114' WHERE "productId" = 'p_fbfcd3e6bb8246dab1fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10114' AND a."id" = 'p_fbfcd3e6bb8246dab1fb' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb');
DELETE FROM "Product" WHERE "id" = 'p_fbfcd3e6bb8246dab1fb' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fbfcd3e6bb8246dab1fb');

-- Choy Ahmad Tea ko'k → Ахмад кук 100 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mgv_p_fcd9be434c44464aa114', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'p_fcd9be434c44464aa114' AND b."id" = 'zl_10647'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'p_fcd9be434c44464aa114' AND y."productId" = 'zl_10647') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zl_10647' WHERE "productId" = 'p_fcd9be434c44464aa114' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114');
UPDATE "PriceHistory" SET "productId" = 'zl_10647' WHERE "productId" = 'p_fcd9be434c44464aa114' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114');
INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT 'zl_10647', i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = 'p_fcd9be434c44464aa114' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114')
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";
DELETE FROM "CartItem" c WHERE c."productId" = 'p_fcd9be434c44464aa114' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zl_10647');
UPDATE "CartItem" SET "productId" = 'zl_10647' WHERE "productId" = 'p_fcd9be434c44464aa114' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zl_10647' AND a."id" = 'p_fcd9be434c44464aa114' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114');
DELETE FROM "Product" WHERE "id" = 'p_fcd9be434c44464aa114' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mgv_p_fcd9be434c44464aa114');
