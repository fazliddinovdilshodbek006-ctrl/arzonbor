-- 16-noyabr tuzatishlari PR #16 birlashtirilgandan keyin qo'shilgani uchun botga yetib bormagan edi.
-- Almashtirilgan rasmlar: yangi manzil (?v=2), shunda Telegram/brauzer eski rasmni keshdan ko'rsatmaydi.
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14825.webp?v=2' WHERE "id" = 'zl_14825';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20166.webp?v=2' WHERE "id" = 'zl_20166';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13736.webp?v=2' WHERE "id" = 'zl_13736';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16499.webp?v=2' WHERE "id" = 'zl_16499';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20874.webp?v=2' WHERE "id" = 'zl_20874';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21431.webp?v=2' WHERE "id" = 'zl_21431';
-- Damskiy uzum: eski .jpg o'rniga yangi .webp
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13161.webp' WHERE "id" = 'zl_13161';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13169.webp' WHERE "id" = 'zl_13169';
-- Medofka konfet: rasm noto'g'ri edi (choy qutisi), to'g'ri rasm topilguncha bo'sh qoladi.
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22385';
