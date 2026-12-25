-- Flavours of one product shown as one card (David, 25 Dec 2026).
CREATE TABLE IF NOT EXISTS "ProductFamily" (
  "id" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "nameCyrillic" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "ProductFamily_pkey" PRIMARY KEY ("id")
);
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "familyId" TEXT;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "variantLabel" TEXT;
CREATE INDEX IF NOT EXISTS "Product_familyId_idx" ON "Product"("familyId");
DO $$ BEGIN
  ALTER TABLE "Product" ADD CONSTRAINT "Product_familyId_fkey" FOREIGN KEY ("familyId") REFERENCES "ProductFamily"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
