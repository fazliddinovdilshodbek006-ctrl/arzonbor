-- Record of store codes switched from an old price file's codes to YesPos
-- codes (POST /yespos/relink), so the change can be undone if needed.
CREATE TABLE IF NOT EXISTS "YesposRelink" (
  "id" SERIAL PRIMARY KEY,
  "storeId" TEXT NOT NULL,
  "oldCode" TEXT NOT NULL,
  "newCode" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS "YesposRelink_storeId_idx" ON "YesposRelink" ("storeId");
