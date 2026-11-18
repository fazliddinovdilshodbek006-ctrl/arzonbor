-- AlterTable
ALTER TABLE "Product" ADD COLUMN     "isFeatured" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "searchKey" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "searchExtra" TEXT NOT NULL DEFAULT '';

-- AlterTable
ALTER TABLE "Price" ADD COLUMN     "inStock" BOOLEAN NOT NULL DEFAULT true,
ADD COLUMN     "externalCode" TEXT;

-- Remove all test data (seeded products, prices and fake stores) before the
-- first real store is imported. Users and regions are kept.
DELETE FROM "CartItem";
DELETE FROM "Price";
DELETE FROM "Product";
DELETE FROM "Store";
