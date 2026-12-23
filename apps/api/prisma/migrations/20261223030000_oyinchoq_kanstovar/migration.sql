-- O'yinchoqlar va Kanstovarlar uchun alohida bo'limlar (David, 2026-12-23).
-- Faqat yangi qiymatlar qo'shiladi; mahsulotlar keyin alohida ko'chiriladi.
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'OYINCHOQLAR';
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'KANSTOVARLAR';
