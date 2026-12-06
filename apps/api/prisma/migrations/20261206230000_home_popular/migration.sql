-- Home "Ommabop": how much shoppers look for each product, per day.
CREATE TABLE "ProductInterest" (
    "productId" TEXT NOT NULL,
    "day" DATE NOT NULL,
    "points" INTEGER NOT NULL DEFAULT 0,
    "opens" INTEGER NOT NULL DEFAULT 0,
    "searches" INTEGER NOT NULL DEFAULT 0,
    "carts" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "ProductInterest_pkey" PRIMARY KEY ("productId","day")
);
CREATE INDEX "ProductInterest_day_idx" ON "ProductInterest"("day");
ALTER TABLE "ProductInterest" ADD CONSTRAINT "ProductInterest_productId_fkey" FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Home picks without a photo: no matching photo of the exact product was found,
-- so they are swapped for the same everyday item that has one.
-- Farg'ona un -> Korona un 1-nav 2 kg; Marvi 1 L -> Coca-Cola 1,5 L; Qatiq 3.5% Raduga -> Musaffo qatiq 3%.
UPDATE "Product" SET "isFeatured" = false WHERE "id" IN ('zl_19057', 'zl_21706', 'zl_22333') AND "imageUrl" IS NULL;
UPDATE "Product" SET "isFeatured" = true WHERE "id" IN ('zl_20533', 'zl_11353', 'zl_15625') AND "imageUrl" IS NOT NULL;
