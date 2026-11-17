-- 14-noyabrdagi tuzatishlar eski (allaqachon ishlagan) migratsiya fayliga yozilgan, shuning uchun bazaga tushmagan. Shu yerda qayta beriladi.

-- "Mandarin uni" is a mandarin-flavoured powder (like milk powder), not mandarins:
-- spices & flavourings live in grains & staples. Drop the mandarin photo and the
-- citrus/orange/lemon search words.
UPDATE "Product"
SET "category" = 'YORMA_DON'::"ProductCategory",
    "imageUrl" = NULL,
    "isApproximate" = false,
    "searchExtra" = 'мандарин уни ziravorlar зираворлар специи spices tam beruvchi таъм берувчи ароматизатор flavouring kukun кукун',
    "searchKey" = ''
WHERE "id" = 'zl_13001';

-- "5 Yulduz" is not an apple: drop the apple photo.
UPDATE "Product" SET "imageUrl" = NULL WHERE "id" = 'zl_21688';

-- "Millter" 1/2/3/5 L is sunflower oil ("тозаланган дезодарированное секин
-- музлатилган олий нав" = refined, deodorised, winterised, top grade; priced
-- ~24 000 so'm a litre), not drinking water. Move to grains & staples with the
-- same search words other vegetable oils have.
UPDATE "Product"
SET "category" = 'YORMA_DON'::"ProductCategory",
    "searchExtra" = 'миллтер o''simlik yog''i ўсимлик ёғи растительное масло подсолнечное vegetable oil sunflower kungaboqar yog yog'' ёғ millter',
    "searchKey" = ''
WHERE "id" IN ('zl_21703', 'zl_21704', 'zl_21942', 'zl_22036');

-- "Gorox" is dried peas, not a spice: same category, legume search words instead of spice ones.
UPDATE "Product"
SET "searchExtra" = 'горох dukkaklilar дуккаклилар бобовые legumes peas no''xat noxat gorox garox',
    "searchKey" = ''
WHERE "id" IN ('zl_14859', 'zl_22682');
