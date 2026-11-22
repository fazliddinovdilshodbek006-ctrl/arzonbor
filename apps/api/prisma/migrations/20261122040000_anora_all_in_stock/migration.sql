-- Anora doesn't record goods received in its till, so the exported stock is 0
-- for most goods that are actually on the shelf (the owner confirmed). Show all
-- of Anora's priced products as in stock until it sends reliable stock.
UPDATE "Price" SET "inStock" = true WHERE "storeId" = 'anora' AND "inStock" = false;
