-- Weighed goods (kg/litr) can be added in half steps: 0.5, 1.5, 3.5 ...
ALTER TABLE "CartItem" ALTER COLUMN "quantity" SET DATA TYPE DOUBLE PRECISION;

-- Store phone for the store card's call button; filled in from the admin panel.
ALTER TABLE "Store" ADD COLUMN "phone" TEXT;
