-- Do'kon fayli yuklanganda noto'g'ri bog'langan 3 ta narx alohida mahsulotga ajratiladi.
-- Narx farqi juda katta (3–8 barobar): bular boshqa mahsulot yoki boshqa qadoq.
-- Do'konning asl nomi saqlanmagan, shuning uchun yangi mahsulot "Tekshirish" ro'yxatiga tushadi
-- (needsReview) — nomini admin'da do'kon nomiga qarab to'g'rilash kerak.

-- Kartoshka: Zelen'da 7 000 so'm/kg (sabzavot), Bisyor 55 000 va Anora 54 000 — kartoshka pirojnoyi.
INSERT INTO "Product" ("id","name","unit","category","needsReview","isApproximate")
SELECT 'bs_12392', 'Kartoshka pirojnoe', 'kg', 'SHIRINLIK_GAZAK', true, false
WHERE EXISTS (SELECT 1 FROM "Price" WHERE "id" IN ('bsp_12392','anp_13686') AND "productId" = 'zl_21497')
ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_12392' WHERE "id" IN ('bsp_12392','anp_13686') AND "productId" = 'zl_21497' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_12392');

-- Spring qora choy 100 talik: Zelen 16 000, Anora 20 000, Bisyor 7 000 — Bisyor'dagisi kichik quti.
INSERT INTO "Product" ("id","name","unit","category","needsReview")
SELECT 'bs_20621', 'Choy qora paketli Spring', 'dona', 'ICHIMLIK', true
WHERE EXISTS (SELECT 1 FROM "Price" WHERE "id" = 'bsp_20621' AND "productId" = 'zl_10611')
ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'bs_20621' WHERE "id" = 'bsp_20621' AND "productId" = 'zl_10611' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'bs_20621');

-- Marta kir yuvish kukuni: Zelen 14 000, Neoclassic 5 000 — Neoclassic'dagisi kichik qadoq.
INSERT INTO "Product" ("id","name","unit","category","needsReview")
SELECT 'zn_r445', 'Marta kir yuvish kukuni, qo''lda yuvish uchun', 'dona', 'MAISHIY_KIMYO', true
WHERE EXISTS (SELECT 1 FROM "Price" WHERE "id" = 'znp_r445' AND "productId" = 'zl_12205')
ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r445' WHERE "id" = 'znp_r445' AND "productId" = 'zl_12205' AND EXISTS (SELECT 1 FROM "Product" WHERE "id" = 'zn_r445');
