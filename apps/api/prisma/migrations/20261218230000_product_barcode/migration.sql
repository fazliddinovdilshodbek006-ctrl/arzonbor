-- Real manufacturer barcode on the app product (separate from the owner's own 200… series in MasterProduct).
ALTER TABLE "Product" ADD COLUMN "barcode" TEXT;
ALTER TABLE "Product" ADD COLUMN "barcodeSource" TEXT;
CREATE INDEX "Product_barcode_idx" ON "Product"("barcode");
