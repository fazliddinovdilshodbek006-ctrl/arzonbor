-- IF NOT EXISTS: a preview build already created this table under an earlier
-- migration name, so this must be safe to run again.
CREATE TABLE IF NOT EXISTS "ProductMerge" (
    "id" TEXT NOT NULL,
    "fromId" TEXT NOT NULL,
    "intoId" TEXT NOT NULL,
    "fromName" TEXT NOT NULL,
    "intoName" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "product" TEXT NOT NULL,
    "priceIds" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ProductMerge_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "ProductMerge_intoId_idx" ON "ProductMerge"("intoId");
