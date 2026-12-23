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

-- 21 more cards shared one photo with another pack size. Each now gets its own:
-- an exact pack photo where one was found, otherwise the photo with its own size marked.
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22217_v2.webp' WHERE "id" = 'zl_22217' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22217.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14312_v2.webp' WHERE "id" = 'zl_14312' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14312.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22374_v2.webp' WHERE "id" = 'zl_22374' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22374.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10193_v2.webp' WHERE "id" = 'zl_10193' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10193.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13374_v2.webp' WHERE "id" = 'zl_13374' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13374.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22544_v2.webp' WHERE "id" = 'zl_22544' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22544.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21394_v2.webp' WHERE "id" = 'zl_21394' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21394.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_21874_v2.webp' WHERE "id" = 'an_21874' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_21874.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22849_v2.webp' WHERE "id" = 'zl_22849' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22849.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16090_v2.webp' WHERE "id" = 'zl_16090' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16090.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20558_v2.webp' WHERE "id" = 'zl_20558' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20558.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22848_v2.webp' WHERE "id" = 'zl_22848' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22848.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21047_v2.webp' WHERE "id" = 'zl_21047' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21047.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21049_v2.webp' WHERE "id" = 'zl_21049' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21049.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2720_v2.webp' WHERE "id" = 'zn_r2720' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2720.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22339_v2.webp' WHERE "id" = 'an_22339' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22339.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22529_v2.webp' WHERE "id" = 'an_22529' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22529.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_12664_v2.webp' WHERE "id" = 'bs_12664' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_12664.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10552_v2.webp' WHERE "id" = 'zl_10552' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10552.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r7888_v2.webp' WHERE "id" = 'zn_r7888' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21064.webp';
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22375_v2.webp' WHERE "id" = 'zl_22375' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22375.webp';
