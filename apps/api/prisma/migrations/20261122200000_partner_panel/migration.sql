-- Store-owner panel (/hamkor): owner accounts and their answers about products.
CREATE TABLE IF NOT EXISTS "Partner" (
    "id" TEXT NOT NULL,
    "login" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "storeIds" TEXT[],
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Partner_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Partner_login_key" ON "Partner"("login");

CREATE TABLE IF NOT EXISTS "PartnerNote" (
    "id" TEXT NOT NULL,
    "partnerId" TEXT NOT NULL,
    "problem" TEXT NOT NULL,
    "productId" TEXT NOT NULL,
    "answer" TEXT NOT NULL,
    "otherId" TEXT,
    "text" TEXT,
    "mergeId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PartnerNote_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PartnerNote_partnerId_productId_idx" ON "PartnerNote"("partnerId", "productId");

-- Abdulaziz aka: owner of both Zelen stores, Anora and Bisyor. The password itself is not stored.
INSERT INTO "Partner" ("id", "login", "name", "passwordHash", "storeIds")
VALUES ('partner_abdulaziz', 'abdulaziz', 'Abdulaziz aka', 'scrypt$f4d897cd0d0a28aaaff14b9338adbfbb$551249bc396fa2b0c1565d8abc5f8217d907a4eeccedc79403f9412a243f0f3c83a0eaecf2d7d562768b9cc688eb9539af574a3284006ee8cf806e989e5c1d5b', ARRAY['zelen','zelen-neoclassic','anora','bisyor'])
ON CONFLICT ("id") DO NOTHING;
