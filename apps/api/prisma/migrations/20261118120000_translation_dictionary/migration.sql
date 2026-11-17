-- Russian ↔ Uzbek translation (stage 2). Only adds columns and tables.

ALTER TABLE "Product"
  ADD COLUMN "brand"             TEXT,
  ADD COLUMN "nameRuLocked"      BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "translationIssues" TEXT NOT NULL DEFAULT '';

-- Russian names that already exist (typed in the admin panel or made by the
-- earlier AI translation) are kept as they are.
UPDATE "Product" SET "nameRuLocked" = true WHERE "nameRu" IS NOT NULL;

CREATE TABLE "GlossaryTerm" (
  "id"        TEXT NOT NULL,
  "ru"        TEXT NOT NULL,
  "uz"        TEXT NOT NULL,
  "gender"    TEXT,
  "isAdj"     BOOLEAN NOT NULL DEFAULT false,
  "gen"       TEXT,
  "ins"       TEXT,
  "uzAlt"     TEXT NOT NULL DEFAULT '',
  "status"    TEXT NOT NULL DEFAULT 'approved',
  "source"    TEXT NOT NULL DEFAULT 'owner',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "GlossaryTerm_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "GlossaryTerm_ru_key" ON "GlossaryTerm" ("ru");

CREATE TABLE "Brand" (
  "id"        TEXT NOT NULL,
  "latin"     TEXT NOT NULL,
  "cyrillic"  TEXT NOT NULL,
  "aliases"   TEXT NOT NULL DEFAULT '',
  "status"    TEXT NOT NULL DEFAULT 'approved',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Brand_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "Brand_latin_key" ON "Brand" ("latin");
