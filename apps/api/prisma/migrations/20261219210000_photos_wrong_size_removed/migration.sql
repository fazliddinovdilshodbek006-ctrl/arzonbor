-- Take off photos that show another pack size than the card (owner's rule: exact size or no photo).
-- Found by comparing every shipped photo with every other one: the same picture was on cards of
-- different sizes (e.g. the Oolong 8810 400 g bag on the 1 kg card). Where the pack shows which size
-- it is, only the wrong card loses it; where it can't be told, every size loses it until an exact photo
-- is found. Guarded on the current imageUrl, so a newer photo is never removed.

-- Malyutka Gold 2 quruq sut aralashmasi, 6 oylikdan 600 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_10899' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_10899.webp';
-- Milter quyultirilgan sut 8,5%, butilkada 500 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_11164' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_11164.webp';
-- Milter quyultirilgan sut, butilkada 900 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_11165' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_11165.webp';
-- A'SU VO! kokos va ananas ta'mli, PET butilkada 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_17356' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_17356.webp';
-- Cheers Nachos kolbaschalar ta'mli, chili 210 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_18579' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_18579.webp';
-- Sadi Tyan-Shanya tarxun ichimligi, shisha butilkada 0,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_19210' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_19210.webp';
-- Kidi kremli biskvit 30 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_19775' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_19775.webp';
-- Fuse Tea moychechak va mango ta'mli ko'k choy ichimligi, PET butilkada
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_19790' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_19790.webp';
-- Da Da L'eto nok va kivi, PET butilkada 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_21608' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_21608.webp';
-- Golden choy 110, 1000 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_22103' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22103.webp';
-- Muzy qulupnay va banan, PET butilkada 0,9 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_22253' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22253.webp';
-- Xrusteam patir, pishloq ta'mli 100 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_22339' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22339.webp';
-- Evita PET butilkada 0,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_22529' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_89f6e74938b143498e72.webp';
-- Old Spice 3 in 1, 1 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'an_23375' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_23375.webp';
-- Krember, қотирилган, сендвич маршмеллоу билан, ПЭ пакет 35 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_11304' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_11304.webp';
-- Шампиньоны маринованные Naturel Lite 430 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_11374' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_11374.webp';
-- Сельдь Поедим Рыбки филе в масле 500 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_11719' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_11719.webp';
-- Cubes sut ta'mli kakaoli vafli 125 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_11944' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_11944.webp';
-- Da Da, L’eto нок-киви пэт бутилка 0,5 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_12587' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_12587.webp';
-- Evita, пэт бутилка 0,33 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_12664' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_16cd92c41c5d4960b54e.webp';
-- Flavis анор алюминий банка 0,33 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_21051' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_21051.webp';
-- Krember 250 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'bs_21601' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/bs_21601.webp';
-- Biolayf 1,5 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_0b85095944474f5c84db' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_0b85095944474f5c84db.webp';
-- Rs Cola 1 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_13ff22b6b5234c819be9' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_13ff22b6b5234c819be9.webp';
-- Biolayf 1 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_39b30203ee954fd981e5' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_39b30203ee954fd981e5.webp';
-- Kidi keks 24 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_59c376c598a8487d9d18' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_59c376c598a8487d9d18.webp';
-- Tyan shan 1 l shisha
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_82802cd72c9946258256' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_82802cd72c9946258256.webp';
-- Oolong 8810 1 kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_8591bf46a3f7412c9cf0' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_8591bf46a3f7412c9cf0.webp';
-- Rs Cola 0,5 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_91b78db7ea904e8394f7' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_91b78db7ea904e8394f7.webp';
-- Biolayf 0,5 l
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_aa5fd30456f341d0afd9' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_aa5fd30456f341d0afd9.webp';
-- Nachos 130 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_f7b3dd185cf4495f8295' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5319.webp';
-- Xrustim patir 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'p_fdeec518911c4e5c8147' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/p_fdeec518911c4e5c8147.webp';
-- Chig'atoy, ёғлилиги 40% Прованс, Полимер бутилка 0,9 kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10401' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10401.webp';
-- Aroy-D Чили Сладкий для Курицы 350 ml Соус
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_10552' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_10552.webp';
-- Fuse Tea Ice Tea, манго ва мойчечак таъмли пэт бутилка 1,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_11362' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_11362.webp';
-- Pepsi, ПЭТ бутилка 1,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_11386' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_11386.webp';
-- Pepsi, ПЭТ бутилка 1,0 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_11387' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_11387.webp';
-- Old Spice epic legend 3in1 400 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_12093' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_12093.webp';
-- Шампунь Гель для душа Old Spice 400 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_12094' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_12094.webp';
-- Fairy, лимон ифори билан, ПЭТ бутылка 650 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_12189' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_12189.webp';
-- Bruni 190 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13063' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13063.webp';
-- Krember, Cubes 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_13092' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_13092.webp';
-- O'keyk, шоколадли 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_15631' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_15631.webp';
-- Flint grenki телятина с аджикой 180 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_16541' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_16541.webp';
-- Halley Qulupnay Karobka 280 g 10X
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_18818' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_18818.webp';
-- Golden Tea 110 400 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_19264' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_19264.webp';
-- Ermak қора тузланмаган, 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20127' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20127.webp';
-- Pepsi алюминий банка 0,33 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20773' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20773.webp';
-- Maselko zayka 340 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_20888' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_20888.webp';
-- Шампиньоны маринованные Naturel Lite 1000 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21119' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21119.webp';
-- Blanc Bleu табиий 0,25 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21648' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21648.webp';
-- Blanc Bleu Табиий 0,33 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21649' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21649.webp';
-- Pepsi алкоголсиз, алюмин банка 0,449 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21918' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_21918.webp';
-- Kopum poroshok karobka 420 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22104' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22104.webp';
-- Muzy Қулупнай-Банан пэт бутылка 0.45 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22183' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22183.webp';
-- Сельд Ванд фууд, 190 g тара
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22375' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22375.webp';
-- A'SU VO! кокос ва ананас таъмли пэт бутилка 0,5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22407' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22407.webp';
-- Мини Пирожное суфле "Okeyk" с шоколадной начинкой 30 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_22816' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zl_22816.webp';
-- Печенье Berry Зарканд 187 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r1274' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r1274.webp';
-- Gorilla Ultimate Halal KZ UZ алюминий банка 0,25 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r195' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r195.webp';
-- Grenki телятина аджикой 60 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2403' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2403.webp';
-- Fairy гель для мытя посуды 900 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2439' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2439.webp';
-- Flint, аччиқ помидор таъмли 60 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2768' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2768.webp';
-- М.С Clear Women С Протеинами шелка, шампунь 180 ml
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r2920' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r2920.webp';
-- Zarqand CHERRY глазированные сырцовые пряники 230 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3525' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3525.webp';
-- CHEERS зеленый лук 27 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r3702' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r3702.webp';
-- Gorilla, алюминий банка 0.33 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4007' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4007.webp';
-- Flint, аччиқ помидор таъмли 100 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4110' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4110.webp';
-- Cheers Sladki Peres Ot Shef 210 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4272' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4272.webp';
-- Картофельные чипсы "CHEERS" со вкусом "Зеленый лук" 210 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4273' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4273.webp';
-- Clear women мягкие и блестящие шампунь 380 ml sakura
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4442' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4442.webp';
-- Cheers сметана и зелень 27 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r4573' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r4573.webp';
-- Cheers Nachos соус сальса 27 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5312' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5312.webp';
-- Cheers Nachos колбаски чили 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5314' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5314.webp';
-- Картофельные чипсы "CHEERS" cо вкусом "Cметана и зелень" 70 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5331' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5331.webp';
-- Fuse Tea Ice Tea, манго ва ананас таъмли пэт бутилка 0.5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5473' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5473.webp';
-- Fuse Tea Ice Tea, Ананас Манго таъмли қора чой ичимлиги, ПЭТ бутилка 1
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5475' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5475.webp';
-- Малютка GOLD 2, 350 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5570' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5570.webp';
-- Flavis, нок 0.5 L
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r5778' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r5778.webp';
-- Ermak, қовурилган araxis 50 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r7058' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r7058.webp';
-- Печенье сэндвич МУУН Крембер, 200 g
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r7497' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r7497.webp';
-- Chig'atoy mayonez 0,5 kg
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r7786' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r7786.webp';
-- Aroy-D Чили Сладкий для Курицы 250 ml Соус
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zn_r7888' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/zn_r7888.webp';
