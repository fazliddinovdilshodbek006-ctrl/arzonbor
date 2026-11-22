-- Products of the Neoclassic branch the store didn't name clearly:
--  * a section and type found on the internet (Mix Fix = Krüger cocoa drink, Miskets = Turkish snack,
--    Eco Tab = cleaner) or from the same brand in the first store (Tatawa = cookies, Panki = pancakes);
--  * type words copied from a first-store product with nearly the same name (Campina, Flavis, Lactel …).

UPDATE "Product" SET "category" = 'ICHIMLIK'::"ProductCategory", "searchExtra" = trim("searchExtra" || ' ' || 'kakao какао какао cocoa drink'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r5562';
UPDATE "Product" SET "category" = 'SHIRINLIK_GAZAK'::"ProductCategory", "searchExtra" = trim("searchExtra" || ' ' || 'gazak газак снеки snacks no''xat'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4902';
UPDATE "Product" SET "category" = 'MAISHIY_KIMYO'::"ProductCategory", "searchExtra" = trim("searchExtra" || ' ' || 'tozalash vositasi тозалаш воситаси чистящее средство cleaner'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r28';
UPDATE "Product" SET "category" = 'SHIRINLIK_GAZAK'::"ProductCategory", "searchExtra" = trim("searchExtra" || ' ' || 'pechenye печенье печенье cookies'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r8172';
UPDATE "Product" SET "category" = 'SHIRINLIK_GAZAK'::"ProductCategory", "searchExtra" = trim("searchExtra" || ' ' || 'tort va pishiriq торт ва пишириқ выпечка pastry'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r5308';

UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r235';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r236';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'bolalar болалар baby детское'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r389';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'sharbat шарбат сок juice'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r535';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r1222';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r1514';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'qahva қаҳва кофе coffee kofe'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r1803';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yuvish vositasi ювиш воситаси средство для soap'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r2763';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shampun шампунь shampoo krem va крем ва cream'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r2787';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'konfet конфет конфеты sweets'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r2792';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'pechenye печенье'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r2844';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'suv сув вода water'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r2963';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'muzli музли холодный чай iced tea ice gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r3175';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shampun шампунь shampoo'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r3221';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'tozalash vositasi тозалаш воситаси чистящее средство cleaner'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r3456';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shampun шампунь shampoo'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r3757';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'suv сув вода water'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r3999';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'sharbat шарбат сок juice'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4297';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'suv сув вода water'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4380';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'специи spices ziravor'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4524';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shampun шампунь shampoo'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4557';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'wafers'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4657';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4705';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт qaymoq қаймоқ сливки cream'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4789';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт qaymoq қаймоқ сливки cream'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4793';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт qaymoq қаймоқ сливки cream'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4798';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт qaymoq қаймоқ сливки cream'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4812';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4813';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4817';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'yogurt йогурт'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r4827';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'sut kokteyli сут коктейли молочный коктейль milkshake kokteyl milk'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r6699';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'wafers'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r6745';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'popkorn va попкорн ва popcorn'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r6937';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'tort va торт ва pastry'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7087';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shokolad шоколад chocolate'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7329';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'vafli вафли wafers'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7468';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shampun шампунь shampoo'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7539';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'shampoo'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7568';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'gazli ichimlik газли ичимлик газировка soda'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7835';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'sharbat шарбат сок juice'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7869';
UPDATE "Product" SET "searchExtra" = trim("searchExtra" || ' ' || 'sous соус sauce'), "searchKey" = '', "namesVersion" = 0 WHERE "id" = 'zn_r7927';
