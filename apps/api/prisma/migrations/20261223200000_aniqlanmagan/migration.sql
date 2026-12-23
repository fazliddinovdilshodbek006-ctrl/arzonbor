-- Faqat admin ko'radigan "Aniqlanmagan" bo'limi (David, 2026-12-23: "faqat user ga ko'rinmasin").
-- Nomidan turi aniqlanmagan mahsulotlar shu yerda turadi; mahsulotlar keyin alohida ko'chiriladi.
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'ANIQLANMAGAN';
