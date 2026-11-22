-- Bisyor, like Zelen, sells goods it never entered as received, so a 0 in its
-- till stock doesn't mean the shelf is empty: show every Bisyor price.
UPDATE "Price" SET "inStock" = true WHERE "storeId" = 'bisyor' AND "amount" > 0 AND "inStock" = false;
