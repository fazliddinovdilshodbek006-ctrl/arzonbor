-- Stores' till stock is unreliable (goods sold without being entered as
-- received show 0 or negative stock), so it no longer hides a price:
-- every imported price counts as available.
UPDATE "Price" SET "inStock" = true WHERE "inStock" = false AND "storeId" IN ('zelen', 'zelen-neoclassic', 'bisyor');
