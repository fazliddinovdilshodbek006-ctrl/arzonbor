# Mahsulot rasmlari — ish holati (2026-11-15)

Ko'rib chiqish sahifasi (artifakt): https://claude.ai/artifact/R3eBpnpfjKWZJjAfTZBArX
(slug c2b9bb81-c106-464e-92f6-fbc37b72f34c). Hali hech narsa bazaga yozilmagan.

## Holat
- Sahifada 334 mahsulot (state.json -> on_page), 8 tasi "Topilmagan" (state.json -> not_found):
  mahalliy (Andalus, BEK, Sifad, Sifatli Tovuq), Milka Yogurt 1.5%, President My cheese, Maggi mol go'shtli bulyon 70 g, Palmolive Men limon shampun 450 ml.
- Zelen'da rasmsiz, sotuvdagi brendli mahsulotlar: cand_all.json (476 ta). Birinchi 32 tasi qilindi (map1.json).
- 2-partiya (map2.json, 26 ta): NAN/Nestogen, Coca-Cola/Fanta/Sprite/Pepsi/Mirinda, Colgate, Fairy, Domestos.
- 3-partiya (map3.json, 83 ta): 2-partiyada qoldirilganlar yaqin rasm + tahrir bilan qaytarildi; 11 ta "Topilmagan" topildi;
  Jacobs, Nescafe, Snickers, Kinder, Raffaello.
- Hali qilinmagan (yaqin rasm ham yo'q): Fanta Dyushes (3 ta), Fanta Anor 0,45, Fanta fruit twist, Fanta white peach,
  Sprite Mojito banka, Cola alyumin butilka 0,3, Pepsi shisha 0,25, Mirinda «300 g», Kola/fantasprayt tara, Fanta duty,
  Colgate 1+1, Domestos oq sovun, Nestle olma-qulupnay pyure, Kit-Kat Festive, Nestle bo'tqa «1 karobka», Shagayka,
  Jacobs Barista/Iced latte/Dubai/Milka/yong'oq 3v1/Karamel/Gold 18 g, Nescafe Gold 70/Roastery/RAF/2 g stiklar, Snickers turlari, Kinder turlari, Raffaello 500 g.
- Keyingi navbat: cand_all.json dagi qolgan brendlar (Nestle va yuqoridagilardan tashqari).

## Tasdiqlash (2026-11-15)
- Sahifada har kartada «✓ Tasdiqlash» / «↺ Qayta ishlash» (+izoh) tugmalari bor (review_ui.html, edit.inject_review_ui).
  Belgilar artifakt db sida: kolleksiya `reviews`, hujjat id = zl_id, {s:'ok'|'redo'|'wait', n:izoh, t:vaqt}.
  O'qish: db_list(slug, 'reviews'). Sahifani qayta yig'ganda inject_review_ui(h) ni chaqirishni unutmang.
- Foydalanuvchi bo'lib-bo'lib tasdiqlaydi. Tasdiqlangan kartani o'zgartirsangiz — uning reviews hujjatini o'chiring
  (qayta ko'rib chiqishga qaytadi) va foydalanuvchiga ayting. «redo» izohlarini birinchi navbatda tuzating.
- 4-partiya: 240 karta nom-rasm bo'yicha qayta ko'rildi, 17 tasi tuzatildi (ikkita quti, reklama bannerlari,
  noto'g'ri variant/og'irlik); +23 yangi (map4.json): Oreo, M&M's, Nutella, Twix, Bounty, Huggies, Garnier, Lay's, Lipton.
- Hali qolgan muammo: Milka XL Cookies (yonida pechenye), Camay (xira 3 talik), Rollton «lagman» (boshqa lapsha rasmi).

- 5-partiya: foydalanuvchi 246 tasini tasdiqladi (approved_2026-11-15.json). Tasdiqlanmagan 4 ta tuzatildi:
  Cola 0,5 L (2 L rasmidan «0,5 L»), Sprite 0,5 L (1 L rasmidan), Barilla Lasagne (tiniq rasm). +62 yangi (map5.json).
- Foydalanuvchi talabi: «bittada tasdiqlansin» — faqat toza, aniq variant, to'g'ri hajm; magnit «magnit» suv belgisi bor
  rasmlarni (Rollton ba'zilari) OLMASLIK; qadoq yonidagi pechenye/konfet/fon bezaklarini olmaslik yoki kesish.
- relabel(..., xscale='fit') — siqilgan shriftli yozuvlar uchun (Barilla «500g», Monster «500ml»).
- Qolgan nomzodlar (~250): ko'pi nomi umumiy yoki mahalliy; aniq rasm topilmaganlar ro'yxati keyingi partiya uchun.

- FOYDALANUVCHI TALABI (12:28): Zelen'da ~4000 mahsulot, hali 10% ham qo'shilmagan. Nomidan brend va ko'rinishi aniq bo'lsa —
  shu brendning boshqa hajmdagi HAQIQIY rasmini olib, hajm/gramm yozuvini relabel bilan o'zgartirish (noldan chizmaslik).
  Navbatdagi ichimliklar: Lipton 0,33 banka (4951 — DIQQAT: «0,25л» yozuvi qizil belgida, oq yaltirash emas; avval joyini ko'zda aniqlang), Rich 0,2 L (1 L qadoqdan), Fanta/Pepsi/Sprite qolgan hajmlari,
  Fuse Tea, Red Bull shisha. Keyin cand_all dan tashqari Zelen katalogidagi boshqa mahsulotlarni ham qamrab olish kerak.

## Qoidalar (foydalanuvchi talablari)
- (2026-11-15 yangilandi) Juda qattiq bo'lmaslik: aniq rasm bo'lmasa — eng yaqin rasmni olib, yorliqdagi hajm/og'irlikni
  relabel.py bilan to'g'rilash va kichik hajmni kichikroq joylash (fill: 2 L/1,5 L 0.83-0.86, 1 L 0.74, 0,5 L 0.64, 0,25 L 0.58-0.68).
  Kartaga "Rasm tahrirlangan: ..." deb yozish. Skip qilmaslik, yo'l topish.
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
3. relabel.py: `relabel(src,dst,box,text,mode='light'|'dark',cap=..,fill=..)` — yozuvni o'chirib yangisini yozadi;
   textbox.py: yozuv chegarasini rang bo'yicha topadi. Faqat raqamni almashtirish eng toza (800г -> 400г).
4. edit.py: `add_to_section(h, 'cat-…', card(id,name,img,note,src))`, `move_from_nf`, `edit`, `finalize`.
5. publish_files bilan artifaktga, base_version = eng oxirgi versiya.

## Botga yuklash (2026-11-15 23:40)
- 1045 tasdiqlangan rasm `feat/zelen-approved-photos` branchida (PR #13 -> feat/telegram-bot):
  `apps/miniapp/public/products/zl_*.webp` + migratsiya `20261115200000_zelen_approved_photos` (id bo'yicha).
- Chiqarib tashlangan: zl_11324 (Montella limon-yalpiz, noto'g'ri rasm), zl_22924 (Bomazza, boshqa brend rasmi).
- Keyingi tasdiqlar uchun: yangi migratsiya + yangi rasmlar, mavjudlarini qayta yozmaslik.
- 2026-11-16: PR #13 birlashtirildi (1045). PR #14: ommabop 10 ta + 471 shirinlik/gazak (feat/photos-featured-sweets).
  Ommabopda rasmsiz qolgan: zl_22333 Raduga qatiq, zl_21706 Marvi 1 L, zl_19057 Farg'ona un (o'z rasmi topilmadi).
  SHIRINLIK_GAZAK dan ~480 ta hali rasmsiz (qidiruvda mos rasm chiqmadi). Ish fayllari: /home/claude/work/k2* (ks/ sheetlar).

## Ichimliklar (2026-11-16 kechqurun)
- 315 ta rasmsiz ICHIMLIK dan 52 tasiga rasm topildi -> sahifada `chata.js` oxiriga qo'shilgan (versiya 1794844404-cf1c), tasdiq kutilmoqda.
  Rasmlar va ro'yxat: `ich_2026-11-16/` (cards.json, <zl_id>.webp). Botga PR — tasdiqdan keyin, faqat "ok" bo'lganlar.
- Qolgan 263 tasi ro'yxatlarda: noma_lum.md (30), topilmadi.md (233). zl_11324 (Montella limon-yalpiz) ham topilmadi.md da.
- Qayta ishlashdagi 4 ta (zl_11324, zl_13001, zl_16634, zl_21488) fixa2.js R ro'yxati orqali sahifadan olingan; hammasi ro'yxatlarda.
- Yangi yordamchilar: sheet3.py (3 nomzodli varaq), zoom.py, proc.py (kesish), trim.py (oq fonli rasm uchun rembg siz kesish — tor stik/banka buzilganda).
  ybatch.py: NDL/NK muhit o'zgaruvchilari (yuklanadigan/saqlanadigan nomzodlar soni).

## Ichimliklar 2-qidiruv (2026-11-17)
- Foydalanuvchi: "233 ta topilmasligi mumkin emas" — har mahsulotga 2 xil so'rov (ruscha tarjima + asl nom), 20 tagacha nomzod (q3.py),
  keyin brend bo'yicha 3-qidiruv (q4.json). +41 karta `chata.js` oxiriga (versiya 1794892949-1e32). Ro'yxatlardan olib tashlandi.
- Rad etilgan sabablar: Supl.biz suv belgisi (Flavis), hajm tasdiqlanmagan (Borjomi shisha, Tropic 1 L, Viko 0,2 vs 0,25, Gorilla 0,25),
  boshqa ta'm (Arktea, B Fresh, Chortoq ta'mli suvlar).
- Botga yetib bormagan tuzatishlar: PR #33 (fix/missed-photo-fixes) — Golen, Uzbgim guruch, +6 rasm, Millter/Mandarin uni kategoriyalari.
  SABAB: PR merge bo'lgandan keyin o'sha branchga qo'shilgan commitlar. Endi har tuzatishdan keyin `feat/telegram-bot` ga tushganini tekshirish kerak.
- 3-qism (2026-11-17 10:30): foydalanuvchi "yaqin rasmlarni moslab qo'y, strict bo'lma" dedi. +23 karta (versiya 1794893396-819f):
  hajm yozuvi relabel (Dovcha 0,33, Plus 18+ 0,25, Viko 0,25), Flavis Supl.biz suv belgisi inpaint bilan o'chirildi, yon belgilar kesildi,
  boshqa hajmdagi rasm kichikroq fill bilan. Ichimliklar kategoriyasi shu bilan YOPILDI (foydalanuvchi qarori). Rich mango (zl_11221) — faqat apelsin rasmi bor, qo'yilmadi.

## Sut-tuxum (2026-11-17)
- 224 tadan 97 karta (versiya 1794894708-a9e7). Qolganlari noma_lum.md / topilmadi.md "Sut-tuxum" bo'limida.

## Go'sht-kolbasa (2026-11-17)
- 121 tadan 38 karta (versiya 1794895550-21ef). Qolganlari ro'yxatlarda.

## Sut-tuxum + Go'sht 2-qidiruv (2026-11-17 11:25)
- +83 karta (versiya 1794896781-ff4b): brendsiz mahsulotlarga oddiy rasm, Rash Milk smetana rasmi minim.uz (dizayn agentligi) renderlaridan rang bo'yicha kesildi.
- Foydalanuvchi: U AYTMAGUNCHA PR OCHILMAYDI (PR #33 ham kutmoqda).

## 2026-11-17 kunduzi: PR #34 + qayta ishlash
- PR #34 (feat/photos-drinks-dairy-meat -> feat/telegram-bot): 272 ta tasdiqlangan rasm. Merge'dan OLDIN: sahifada yangi "ok" bo'lgan
  tuzatilgan kartalarni (fix_2026-11-17/fixstate.json -> fixed) shu PR'ga qo'shish (rasm + yangi UPDATE qatorlari). "redo"ga qaytganlarini QO'SHMASLIK.
- Sahifa ommaviy (public) — db_write ishlamaydi. Shuning uchun tuzatilganlarni "Kutilmoqda"ga o'tkazish: fixa2.js boshida
  window.RV_FIXED = {id: vaqt}; index.html dagi review-ui snapshot kodi redo hujjati vaqti RV_FIXED dan oldin bo'lsa uni 'wait' deb ko'rsatadi.
- 34 ta tuzatildi (hajm/foiz yozuvi relabel: Lactel 2%, Легкое утро 3,2%, Нежный 5%, Sof In kefir 3,2%, Rash Milk 380g, President chechil 400 g; boshqalari aynan o'z rasmi).
- 30 tasi sahifadan olindi (fixa2 R ro'yxati) va topilmadi.md "Qayta ishlashdan (2026-11-17)" bo'limiga yozildi.
- QOIDA (foydalanuvchi): brendli mahsulotga boshqa brend yoki brendsiz umumiy rasm QO'YILMAYDI; brendsiz "domashniy" mahsulotga mumkin.
  Hajm/foiz farq qilsa — rasmdagi yozuvni tahrirlash shart. Bir umumiy rasmni ko'p mahsulotga ishlatmaslik.

## Non + meva-sabzavot (2026-11-17 kechqurun)
- +38 karta (versiya 1794926672-37da). Brendli nonlar (Anzur, Benazir, YJF, Royal Bread, Aydin, Ixlosmand...) — umumiy rasm qo'yilmadi, ro'yxatda.

## 2026-11-20
- +186 karta (versiya 1795151894-e887): Maishiy 58, Yorma-don 79, Shirinlik 49. Tasdiqlangan 32 tuzatish hali PR'da emas (foydalanuvchi aytganda PR).

## 2026-11-22: Zelen Neoclassic (zn_*, 5220 ta yangi)
- q13.py: barcha zn uchun qidiruv, O'zbek onlayn do'konlari (.uz, Yandex Eda, Wolt) chiqarib tashlangan (yimg_strict.py).
- top1.py -> varaqlar, proct.py -> kesish, finchunk.py. Kartalar chata3.js oxiriga (chata.js 11MB bo'lib ketgan).
- 1-partiya: 134 karta (versiya 1795365539-275c).
- OCHIQ SAVOL: avvalgi ~94 rasm O'zbek do'konlaridan (audit_shop.json, work papkasida) — foydalanuvchi javobi kutilmoqda.
- 2-partiya: +73 (versiya 1795406136-c754). Qidiruv q13b.json (zn ro'yxatining 2000+ qismi), natija q13b_res.json.
- 3-partiya: +38 (versiya 1795407783-b6b8). Jami Neoclassic sahifada: 245.
- 4-partiya: +79 (versiya 1795409480-1aef). Neoclassic qidiruvi tugadi; sahifada jami 324 karta (zn_2026-11-22/cards.json). PR hali ochilmagan — foydalanuvchi tasdig'i va O'zbek do'konlari savoliga javob kutilmoqda.

## 2026-11-23: Holat paneli + qayta ishlash + yangi partiya
- Sahifaga «Rasm qo'yish holati» paneli (chatb.js oxirida: stats/build.py -> data.js + stats/panel.js). Ma'lumot botdagi bazadan:
  migratsiyalar lokal Postgres'ga (/tmp/pg, port 5499) qo'llanib olinadi. Panel sahifadagi kartalar holatini (rv-is-ok/redo) o'zi o'qiydi.
  Ro'yxat kodlari: m=topildi-mos emas, t=topilmadi, n=noma'lum, q=qidirilmagan, x=pishiriq. zn uchun m/t q13*_res dan avtomatik.
- Qayta ishlash (22 ta): 16 tuzatildi (fix_2026-11-23/, fixa2.js oxiridagi 2-IIFE: M/R/N/MV, RV_FIXED), 6 tasi ro'yxatga.
  zn_r1852 Roshen Baton katalogi NON -> SHIRINLIK_GAZAK bo'lishi kerak (PR'da category UPDATE qo'shish).
- Yangi kartalar chata4.js oxirida: zk_2026-11-23 (61, zakaz.ua aniq variant), rl_2026-11-23 (8, 4 tasi yozuv tahriri), zn_2026-11-23 (52, q13c qidiruvi).
  zakaz.ua: zrun.py (nom bo'yicha qidiruv, sarlavha bilan matn orqali moslash) — katta brendlar uchun eng samarali yo'l.

## 2026-11-23 kechqurun: katalog aniqligi + Zelen asosiy
- Foydalanuvchi: avval Zelen asosiy do'konini 100% ga yaqinlashtirish, boshqa do'konga o'tmaslik; kategoriyalar aniq bo'lsin.
- category_fixes.json: 15 ta noto'g'ri katalog (Maggi bulyon ICHIMLIK->YORMA_DON, bananli yogurtlar ICHIMLIK->SUT_TUXUM,
  Agusha sok ->ICHIMLIK, Chechil Jec ->SUT_TUXUM, lavash xamir ->NON, Musa lagman ->YORMA_DON, kartoshka fri ->MEVA_SABZAVOT,
  quruq qaymoq ->ICHIMLIK, Roshen Baton zn_r1852 ->SHIRINLIK). PR'da UPDATE ... WHERE id AND category=eski. Sahifada chata4.js oxiridagi MV skript ko'chiradi.
- zl_2026-11-23: +19 (brendsiz tarozi mahsulotlari: kunjut, zira, murch, zaytun x2, xalapeno, sut, tvorog x2, sushka, podushechka,
  mayizli suxari, bulochka x2, mandarin uni (ziravor!); Nutrilak x3 (magnit.tj), Biscoff 200 g).
- Zelen asosiyda qolgan ~1160 tasining asosiy qismi mahalliy brendlar (Rash Milk, Sadaf, Raduga, Sherbuloq, Salom, Lazzat...) va
  noma'lum nomlar (284). Mahalliy brendlarning rasmi faqat O'zbek saytlarida — foydalanuvchi javobi kerak.
- msz.py: magnit.tj + zakaz.ua dan nom bo'yicha qidiruv (msz_res.json). qs2.py: .uz domenlarini faqat ALLOW dagi brend nomi bo'lsa o'tkazadi.

## 2026-11-23 15:45 — foydalanuvchi qarori: O'zbek do'konlari (Korzinka/Uzumdan tashqari) va brend saytlari RUXSAT
- q14.py + yimg3.py: faqat korzinka/uzum va pinterest/insta/fb/tiktok bloklangan. Zelen asosiydagi 1161 ta rasmsiz qayta qidirildi (q14_res.json).
- Natija: 386 ta varaqda ko'rildi, faqat ~20 tasi aniq mos (zl_2026-11-23b). Qidiruv natijalari asosan bannerlar, boshqa brend, boshqa ta'm.
- Keyingi samarali yo'l: brend saytlarini to'g'ridan-to'g'ri o'qish (zarqand.uz, gugu.uz, milter.uz, krember.uz, exclusivetea.uz, ermak.uz)
  va do'kon kataloglari (cdn.bigmart.uz, smart-market, barakamarket, tegen, dostavo4ka, yukber) — sayt ichidagi qidiruv orqali.

## 2026-11-23 kech: Neoclassic g0–g7 va PR'lar — YANGI CHATGA O'TISH UCHUN
Holat:
- Sahifa: https://claude.ai/artifact/R3eBpnpfjKWZJjAfTZBArX (slug c2b9bb81-c106-464e-92f6-fbc37b72f34c, public:
  publish_files'da shared_live="public", artifact_title "ArzonBor — 363 mahsulot rasm ko'rib chiqish"; oxirgi versiya 1795441284-c0f1).
  Sahifa 512 fayl chegarasida — YANGI FAYL QO'SHIB BO'LMAYDI, kartalarni mavjud JS fayllar oxiriga qo'shish kerak.
  chata4.js ~9.9MB (to'la). Yangi kartalar chata2.js oxiriga: joriy nusxasi state/chata2_current.js. Keyin chata5.js.
- Bot: PR #64 xato bilan eski feat/telegram-bot ga merge qilindi; #65 orqali main ga ko'chirildi va foydalanuvchi merge qildi.
  QOIDA: PR faqat base=main. O'zim merge qilmayman. Vercel tekshiruvi qizil bo'lsa — sababini topib, foydalanuvchiga aytaman.
- Tasdiq kutayotgan (botda yo'q) kartalar: zn_2026-11-23c (95 ta, chata2.js oxirida). category_fixes.json da #64 dan keyin
  qo'shilganlar: zn_r4016 (->MAISHIY_KIMYO), zn_r5411 Orzu osh tuzi 3kg (->YORMA_DON). Keyingi PR'ga kiritish.
- Javobsiz savol: turkcha/ruscha/ukraincha yozuvli rasm (mahsulot o'sha bo'lsa) qoldirilsinmi?

Neoclassic usuli (foydalanuvchiga yoqqan, ~250 ta/partiya):
1. Lokal baza: Postgres 16 /tmp/pg port 5499 db ab (user pg). Bo'sh bazaga bot reposining main dagi
   apps/api/prisma/migrations/*/migration.sql larini ketma-ket psql -f bilan qo'llash kifoya (mkcards.py va stats shu bazani o'qiydi).
2. state/q15.json — Neoclassic'dagi 4803 ta rasmsiz mahsulot (Zelen asosiyda yo'qlari). state/q15_res.json — 3452 tasi qidirilgan.
   Davomi: cd work; python3 q15.py q15.json q15_res.json (nohup, fon) — to'xtagan joyidan davom etadi. q15.py work papkasidan yimg3 import qiladi.
3. python3 sheetg.py A B t2/gN -> varaqlar (har mahsulotga 3 nomzod) + t2/gN_items.json.
   Ko'rib chiqilgan: 0–3202 (g0–g7). Keyingisi 3202 dan.
4. Tanlov "i:j[:x0,y0,x1,y1]" -> t2/gN_pick.txt; python3 procr.py t2/gN_items.json t2/gN_pick.txt outX; python3 showout.py outX q15.json -> /tmp/outX_*.jpg.
5. python3 mkcards.py outX <papka> "rad,indekslar" -> kartalar + webp; kategoriyani tekshirish (category_fixes.json ga qo'shish, mkcards qayta).
6. Yangi id'larni ajratib mkjs.py bilan JS -> chata2 oxiriga qo'shib publish_files (patch).
Tanlash qoidalari: ta'm/hajm/og'irlik/yog' foizi nomga mos; boshqa brend yoki multfilm/odam rasmi — rad; bitta rasm turli mahsulotga — yo'q;
Korzinka/Uzum — yo'q; banner/reklamadan kesish mumkin.

## 2026-11-27: Neoclassic q15 tugadi + Zelen asosiy + redo
- Sahifa versiyasi 1795787788-9825. Hammasi chata2.js oxirida (state/chata2_current.js, ~9.8MB — endi TO'LA; keyingi kartalar chata5.js oxiriga).
- zn_2026-11-27: +284 karta (q15 qidiruvi 4803/4803 tugadi; ko'rib chiqilgan: g8, g9, g10 va hits=0 bo'lganlar h0 0–524). Tanlovlar picks_2026-11-27/.
- zl_2026-11-27: Zelen asosiy — state/zq.json (969 rasmsiz) qayta qidirildi (zq_res.json), 493 tasida nomzod bor, faqat 5 tasi aniq mos.
  Qolganlari mahalliy brendlar (Rash Milk, Sadaf, Sherin, Zarqand...) — internetda rasmi yo'q, do'kondan olish kerak.
- category_fixes.json: +18 (shampun/deo/idish yuvish ICHIMLIK dan -> MAISHIY_KIMYO, shokolad -> SHIRINLIK_GAZAK, shvabra/obruch -> MAISHIY_KIMYO,
  puding -> SUT_TUXUM, uzum -> MEVA_SABZAVOT, konserva/tuzlama -> YORMA_DON). Kartalar to'g'ri bo'limga qo'yilgan; PR'da UPDATE kerak.
- Redo: 48 tadan 44 tasi avval hal qilingan (R ro'yxati). Qolgan 4 tasi (zl_21647, zn_r3574, zn_r4583, zn_r5879) yangi rasm bilan
  (fix_2026-11-27/), chata2 oxiridagi IIFE DOMContentLoaded'da RV_FIXED (vaqt 1795787768122) beradi — fixa2'dan keyin ishlashi uchun.
- Rad etilganlar (state/rej_2026-11-27.json): boshqa ta'm/hajm (Fairy olma, Olivez 450, Nestogen 700 g, President 200 g...), suv belgisi, buzilgan rasm.
- Lokal baza: initdb'ni root emas foydalanuvchi bilan (useradd pgu), /tmp/pg/.s.PGSQL.5499.lock eski bo'lsa o'chirish.

## 2026-11-27 kech: CLIP-tartib usuli (+702 karta, chata5.js)
- Sahifa versiyasi 1795803111-5033. Yangi kartalar chata5.js oxirida (state/chata5_current.js ~19MB). chata2 to'la.
- Usul: clipsc.py (open_clip ViT-B-32, CPU) har zn nomzodiga nom-rasm o'xshashligi ballini beradi (state/zn_sc.json),
  rank_order.json — eng yuqori balldan pastga. zs3.py (3 nomzod) / zs1.py (faqat 1-nomzod, 40 ta/varaq) varaqlar.
  dup.py — dHash bilan sahifadagi barcha rasmlarga solishtirish (<=5 farq = takror, ko'zda tekshirib olib tashlash).
- Ko'rib chiqilgan: rank_order 0–2280 (r0–r3 to'liq, r4 0–79, s4 80–319, s5 0–399) + alt_order (yaxshi 2/3-nomzodlar) 0–59.
  Keyingisi: rank_order 2280 dan (hosil kamayib boradi, ~2-5%), alt_order 60 dan.
- Papkalar: zn_2026-11-27b (643), zn_2026-11-27c (42), zn_2026-11-27d (17). category_fixes.json da jami 59 ta.
- Lokal Postgres har turn oxirida to'xtaydi: rm /tmp/pg/.s.PGSQL.5499*; su pgu -c "pg_ctl ... start".

## 2026-11-28: Chat C — Anora (an_*), chata2.js oxiri
- Kartalar chata2.js oxirida (state/chata2_current.js = sahifadagi nusxa). chata6.js ga tegilmaydi (Chat A eski kartalari).
- Navbat: an_work/an_q.json (5141 ta; paxlava/napoleon/tort chiqarilgan). Qidiruv aq.py (q15.py nusxasi) -> an_q_res.json, CLIP -> an_sc.json (r2/ rasmlari gitga kirmaydi).
- mkb.sh NOM N: ko'rilmaganlardan eng yuqori ballilarini zs3 varaqqa chiqaradi (reviewed.json). Tanlovlar an_work/b*_pick.txt.
- 1-partiya: an_2026-11-27/ 288 karta (versiya 1795806844-9b29). Rad: boshqa hajm/ta'm, Chat A rasmlari bilan takror (dup.py).
## 2026-11-28 00:20: Bisyor (Chat A)
- bs_* 1998 ta qidirildi (state/bq.json, bq_res.json lokal work'da; CLIP: state/bs_sc.json, tartib state/bs_rank.json).
- Ko'rilgan: bs_rank 0–800. Kartalar: bs_2026-11-28 (211), bs_2026-11-28b (183) — fixa2.js oxirida (state/fixa2_current.js).
- Keyingisi: bs_rank 800 dan (zs3b.py bs_sc.json 800 400 t3/b2). Neoclassic qoldig'i (rank_order 2400+) hosilsiz — tugadi.
- Konserva go'sht (tushonka) va baliq konservalari GOSHT_KOLBASA dan YORMA_DON ga (category_fixes.json).

## 2026-11-28 00:20: Anora (Chat C) davomi
- 2-partiya: jami 336 karta (versiya 1795807101-c9de). Chat C bloki chata2.js da asosiy nusxa (b7aa8e6b…, git 2c938d9) + "\n" + mkjs(an_2026-11-27/cards.json) — har nashrda butun blok qayta quriladi.
- Ikkala do'konda bir xil mahsulot (Bisyor bs_*): an_23711 Colgate Optic White, an_20424 Persil Color — bs_ kartalari bilan bir xil rasm bo'lgani uchun olib tashlandi.
- chata2.js ~17,2 MB; 20 MiB chegarasigacha ~3,5 MB qoldi. Ko'rib chiqilgan: CLIP tartibi bo'yicha 1100 ta (an_work/reviewed.json); hosil oxirida ~12%.

- 2026-11-28: Anora redo 4 ta tuzatildi (an_17377, an_18018, an_21425, an_23837; chata2 oxirida RV_FIXED). PR #66 (main) birlashtirildi: 1814 rasm (an 332, bs 393, zn 1077, zl 12) + 89 kategoriya. Redo'dagi 17 ta va hujjatsiz 6 ta zn (r5014, r884, r7485, r1083, r8097, r1626) kirmadi.

## 2026-11-28 08:00: Chat A redo + PR #66 dan keyin
- PR #66 merge bo'ldi (bs 393 va boshqalar). Keyingi PR'ga faqat 2026-11-28 dan keyin tasdiqlangan yangi kartalar; apps/miniapp/public/products da bor rasmlarni qayta qo'shmaslik.
- Redo (Chat A): 8 tasi yangi rasm bilan (fix_2026-11-28/, fixa2.js oxirida RV_FIXED 1795834571712): zn_r2208, r2643, r2848, r3378, r6951, r7292, r7563, bs_20169.
- zn_r1094 (Champion kfs), r1635 (Cola 2,5 L — faqat 1 L/multipak bor), r1815 (Lindt 85% — boshqa rasm yo'q), r7770, r8044 (katalogda yo'q) — sahifadan avvaldan olib tashlangan, PR'ga kirmaydi.
- Fayl taqsimoti: Chat C chata2 → chata3.js; Chat A fixa2 → chata.js (COORDINATION.md).

## 2026-11-28 08:10: Bisyor davomi (Chat A)
- bs_2026-11-28c (141), bs_2026-11-28d (63) — fixa2.js oxirida (15,5 MB; ~4 MB joy qoldi, keyin chata.js).
- Ko'rilgan: bs_rank 0–1320 to'liq (zs3b), 1320–1520 (zs1b c3_00–04). Qolgan c3_05–14 (1520–1998) hosil juda past (~1-2/40).
- 2026-11-28 08:15: Anora 3-partiya: an_2026-11-28/ 124 karta -> chata3.js oxirida (state/chata3_current.js; asosiy nusxa chatA/chata3.js 0c7bc618 + "\n" + mkjs(an_2026-11-28)). chata2.js Chat C uchun yopildi (17,2 MB, an_2026-11-27 bloki bilan). Qidiruv 5141/5141 tugadi; CLIP ~2700/5141, ko'rilgan rank 0–1500.
- 2026-11-28 08:20: an_2026-11-28 195 karta (chata3.js, versiya 1795835811-2046). Ko'rilgan rank 0–1700. an_19902 (8008 choy) Bisyor bilan takror — olib tashlandi.
- 2026-11-28 08:25: an_2026-11-28 223 karta (chata3.js ~12,5 MB, versiya 1795835910-4bca). Ko'rilgan rank 0–1800 (reviewed.json). CLIP ~3000/5141 — davom ettirish: cd /home/claude/anw; bash cliploop.sh (an_q_res.json, an_sc.json lokal, gitda yo'q).
- 2026-11-28 08:30: Holat paneli v2 — 4 do'kon (Zelen, Neoclassic, Bisyor, Anora). stats/build4.py -> stats/data4.js (lokal baza, PR #66 migratsiyasi qo'llangan), stats/panel4.js. Ikkalasi chata3.js oxirida (an bloki ortidan); eski #holat panelini o'chirib o'rniga chizadi. Yangilash: python3 stats/build4.py "sana" va chata3 ni qayta yig'ish (base + an bloki + data4 + panel4).

## 2026-12-06 22:50: Chat A (yangi) — Bisyor qoldig'i, fixa2.js
- Bisyor bs_rank 1520+ dagi 381 ta rasmsiz qayta qidirildi (bs_work/bs_q.json), CLIP, 300 tasi ko'rildi (bs_work/reviewed.json). Hosil ~10%.
- bs_2026-12-06/ 31 karta -> fixa2.js oxirida (16,1 MB, versiya 1796579351-5c2b). fixa2 to'lgach chata.js.
- Bosh sahifa: PR #67 merge qilindi (Ommabop = qiziqish bo'yicha; rasmsiz 3 ta almashtirildi).

## 2026-12-06 23:10: Chat D — Anora qoldig'i
- Navbat: an_* rasmsiz, reviewed.json va sahifada yo'qlar — 3351 ta (/home/claude/work/dq.json, qidiruv q15.py -> dq_res.json, CLIP dn_sc.json; ko'rilganlar chatD/dn_reviewed.json).
- an_2026-12-06: 76 karta -> chata3.js oxirida (versiya 1796580399-e180). Kategoriya: Nestle Sutim / Nesquik -> SUT_TUXUM.
- 2026-12-06 23:15: an_2026-12-06b 86 karta (chata3.js 17,1 MB, versiya 1796580647-1309). chata3 ~20 MiB ga yaqin — ~100 karta sig'adi, keyin yangi fayl kelishilishi kerak.
- 2026-12-07 04:05 (Chat B): an_2026-12-06c 9 karta (chata3.js 17,4 MB, versiya 1796598238-2536). Ko'rilgan: CLIP tartibida meni yarmimdan ~600 ta; oxirgi 200 talikda hosil ~5% — qolgan ~1000 tada mos rasm deyarli yo'q (mahalliy brendlar, noaniq nomlar).
- 2026-12-07 04:20 (Chat B): yana 200 ta ko'rildi (e4) — 120 tadan 1 ta mos, u ham yuklanmadi. Meni yarmimda (an_ < 17064) internetdan topiladigan rasm tugadi; qolganlari mahalliy brend/noaniq nom — do'kondan suratga olish kerak.
- 2026-12-07 04:25 (Chat B): 2-o'tish (CLIP tartibida 4–6-nomzodlar, t3/s2_items_all.json 0–200) -> an_2026-12-07 38 karta, chata3.js 18,1 MB (versiya 1796599298-e13d). chata3 deyarli to'la (~1,9 MB joy).
- 2026-12-07 04:30 (Chat B): yangi qidirilgan 105 ta (dq2) -> an_2026-12-07b 28 karta, chatb.js oxirida (1,26 MB, versiya 1796599549-8c43). Keyingisi: t3/s2_items_all.json 200 dan (2-o'tish).
- 2026-12-07 04:35 (Chat B): 2-o'tish 200–260 -> an_2026-12-07c 7 karta (chatb.js, versiya 1796599689-5d6a). 2-o'tishda ham hosil nolga tushdi (260-o'rindan keyin 20 tadan 0). Chat B yarmi internetdan tugadi.

- 2026-12-07 (Chat B): +167 Anora karta (an_2026-12-07d 85, e 63, f 19) — avval yuklangan-lekin-ko'Rilmagan nomzodlardan. chatb.js oxirida (sahifa versiyasi 1796601222-94f0). Kategoriya tuzatishlari +19 (atirlar->MAISHIY_KIMYO, Djinn->SHIRINLIK_GAZAK va b.).
- 2026-12-07 (Chat B): +22 karta an_2026-12-07g — 1339 ta brendli/noaniq mahsulot ruscha nom bilan qayta qidirildi (work/rq.json, rq_sc.json, rq_rank.json). Rank 0–160 ko'rildi, hosil ~20 ta/160 — pasaygan. Sahifa versiyasi 1796603204-413a.
- 2026-12-07 10:30 (Chat B): +81 brendsiz karta an_2026-12-07h (meva, sabzavot, go'sht, xurmo, yong'oq, qurt, non, somsa) — tavsif bo'yicha umumiy rasm, har biri boshqa rasm (dHash tekshiruvi). Tort/paxlava/napoleon/rulet tegilmadi; mahalliy brendlar (Xilol, Issiq Non, Pochti Gotovo, Munis) umumiy rasm OLMAYDI. Sahifa 1796621417-4592.
- 2026-12-07 10:45 (Chat B): +65 brendsiz karta an_2026-12-07i (zn_/bs_/zl_/an_ aralash — meva, non, manti, chuchvara, qurt, tvorog). Mahalliy sayt qidiruvi (lq_*: bigmart/tegen/wolt, 1352 mahsulot) natijasi yomon: rank 0–40 da 1 ta yaroqli — to'xtatildi. Sahifa 1796622247-c011.
- 2026-12-08 12:40 (Chat B): +11 brendsiz karta an_2026-12-08a. Mahalliy brendlar (Ro'zmetov, Mavis, Ibrohimbek, Quddus...) kirill nom bilan ham sinaldi — internetda mahsulot rasmi yo'q (YouTube/yangilik rasmlari chiqadi). Qolgan ~1300 brendli Anora mahsulotiga internet qidiruvi deyarli natija bermaydi. Sahifa 1796715666-23b8.
- 2026-12-08 12:55 (Chat B): +28 karta an_2026-12-08b (rq rank 0–480 ko'rildi; hosil ~6%%). Sahifa 1796716367-7c99. Eslatma: endi tashqi ochilish xatosi chata3.js da (18 MB, Chat B ning eski fayli) — kerak bo'lsa bo'lib chiqaman.
- 2026-12-08 13:10 (Chat B): +16 karta an_2026-12-08c (rq rank 480–860 ko'rildi, hosil ~4%%). Rank 860–1119 ko'rilmadi (hosil juda past). Sahifa 1796717339-5644.
