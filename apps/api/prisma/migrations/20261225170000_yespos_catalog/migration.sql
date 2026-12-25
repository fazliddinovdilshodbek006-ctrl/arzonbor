-- A store's YesPos catalogue as last read (names and prices), so leftover
-- codes can be checked by hand, and a list of checked code switches to apply.
CREATE TABLE "YesposCatalog" (
  "storeId" TEXT NOT NULL,
  "code" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "price" INTEGER NOT NULL,
  "takenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "YesposCatalog_pkey" PRIMARY KEY ("storeId", "code")
);

CREATE TABLE "YesposRelinkPlan" (
  "id" SERIAL NOT NULL,
  "storeId" TEXT NOT NULL,
  "oldCode" TEXT NOT NULL,
  "newCode" TEXT NOT NULL,
  "note" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "appliedAt" TIMESTAMP(3),
  CONSTRAINT "YesposRelinkPlan_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "YesposRelinkPlan_storeId_idx" ON "YesposRelinkPlan"("storeId");
