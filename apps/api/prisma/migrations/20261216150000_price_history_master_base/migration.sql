-- Narx tarixi ("arzonladi" belgisi uchun) va asosiy mahsulot bazasi.
-- Safe to run again: everything is IF NOT EXISTS / ON CONFLICT DO NOTHING.

-- 1. The master product base. These two tables were created directly in Neon
--    on 15 Dec 2026 (with exactly these columns); here they become part of the
--    schema. On that database the CREATE statements change nothing.
CREATE TABLE IF NOT EXISTS "MasterProduct" (
    "barcode" TEXT NOT NULL,
    "section" TEXT NOT NULL,
    "subsection" TEXT NOT NULL,
    "brand" TEXT,
    "kind" TEXT,
    "nameLatin" TEXT NOT NULL,
    "nameCyrillic" TEXT,
    "sizeText" TEXT,
    "unit" TEXT,
    "sectionConfidence" TEXT NOT NULL DEFAULT 'aniq',
    "createdAt" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "MasterProduct_pkey" PRIMARY KEY ("barcode")
);
CREATE INDEX IF NOT EXISTS "MasterProduct_section_idx" ON "MasterProduct"("section", "subsection");
CREATE INDEX IF NOT EXISTS "MasterProduct_brand_idx" ON "MasterProduct"("brand");

CREATE TABLE IF NOT EXISTS "MasterLink" (
    "storeId" TEXT NOT NULL,
    "storeCode" TEXT NOT NULL,
    "barcode" TEXT NOT NULL,
    CONSTRAINT "MasterLink_pkey" PRIMARY KEY ("storeId", "storeCode")
);
CREATE INDEX IF NOT EXISTS "MasterLink_barcode_idx" ON "MasterLink"("barcode");

-- 2. Price history.
CREATE TABLE IF NOT EXISTS "PriceHistory" (
    "id" TEXT NOT NULL,
    "productId" TEXT NOT NULL,
    "storeId" TEXT NOT NULL,
    "amount" INTEGER NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "source" TEXT NOT NULL DEFAULT 'import',
    CONSTRAINT "PriceHistory_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PriceHistory_productId_storeId_startedAt_idx" ON "PriceHistory"("productId", "storeId", "startedAt");
CREATE INDEX IF NOT EXISTS "PriceHistory_storeId_startedAt_idx" ON "PriceHistory"("storeId", "startedAt");

-- 3. The running "arzonladi" drop on each price.
ALTER TABLE "Price" ADD COLUMN IF NOT EXISTS "dropFrom" INTEGER;
ALTER TABLE "Price" ADD COLUMN IF NOT EXISTS "droppedAt" TIMESTAMP(3);

-- 4. History starts with today's prices (dated when each was last changed).
INSERT INTO "PriceHistory" ("id", "productId", "storeId", "amount", "startedAt", "source")
SELECT 'ph_start_' || p."id", p."productId", p."storeId", p."amount", p."updatedAt", 'start'
FROM "Price" p
ON CONFLICT ("id") DO NOTHING;
