-- Products that sat among drinks but are not drinks: soap, shampoo, air freshener,
-- thermoses, cooking oil, sauces, cocoa powder, yogurt, chewing gum and the like.
-- 146 products, found with the section rules in packages/shared (PRIORITY_RULES).
-- Only rows still in ICHIMLIK change, so a hand-made fix in admin is kept.

-- → GOSHT_KOLBASA: Барс Шпроты ж/б 160 g
UPDATE "Product" SET "category" = 'GOSHT_KOLBASA' WHERE "category" = 'ICHIMLIK' AND "id" IN ('zn_r5528');

-- → MAISHIY_KIMYO: Suv sepadigan o'yinchoq to'pponcha; Shohli suv idishi, kichik; Suv idishi, katta; Conviction Sport atir 100 ml; Senatus atir 100 ml; Doro atir 55 ml; Hayat, 2 таси 1 да қуруқ, зарарланган ва бўялган сочлар учун; Hayat, восточный закат Hayat пэт флакон 400 ml …
UPDATE "Product" SET "category" = 'MAISHIY_KIMYO' WHERE "category" = 'ICHIMLIK' AND "id" IN ('an_18550','an_17699','an_17700','an_15427','an_15425','an_19601','zn_r2393','zn_r2391','zn_r6272','an_18350','zn_r2390','zn_r118','an_18357','an_18356','an_18353','an_24204','an_23838','an_18631','an_17400','an_16866','an_16496','an_16368','an_16367','an_16366','an_16365','an_16364','an_22418','an_16095','an_21657','an_21514','an_21487','an_21437','an_21433','an_21432','an_21431','an_15424','an_15423','an_15421','an_15419','an_15417','an_15416','an_15414','an_15413','an_15412','an_20289','an_19257','an_14329','an_10713','an_10686','an_18352','an_18351','an_18051','an_17906','an_17561','an_17156','an_17155','an_17055','an_16878','an_16864','an_16863','an_16862','an_16861','an_16856','an_23369','an_16493','an_16379','an_22783','an_22388','an_16021','an_15415','an_19009','an_14422','an_14421','an_14374','an_13952','an_10699','an_10696','zn_r6273');

-- → SHIRINLIK_GAZAK: Жев. мармелад "Крут фрут" вишня кола; Krut frut мармелад со вкусом вишни,маракуйи,колы,лимонад,и ч; Akbari Pista; 7 Days мини Круассаны с кремом, какао,105 g/r; Roshen qahva ta'mli konfet; Мармелад Жевательный Кола 70 g; Рожок вафельный с какао и молочно-шоколадной; Alif, Watermelon таъмли сақич 2.7 g, металл қоғозли ўрам …
UPDATE "Product" SET "category" = 'SHIRINLIK_GAZAK' WHERE "category" = 'ICHIMLIK' AND "id" IN ('zl_22454','zn_r3635','zn_r7525','bs_11892','an_10124','zn_r3478','zn_r3869','zn_r2548','zn_r8075','zn_r978','zn_r1815','zn_r4328','zn_r4594','an_23389','an_21515','an_21292','an_21221','an_21220','an_20987','an_14177','an_14753','an_14435','an_23738','an_21959','an_19334','an_14303','an_11275','zn_r2521','zn_r8110');

-- → SUT_TUXUM: Золотой Голандец қуруқ крем ўрнини босувчи 400 g; Альпенланд, киви-крыжовник ананас 0,3% 95 g; Эрмигурт, ёввойи мевалар, олма, нок меваси 0,3% 95 g стак; Альпенланд, гилосли 0,3% 95 g; 8801814000703 сухие сливки Леди 500 g; Эрмигурт нектарин-апелсин, ананас 2,5% 95 g стак; Сливки сухие Даве, 150 g; Сухие сливки ЛЕДИ 500 g - Каури Товары …
UPDATE "Product" SET "category" = 'SUT_TUXUM' WHERE "category" = 'ICHIMLIK' AND "id" IN ('zl_21142','zn_r4811','zn_r4810','zn_r4809','zl_10456','zn_r534','zl_21144','zn_r7900','an_21132','an_12872','an_12869','an_20679','zn_r3868');

-- → YORMA_DON: Aprel kakao; Slaboda масло 5 L; Olye kakao 200 g; Aprel kakao 100 g; Krasnie oktyabr kakao 90 g; Какао порошок классик 80 g; Dlya zavt maslo bravo 500 g; Какао порошок Kent, 25 g …
UPDATE "Product" SET "category" = 'YORMA_DON' WHERE "category" = 'ICHIMLIK' AND "id" IN ('zl_21136','zn_r4760','bs_21469','bs_12038','bs_12040','bs_13952','zn_r996','zl_20534','zn_r7041','zn_r3681','an_18362','an_16628','an_15716','an_19646','an_19645','an_23211','an_16115','an_21913','an_21841','an_21840','an_14430','an_10854','an_10852','an_10849','zn_r495');
