-- IF NOT EXISTS: a preview build already added this column under an earlier
-- migration name, so this must be safe to run again.
ALTER TABLE "Store" ADD COLUMN IF NOT EXISTS "importColumns" TEXT;
