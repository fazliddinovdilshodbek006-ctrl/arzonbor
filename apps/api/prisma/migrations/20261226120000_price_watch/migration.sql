-- "Narx tushsa xabar ber" (price-drop alerts), see PriceWatch in schema.prisma.
CREATE TABLE "PriceWatch" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "productId" TEXT NOT NULL,
    "basePrice" INTEGER,
    "notifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PriceWatch_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "PriceWatch_userId_productId_key" ON "PriceWatch"("userId", "productId");
CREATE INDEX "PriceWatch_productId_idx" ON "PriceWatch"("productId");

ALTER TABLE "PriceWatch" ADD CONSTRAINT "PriceWatch_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
