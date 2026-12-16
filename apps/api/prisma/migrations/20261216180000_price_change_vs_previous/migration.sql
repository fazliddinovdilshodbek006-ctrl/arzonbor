-- "Arzonladi" / "Qimmatladi": each price change is shown against the price
-- just before it (David, 16 Dec 2026), replacing the 30-day-lowest rule.
-- Additive only: the old dropFrom / droppedAt columns stay (unused).

ALTER TABLE "Price" ADD COLUMN IF NOT EXISTS "prevAmount" INTEGER;
ALTER TABLE "Price" ADD COLUMN IF NOT EXISTS "prevSince" TIMESTAMP(3);
ALTER TABLE "Price" ADD COLUMN IF NOT EXISTS "changedAt" TIMESTAMP(3);

-- Fill them from the price history kept so far: for each price whose latest
-- history run matches today's amount and has an earlier, different run before it.
WITH h AS (
  SELECT "productId", "storeId", "amount", "startedAt",
         LAG("amount") OVER (PARTITION BY "productId", "storeId" ORDER BY "startedAt", "id") AS prev
  FROM "PriceHistory"
), runs AS (
  SELECT "productId", "storeId", "amount", "startedAt",
         ROW_NUMBER() OVER (PARTITION BY "productId", "storeId" ORDER BY "startedAt" DESC) AS rn
  FROM h
  WHERE prev IS NULL OR prev <> "amount"
)
UPDATE "Price" AS p
SET "prevAmount" = r2."amount", "prevSince" = r2."startedAt", "changedAt" = r1."startedAt"
FROM runs r1
JOIN runs r2 ON r2."productId" = r1."productId" AND r2."storeId" = r1."storeId" AND r2.rn = 2
WHERE r1.rn = 1
  AND p."productId" = r1."productId" AND p."storeId" = r1."storeId"
  AND p."amount" = r1."amount"
  AND p."prevAmount" IS NULL;
