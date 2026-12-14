-- Yangi bo'limlar: "Maishiy kimyo" juda aralash edi (kosmetika, bolalar, uy buyumlari).
-- Faqat yangi qiymatlar qo'shiladi; mahsulotlar keyin alohida ko'chiriladi.
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'GIGIYENA';
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'BOLALAR';
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'UY_BUYUMLARI';
ALTER TYPE "ProductCategory" ADD VALUE IF NOT EXISTS 'HAYVONLAR';
