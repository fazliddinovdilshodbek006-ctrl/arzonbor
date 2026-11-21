-- Zelen doesn't record deliveries in its till, so goods that are on the shelf
-- show 0 or even negative stock. A 0 therefore doesn't mean "sold out": every
-- Zelen price is shown as available, so these products keep their price, can
-- go in the cart and are compared between the two branches.
UPDATE "Price" SET "inStock" = true
WHERE "storeId" IN ('zelen', 'zelen-neoclassic') AND "amount" > 0 AND "inStock" = false;
