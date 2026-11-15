# Mahsulot rasmlari — ish holati (2026-11-15)

Ko'rib chiqish sahifasi (artifakt): https://claude.ai/artifact/R3eBpnpfjKWZJjAfTZBArX
(slug c2b9bb81-c106-464e-92f6-fbc37b72f34c). Hali hech narsa bazaga yozilmagan.

## Holat
- Sahifada 131 mahsulot (state.json -> on_page), 19 tasi "Topilmagan" (state.json -> not_found):
  mahalliy (Andalus, BEK, Sifad, Sifatli Tovuq, Elvan 30g) yoki nomi juda umumiy.
- Zelen'da rasmsiz, sotuvdagi brendli mahsulotlar: cand_all.json (476 ta). Birinchi 32 tasi qilindi (map1.json).
- Keyingi navbat: Nestle NAN, ichimliklar (Coca-Cola, Fanta, Pepsi boshqa hajmlari), Colgate, Fairy, Domestos va h.k.

## Qoidalar (foydalanuvchi talablari)
- Faqat mahsulotning o'zi: oq fon, o'rtada, ~83% joy, 400x400. Fonli/to'rtburchak rasm bo'lsa — chekkasidan kesib, chekkani silliqlash (cutout.py, rembg isnet-general-use).
- Ichilgan, reklama banneri, boshqa hajm/variant rasmini olmaslik; farq bo'lsa kartaga izoh yozish.
- Korzinka, Uzum va O'zbekiston onlayn do'konlaridan rasm olmaslik.
- Sifatli rasm topilmasa — oddiyini olib tozalash/sayqallash mumkin.
- Sahifani yangilashdan oldin doim eng oxirgi versiyani o'qish (kompyuterdagi sessiya ham shu sahifaga yozadi).

## Manbalar (shell orqali ishlaydi, Settings > Capabilities > All domains yoqilgan)
- magnit.tj — Rossiya brendlari uchun eng yaxshisi. ms.py: `ms("makfa")`; rasm `...-1024x1024.jpg`.
- zakaz.ua — Yevropa/Ukraina brendlari. zs.py: `zs("Colgate Total")`; rasm `s350x350` -> `s1350x1350`.
- og.py URL — sahifadan og:image olish (21vek.by, kifli.hu, sezamo.ro, nivea, protex va h.k.).

## Ish tartibi
1. cand_all.json dan brend bo'yicha nomlarni olish, magnit/zakaz ro'yxatini chiqarib QO'LDA moslash (avtomatik ball ishonchsiz).
2. Rasmlarni yuklab, kesib (oq fon bo'lsa trim, bo'lmasa cutout), kontakt varaqda ko'zdan kechirish.
3. edit.py: `add_to_section(h, 'cat-…', card(id,name,img,note,src))`, `move_from_nf`, `edit`, `finalize`.
4. publish_files bilan artifaktga, base_version = eng oxirgi versiya.
