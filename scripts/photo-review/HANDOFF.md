# Mahsulot rasmlari — ish holati (2026-11-15)

Ko'rib chiqish sahifasi (artifakt): https://claude.ai/artifact/R3eBpnpfjKWZJjAfTZBArX
(slug c2b9bb81-c106-464e-92f6-fbc37b72f34c). Hali hech narsa bazaga yozilmagan.

## Holat
- Sahifada 157 mahsulot (state.json -> on_page), 19 tasi "Topilmagan" (state.json -> not_found):
  mahalliy (Andalus, BEK, Sifad, Sifatli Tovuq, Elvan 30g) yoki nomi juda umumiy.
- Zelen'da rasmsiz, sotuvdagi brendli mahsulotlar: cand_all.json (476 ta). Birinchi 32 tasi qilindi (map1.json).
- 2-partiya (map2.json, 26 ta): NAN/Nestogen, Coca-Cola/Fanta/Sprite/Pepsi/Mirinda, Colgate, Fairy, Domestos.
- 2-partiyada qoldirilganlar (aniq hajm/variant topilmadi):
  - zakaz.ua ichimlik rasmlarida hajm yozuvi ustidan qo'shilgan ("330мл", "500мл") — OLINMAYDI:
    zl_20768 Cola Zero 0,33; zl_21937, zl_11357 Cola 0,5; zl_20548 Fanta 0,33; zl_20552 Fanta Exotic; zl_22089 Sprite 0,33; zl_11382 Sprite 0,5.
  - magnit.tj dagi "Coca-Cola Classic 1 л" rasmida aslida 1,25 L: zl_22067, zl_11380 qoldi.
  - Boshqa hajm yoki variant: NAN 2 400g, NAN 4 400g, NAN HA 1 400g, banka 0,25/0,45, shisha 0,25, Fanta Dyushes/Anor/Twist, Pepsi 2,25/0,26/Zero 0,5, Coffee mate 425g, Nesquik 200ml, Domestos oq sovun.
  - Nomi juda umumiy: Colgate 1+1, Colgate болалар учун, Colgate sensitive0750, Fairy 500 g, Kola/fantasprayt tara, Fanta duty.
- Keyingi navbat: cand_all.json dagi qolgan brendlar (Nestle va yuqoridagilardan tashqari).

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
