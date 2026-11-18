-- Latin / Cyrillic name forms for every product. Only adds columns: the
-- existing "name" is not touched. The forms themselves are filled in by the
-- API (src/names/pipeline.ts) the first time products are searched, or via
-- the admin "Nomlarni qayta hisoblash" button — no store data lives in git.

ALTER TABLE "Product"
  ADD COLUMN "nameOriginal"  TEXT,
  ADD COLUMN "nameLatin"     TEXT,
  ADD COLUMN "nameCyrillic"  TEXT,
  ADD COLUMN "nameLanguage"  TEXT,
  ADD COLUMN "nameLocked"    BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "needsReview"   BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "reviewReasons" TEXT NOT NULL DEFAULT '',
  ADD COLUMN "sizeValue"     DOUBLE PRECISION,
  ADD COLUMN "sizeUnit"      TEXT,
  ADD COLUMN "namesVersion"  INTEGER NOT NULL DEFAULT 0;

-- Keep a copy of today's name as the original. (For Zelen this is the name
-- from the sorted import list.)
UPDATE "Product" SET "nameOriginal" = "name" WHERE "nameOriginal" IS NULL;

CREATE INDEX "Product_needsReview_idx" ON "Product" ("needsReview");
CREATE INDEX "Product_namesVersion_idx" ON "Product" ("namesVersion");

CREATE TABLE "NameException" (
  "id"        TEXT NOT NULL,
  "latin"     TEXT NOT NULL,
  "cyrillic"  TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "NameException_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "NameException_latin_key" ON "NameException" ("latin");
