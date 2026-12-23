-- Xrus Team "Patir" cheese-flavour 100 g: show its own cheese pack photo
-- (owner-approved, size text "100 g"). Only changes the card while it still
-- shows the previous photo.
UPDATE "Product" SET "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22339_v3.webp' WHERE "id" = 'an_22339' AND "imageUrl" = 'https://arzonbor-miniapp.vercel.app/products/an_22339_v2.webp';
