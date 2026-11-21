CREATE TABLE "ProductMerge" (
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
CREATE INDEX "ProductMerge_intoId_idx" ON "ProductMerge"("intoId");
