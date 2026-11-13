-- "Alif арбуз 1 штук" and "5 сочный арбуз" are watermelon-flavoured chewing gum
-- (Alif and "5" brands), not watermelons. The Zelen import put them under fruit &
-- vegetables, gave them a watermelon photo and "tarvuz/watermelon" search words.
UPDATE "Product"
SET "category" = 'SHIRINLIK_GAZAK'::"ProductCategory",
    "imageUrl" = NULL,
    "isApproximate" = false,
    "searchExtra" = CASE "id"
      WHEN 'zl_20399' THEN 'алиф арбуз saqich сақич жвачка жевательная резинка chewing gum alif'
      WHEN 'zl_13759' THEN '5 сочный арбуз saqich сақич жвачка жевательная резинка chewing gum five'
    END,
    -- emptied keys are rebuilt from name + searchExtra on the next search
    "searchKey" = ''
WHERE "id" IN ('zl_20399', 'zl_13759');
