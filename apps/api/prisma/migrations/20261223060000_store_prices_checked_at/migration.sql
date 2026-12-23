-- When the store's prices were last checked (a file import or a YesPos sync),
-- even if no price changed (David, 2026-12-23: show on the card how fresh
-- each store's price is). Filled from the newest price update until then.
ALTER TABLE "Store" ADD COLUMN IF NOT EXISTS "pricesCheckedAt" TIMESTAMP(3);
UPDATE "Store" s SET "pricesCheckedAt" = p.last
FROM (SELECT "storeId", max("updatedAt") AS last FROM "Price" GROUP BY "storeId") p
WHERE p."storeId" = s.id AND s."pricesCheckedAt" IS NULL;
