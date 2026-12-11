-- One photo file served several different products (other weight, flavour or kind).
-- 1) The same product listed by two stores with the same photo is merged into one card.
-- 2) Products whose name does not match the shared photo lose it ("imageUrl" back to NULL);
--    the product the photo really shows keeps it.

-- detail: Nestle Nestogen 3 aralashma, 12 oylikdan 600 g → Nestogen Premium3 600 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg5_an_10872', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_10872' AND b."id" = 'zn_r7285'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_10872' AND y."productId" = 'zn_r7285') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7285' WHERE "productId" = 'an_10872' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_10872');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_10872' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_10872') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7285');
UPDATE "CartItem" SET "productId" = 'zn_r7285' WHERE "productId" = 'an_10872' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_10872');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7285' AND a."id" = 'an_10872' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_10872');
DELETE FROM "Product" WHERE "id" = 'an_10872' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_10872');

-- detail: Масло сливоч. Lactel 82%, 200 g → Lactel sariyog' 82,5% 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg5_bs_11755', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'bs_11755' AND b."id" = 'an_13110'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'bs_11755' AND y."productId" = 'an_13110') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'an_13110' WHERE "productId" = 'bs_11755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_bs_11755');
DELETE FROM "CartItem" c WHERE c."productId" = 'bs_11755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_bs_11755') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'an_13110');
UPDATE "CartItem" SET "productId" = 'an_13110' WHERE "productId" = 'bs_11755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_bs_11755');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'an_13110' AND a."id" = 'bs_11755' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_bs_11755');
DELETE FROM "Product" WHERE "id" = 'bs_11755' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_bs_11755');

-- detail: 7 Utra buterbrod uchun sariyog' 82,5% 200 g → 7 Утра, 82,5%, 200 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg5_an_13099', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_13099' AND b."id" = 'zn_r6682'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_13099' AND y."productId" = 'zn_r6682') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r6682' WHERE "productId" = 'an_13099' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_13099');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_13099' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_13099') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r6682');
UPDATE "CartItem" SET "productId" = 'zn_r6682' WHERE "productId" = 'an_13099' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_13099');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r6682' AND a."id" = 'an_13099' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_13099');
DELETE FROM "Product" WHERE "id" = 'an_13099' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_13099');

-- detail: Nutrilak 1 moslashtirilgan quruq sut aralashmasi 6 x 600 g → Nutrilak 1k 600 g
INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT 'mg5_an_11220', a."id", b."id", a."name", b."name", 'detail', row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = 'an_11220' AND b."id" = 'zn_r7383'
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = 'an_11220' AND y."productId" = 'zn_r7383') ON CONFLICT ("id") DO NOTHING;
UPDATE "Price" SET "productId" = 'zn_r7383' WHERE "productId" = 'an_11220' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_11220');
DELETE FROM "CartItem" c WHERE c."productId" = 'an_11220' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_11220') AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = 'zn_r7383');
UPDATE "CartItem" SET "productId" = 'zn_r7383' WHERE "productId" = 'an_11220' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_11220');
UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = 'zn_r7383' AND a."id" = 'an_11220' AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_11220');
DELETE FROM "Product" WHERE "id" = 'an_11220' AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = 'mg5_an_11220');

UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3391' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3391.webp'; -- Big Bon lapsha, salsa va tovuq ta'mli 95 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22460' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22460.webp'; -- Krut Frut olcha, anor, olma, nok va smorodina ta'mli marmela
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22458' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22458.webp'; -- Krut Frut marmelad, qulupnay, banan, shaftoli, apelsin va sm
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22457' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22457.webp'; -- Krut Frut kivi, shaftoli, limon va qora smorodina ta'mli mar
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20784' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20784.webp'; -- Yashkino quyultirilgan sutli 350 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20971' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20971.webp'; -- Elma oshxona salfetkalari 30x30 3 dona
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3910' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3910.webp'; -- Nivea Kumush himoya 200 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21285' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21285.webp'; -- Pops qulupnay 160 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13325' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13325.webp'; -- Borjomi, PET butilka 0,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10377' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10377.webp'; -- Mari Moloko Yoshkar-Ola quyultirilgan suti 1500 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22157' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22157.webp'; -- Mari Moloko Yoshkar-Ola quyultirilgan suti 1000 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22959' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22959.webp'; -- Family gazlangan suv 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3828' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3828.webp'; -- Clear Men shampuni assorti 180 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4438' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4438.webp'; -- Clear Men ActiveSport mentolli shampun 380 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_15626' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_15626.webp'; -- Musaffo kefir 1% 1000 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20563' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20563.webp'; -- Cavendish & Harvey mevali assorti 966 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22082' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22082.webp'; -- Cavendish & Harvey Drops 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22862' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22862.webp'; -- Sariyog'li asal 250 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16873' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16873.webp'; -- Jelibon Sour Patch tarvuzli 40 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16876' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16876.webp'; -- Jelibon Sour Patch Kids 80 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_14288' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14288.webp'; -- Hochland qo'ziqorinli 55% 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21075' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21075.webp'; -- Hochland qo'ziqorin va piyozli
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16628' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16628.webp'; -- Chocotella sutli, shisha banka 190 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_14304' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14304.webp'; -- Azov kungaboqar holvasi, paket 350 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_14303' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14303.webp'; -- Azov yeryong'oqli kungaboqar holvasi, paket 350 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16403' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16403.webp'; -- Oqqand, mayda
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10960' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10960.webp'; -- Oqqand, kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2466' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2466.webp'; -- Grizzly qirrali chips, shirin chili ta'mli 110 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22523' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22523.webp'; -- Jin Ramen achchiq bo'lmagan lapsha
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20417' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20417.webp'; -- Jin Ramen, Ottogi, Shin Ramen
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13065' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13065.webp'; -- Bruni kakaoli glazurli keks, metall paketda
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21740' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21740.webp'; -- Krember shakarli
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13055' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13055.webp'; -- Bruni mini, kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13076' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13076.webp'; -- Krember shakarli
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22316' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22316.webp'; -- Rossiyskiy Produkt quyultirilgan sut 950 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3549' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3549.webp'; -- Crystal xushbo'y limon ekstraktli tozalash kukuni 400 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3550' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3550.webp'; -- Crystal yashil olma ekstraktli tozalash kukuni 400 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22013' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22013.webp'; -- Gazzak tuzlangan kungaboqar pistasi 90 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20805' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20805.webp'; -- Yashkino Golland qaynatilgan quyultirilgan sut to'ldirmali v
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20809' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20809.webp'; -- Yashkino qaynatilgan quyultirilgan sutli vaflilar
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3899' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3899.webp'; -- Today Croissant assorti 6 dona
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13045' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13045.webp'; -- Ole marshmellouli glazurlangan pechenye 84 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13370' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13370.webp'; -- Ra-myon mol go'shti va kimchi ta'mli lapsha 120 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4446' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4446.webp'; -- Duru Gullayotgan bulut sovuni 4x150 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2913' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2913.webp'; -- Duru zaytunli sovun 4x150 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10159' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10159.webp'; -- Malyutka Gold 2 bolalar aralashmasi 300 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21064' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21064.webp'; -- Aroy-D Sweet Chilli sousi 250 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22411' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22411.webp'; -- Yeti Ava Gold limonadi, PET butilka 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22412' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22412.webp'; -- Yeti Ava anorli limonad, PET butilka 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21089' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21089.webp'; -- Azov klassik rohat-lukum, paket 300 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20114' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20114.webp'; -- Rahat barbaris va smorodina
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21088' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21088.webp'; -- Azov yeryong'oqli rohat-lukum, paket 300 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21983' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21983.webp'; -- Magnat Ice Cream Mix
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21278' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21278.webp'; -- Singapore-Samarqand New Classic uch qavatli qaymoq-vanil va 
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20559' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20559.webp'; -- Biscolata Mood o'rmon mevali pechenye 125 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2180' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2180.webp'; -- Lavazza Oro arabika 1 kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5506' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5506.webp'; -- Lipton malinali 1,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2971' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2971.webp'; -- Hochland qo'ziqorinli bo'laklangan 45% 150 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10108' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10108.webp'; -- Qaynatilgan quyultirilgan sut 800 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22438' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22438.webp'; -- Forsite shokolad-yong'oq ta'mli pechenye 220 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21053' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21053.webp'; -- Sardor kungaboqar pistasi 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22010' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22010.webp'; -- Gazzak tuzlangan kungaboqar pistasi 180 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_19548' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_19548.webp'; -- Bumble gubka
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22984' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22984.webp'; -- Ultra Clean gubka
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22591' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22591.webp'; -- Aprel qo'lda kir yuvish kukuni, paket 900 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22217' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22217.webp'; -- Maxeyev limon sharbatli Provansal mayonez 770 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21082' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21082.webp'; -- Azov yong'oqli rohat-lukum, qutida 160 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22977' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22977.webp'; -- Djinn tuzlangan 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13807' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13807.webp'; -- Djinn tuzsiz 250 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13806' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13806.webp'; -- Djinn tuzlangan 140 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13803' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13803.webp'; -- Djinn tuzsiz 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20958' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20958.webp'; -- Tic Tac apelsin va yalpiz miks drajesi
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3920' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3920.webp'; -- Flint suxarilar, buzoq go'shti ta'mli 100 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_12067' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_12067.webp'; -- Palmolive shampun-konditsioneri 450 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22288' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22288.webp'; -- Zamin bodringi 0,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22459' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22459.webp'; -- Yashkino Krut Frut qulupnay, uzum va qaymoq ta'mli marmelad 
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4055' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4055.webp'; -- Tuc Bake Rolls Tomate & Olive
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_19095' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_19095.webp'; -- Kotex Ultra Super 8 va Ultra Night 7 tungi prokladkalar
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20754' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20754.webp'; -- Oreo pechenyesi 4x176 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21112' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21112.webp'; -- Malyutka Gold 1/2/3/4 quruq aralashma 350 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r1297' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r1297.webp'; -- Perwoll 2970 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_15132' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_15132.webp'; -- Chortoq Suv kuchli gazlangan, PET butilka 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_14470' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14470.webp'; -- Musa chuchvara 300 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16540' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16540.webp'; -- Flint palov ta'mli grenki 100 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22248' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22248.webp'; -- Bars yog'dagi blanshirlangan tunets, temir banka 250 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2334' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2334.webp'; -- Grizzly qirrali chips 110 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4202' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4202.webp'; -- Grizzly chips, tom-yam ta'mli 45 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21078' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21078.webp'; -- Azov mayizli kungaboqar holvasi, paket 350 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_15028' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_15028.webp'; -- Zarqand Classic Cookies 530 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13339' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13339.webp'; -- Zarqand Cookies Berry 170 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_17518' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_17518.webp'; -- Zarqand 3610-1
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_18640' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_18640.webp'; -- Korona un, 1-nav 5 kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4439' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4439.webp'; -- Clear Men ko'mirli chuqur tozalovchi shampun 380 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20887' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20887.webp'; -- Zayka quyultirilgan sut 8,5% 500 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22478' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22478.webp'; -- Yashkino olchali 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13706' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13706.webp'; -- Yashkino yong'oqli vaflilar 250 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22159' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22159.webp'; -- Kinder arzon 90 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16865' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16865.webp'; -- Salom Raduga tovuqli sosiskalar
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_18271' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_18271.webp'; -- Za Rodinu tomat sousidagi butun Boltiq kilkasi 240 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3922' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3922.webp'; -- Flint suxarilar, grilda kolbasachalar ta'mli 60 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2423' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2423.webp'; -- 7 Days kruassan 105 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2384' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2384.webp'; -- Golden Drop kungaboqar yog'i 2 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2340' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2340.webp'; -- Rexona Active Protection+ Fresh stiki 50 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10354' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10354.webp'; -- Milter Iriska quyultirilgan sut 870 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10353' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10353.webp'; -- Milter Iriska quyultirilgan sut 490 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_15443' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_15443.webp'; -- Milter Iriska quyultirilgan sut 320 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3459' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3459.webp'; -- Milana suyuq sovun 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10833' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10833.webp'; -- Chortoq Suv kuchli gazlangan, PET butilka 1,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_18757' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_18757.webp'; -- Amerikancha popkorn 85 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21643' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21643.webp'; -- Krafers plombir vafli
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13810' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13810.webp'; -- Djinn tuzsiz Quyoshli yirik 100 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_19750' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_19750.webp'; -- Sanfor 3 tasi 1 da ko'p funksiyali tozalash vositasi 1000 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22711' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22711.webp'; -- M&M's, tunkada 112 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22712' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22712.webp'; -- M&M's, tunkada 330 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13082' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13082.webp'; -- Krember uzoq pishirilgan, dumaloq, PP pachka 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22557' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22557.webp'; -- Sof In kefir 1%
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20121' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20121.webp'; -- Ays shaftolili sovuq qora choy
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_15415' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_15415.webp'; -- Ays shaftolili sovuq qora choy
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_12078' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_12078.webp'; -- Prelest Bio oziqlantiruvchi va namlantiruvchi soch shampuni 
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_14312' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_14312.webp'; -- Vand Food seld 420 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22374' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22374.webp'; -- Vand Food seld 320 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_18985' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_18985.webp'; -- Amoy soyali, 1-nav
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4392' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4392.webp'; -- Impra Shri-Lanka choyi, qutida 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20769' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20769.webp'; -- Evian, shisha 0,33 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_10045' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_10045.webp'; -- Krember Ole, kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_15554' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_15554.webp'; -- Persil 1,5 kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_11051' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_11051.webp'; -- Hot Lunch 75 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_20388' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_20388.webp'; -- L'Oreal Elseve gialuron namlovchi
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_21703' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_21703.webp'; -- Beryozovaya Roshcha qo'lda yuvish
