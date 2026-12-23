-- Restore the size-corrected photo for 10 cards: PR #128 shipped the older
-- file that shows another pack size (e.g. Oolong 8810 1 kg showed 400 g).
-- Only changes a card whose photo is still the old file.
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_19775_v2.webp' WHERE "id" = 'an_19775' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_19775.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_23375_v2.webp' WHERE "id" = 'an_23375' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_23375.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_0b85095944474f5c84db_v2.webp' WHERE "id" = 'p_0b85095944474f5c84db' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_0b85095944474f5c84db.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_13ff22b6b5234c819be9_v2.webp' WHERE "id" = 'p_13ff22b6b5234c819be9' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_13ff22b6b5234c819be9.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_39b30203ee954fd981e5_v2.webp' WHERE "id" = 'p_39b30203ee954fd981e5' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_39b30203ee954fd981e5.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_82802cd72c9946258256_v2.webp' WHERE "id" = 'p_82802cd72c9946258256' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_82802cd72c9946258256.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_8591bf46a3f7412c9cf0_v2.webp' WHERE "id" = 'p_8591bf46a3f7412c9cf0' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_8591bf46a3f7412c9cf0.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_91b78db7ea904e8394f7_v2.webp' WHERE "id" = 'p_91b78db7ea904e8394f7' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_91b78db7ea904e8394f7.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_aa5fd30456f341d0afd9_v2.webp' WHERE "id" = 'p_aa5fd30456f341d0afd9' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_aa5fd30456f341d0afd9.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_fdeec518911c4e5c8147_v2.webp' WHERE "id" = 'p_fdeec518911c4e5c8147' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_fdeec518911c4e5c8147.webp';
