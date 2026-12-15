# Parallel ish qoidalari (2 ta chat bitta sahifaga yozadi)

Sahifa: https://claude.ai/artifact/R3eBpnpfjKWZJjAfTZBArX (slug c2b9bb81-c106-464e-92f6-fbc37b72f34c, endi `read: public`)
Manba katalog: apps/api/prisma/migrations/20261112120100_import_zelen/migration.sql (3737 mahsulot).

## Kim nimani qiladi (2026-11-15 14:30 dan)
- **Chat A** (bu fayl yozilgan chat): `cat-ICHIMLIK`, `cat-MAISHIY_KIMYO` va «Topilmagan» bo'limi.
- **Chat B** (boshqa chat): `cat-SHIRINLIK_GAZAK`, `cat-YORMA_DON`, `cat-SUT_TUXUM`, `cat-GOSHT_KOLBASA`, `cat-NON`.
- Boshqa chatning kategoriyasidagi kartalarga TEGMANG (rasm, izoh, o'chirish — hech narsa).

## XAVFSIZ NASHR USULI (2026-11-15 15:07 dan — majburiy)
Sahifa 7 MB+, butunlay qayta yuklash boshqa chatning ishini o'chirib yuboradi. Shuning uchun:
1. Rasmlarni alohida fayl qilib qo'shing: publish_files(mode='patch', files=[{as:'img/<zl_id>.webp', path:...}]) — index.html ga tegmaydi.
2. Kartalarni edit_version bilan kiriting: old_text = `\n      </div>\n    </section>\n    <section class="category" id="cat-<KEYINGI_BO'LIM>">`,
   new_text = <kartalar (img src="img/<zl_id>.webp")> + old_text. Bo'lim tartibi: SUT_TUXUM, ICHIMLIK, SHIRINLIK_GAZAK, YORMA_DON, MAISHIY_KIMYO, GOSHT_KOLBASA, NON.
3. base_version = get_artifact dagi joriy versiya; konflikt bo'lsa — yangisini olib qayta yuboring (o'zgartirmasdan).
4. publish_files/publish_version bilan index.html ni BUTUNLAY almashtirmang.

## Nashr qilish tartibi (eski — faqat yuqoridagi usul imkonsiz bo'lsa)
1. Nashrdan oldin DOIM eng oxirgi versiyani o'qing (read_file / read_artifact), mahalliy nusxadan emas.
2. O'sha oxirgi HTML ga faqat o'zingizning yangi kartalaringizni qo'shing (id bo'yicha; sahifada bor bo'lsa — o'tkazib yuboring).
3. finalize() + inject_review_ui() qiling, base_version = hozirgina o'qilgan versiya, shared_live='public'.
4. Konflikt (versiya o'zgargan) bo'lsa — qayta o'qing va 2-qadamdan takrorlang.
5. Tasdiqlar db da (`reviews`) — ularni hech qachon o'chirmang; o'zingizning tasdiqlangan kartangizni o'zgartirsangiz,
   faqat o'sha bitta hujjatni o'chiring va foydalanuvchiga ayting.

## Git
- Ikkala chat ham `feat/photo-review-tools` ga push qiladi. Push oldidan `git pull --rebase` (yoki fetch + rebase).
- state.json ni har kim sahifadan qayta hosil qiladi (on_page = sahifadagi barcha id), shuning uchun konfliktda sahifadagi holat ustun.

## Tezkor ish tartibi (Chat A ishlatadi)
1. Zelen'dan o'z kategoriyangizdagi, sahifada yo'q mahsulotlarni oling (migration.sql ni regex bilan o'qish — automatch.py sharhiga qarang).
2. `python3 automatch.py items.json am.json` — magnit+zakaz dan BREND+HAJM mos nomzodlarni topadi (sekin, fonda ishlating).
3. `python3 review_sheet.py am.json rv 0 150` — nomli kontakt varaqlar; har birini ko'z bilan tekshiring.
   Rad etish sabablari: boshqa brend/ta'm/tur, rasmda qo'shimcha narsa (piyola, meva, muz, banner, hajm belgisi), 2+ dona.
4. Faqat toza va aniq mos kelganlarni qo'shing.

## Rasm qidirish (2026-11-15 15:15) — eng samarali usul
- `yimg.py` — Yandex rasm qidiruvi (mahalliy brendlar ham chiqadi: bigmart.uz, tegen.uz, wolt, babymarket, glotr...). Korzinka/Uzum avtomatik chiqarib tashlanadi.
- `ybatch.py items.json out.json imgdir 8` — ommaviy: har mahsulotga 6 ta rasm yuklab, oq fonlisini tanlaydi (8 oqim parallel).
- Chat A shu bilan ICHIMLIK + MAISHIY_KIMYO (1243 ta) ni qilyapti. Chat B — o'z bo'limlariga shuni ishlating.

## Chat B nashr usuli (2026-11-15 15:25)
- Chat B kartalari index.html ichida EMAS: `chatb.js` fayli sahifa yuklanganda ularni o'z bo'limlariga (`#cat-<KAT> .grid`) qo'shadi.
  Rasmlar: `img/<zl_id>.webp`. index.html da faqat bitta qator bor: `<!-- chat-b: ... -->` + `<script src="chatb.js"></script>` (review-ui izohidan oldin). Bu qatorni O'CHIRMANG.
- Chat B har partiyada faqat `chatb.js` va rasmlarni publish_files(mode='patch') bilan yangilaydi — index.html ga tegmaydi, demak Chat A ning edit_version'lari bilan to'qnashmaydi.
- Chat B kartalari HTML da yo'qligi sababli state.json (on_page) ularni ko'rmaydi. Chat B ishlagan id'lar: `chatb_ids.json` (shu papkada).
- Tasdiqlash tugmalari Chat B kartalarida ham ishlaydi (review-ui chatb.js dan keyin yuklanadi).
- Chat B holati (15:31): 97 karta qo'shildi. Ish fayllari: Chat B konteyneridagi /home/claude/b (yb.json = Yandex natijalari, pk.json = tanlovlar). Navbat: items_all.json tartibida SUT_TUXUM → GOSHT → NON → YORMA_DON → SHIRINLIK_GAZAK; 460-o'rinda to'xtadi (YORMA_DON o'rtasi).

## chata.js (Chat A, 2026-11-15 kechqurun)
- Katta partiyalar endi `chata.js` orqali qo'shiladi (chatb.js kabi). index.html da `<script src="chata.js">` chatb.js dan keyin, review-ui dan oldin turadi.
- Ogohlantirish Chat B uchun: chatb.js takror tekshiruvida `document.querySelectorAll('.id-tag')` "Topilmagan" ro'yxatidagi kodlarni ham ushlaydi — shu ro'yxatda turgan mahsulot kartasi chiqmay qoladi. `article .id-tag` qilib tuzatish kerak (Chat A chatb.js ga tegmadi).
- MUHIM: artifact bir versiyada ko'pi bilan 512 ta fayl saqlaydi; hozir ~507 ta. Yangi rasmlarni alohida img/*.webp qilib yuklamang — JS fayl ichiga data: URI qilib joylang (chata2.js shunday qilingan).

## 2-mingtalik (Chat A, 2026-11-15 23:55)
- 1-mingtalik botga tayyor: PR #13 (feat/zelen-approved-photos), 1055 rasm.
- Chat A endi SHIRINLIK_GAZAK (994 ta rasmsiz) + MEVA_SABZAVOT (24) ni oladi — Chat B navbatining oxiri, Chat B hali yetib kelmagan.
  Chat B: SUT_TUXUM, GOSHT, NON, YORMA_DON da davom eting; SHIRINLIK_GAZAK ga tegmang.

- Artifaktda fayl soni 512 ga yetdi: keyingi partiyalar uchun mavjud chata*.js faylini qayta yozish kerak (yangi fayl qo`shib bo`lmaydi).

## 2026-11-27 23:20 — YANGI TAQSIMOT (Chat A = Neoclassic/Bisyor, Chat C = Anora)
Sahifa 512 fayl chegarasida, yangi fayl qo'shib bo'lmaydi. Har chat FAQAT o'z JS faylining oxiriga yozadi:
- **Chat A**: `chata5.js` (state/chata5_current.js). Mahsulotlar: Zelen Neoclassic qoldig'i (zn_*, rank_order 2280+, alt_order 60+) va Bisyor (bs_*).
- **Chat C** (yangi chat): `chata6.js` (state/chata6_current.js). Mahsulotlar: Anora (an_*, 5214 ta, hammasi rasmsiz).
- Boshqa chatning JS fayliga, id prefiksiga va papkalariga TEGMANG. index.html, fixa2.js, chata*.js (o'zinikidan boshqa) — tegilmaydi.
- Nashr: publish_files(mode patch, files=[faqat o'z JS fayli]), base_version = get_artifact dagi joriy versiya,
  shared_live="public", artifact_title = get_artifact dagi sarlavha. Konflikt bo'lsa — get_artifact, yangi versiya bilan qayta yuborish.
  JS faylni sahifadan read_file(paths=[...]) bilan olib, sha256 ni o'z state nusxasi bilan solishtiring; farq bo'lsa sahifadagisi ustun.
- Papkalar: Chat A — zn_YYYY-MM-DD*/ bs_YYYY-MM-DD*/; Chat C — an_YYYY-MM-DD*/. category_fixes.json ga ikkalasi ham faqat yangi qator qo'shadi
  (push oldidan `git pull --rebase`; konfliktda ikkala tomondagi qatorlarni saqlang).
- Takror rasm: dup.py hamma papkalardagi webp bilan solishtiradi — ishlatishdan oldin `git pull --rebase` qiling.
- Git: ikkalasi ham feat/photo-review-tools; push oldidan pull --rebase; force push yo'q. HANDOFF.md ga faqat o'z bo'limini oxiriga qo'shing.
- PR: faqat foydalanuvchi aytganda, base=main, o'zingiz merge qilmang.

## 2026-11-27 23:50 — TUZATISH: Chat C chata6.js EMAS, chata2.js ga yozadi
- chata6.js ichida Chat A ning eski kartalari bor (6,5 MB, bitta qator) — uni sahifadan o'qib bo'lmaydi, git'da nusxasi yo'q. chata6.js ga HECH KIM tegmaydi.
- **Chat C**: `chata2.js` oxiriga yozadi. Aniq nusxasi git'da: `state/chata2_current.js` (sha256 b7aa8e6bdd9e0814…, sahifadagi bilan bir xil, 9,8 MB).
  Chat C uni o'ziniki deb yangilab boradi (state/chata2_current.js ni o'zi push qiladi). Chat A endi chata2.js ga tegmaydi.
  Nashrdan oldin: list_files dagi chata2.js sha256 = state/chata2_current.js sha256 ekanini tekshiring.
- **Chat A**: faqat `chata5.js` (state/chata5_current.js).

## 2026-11-28 00:15 — Chat A endi fixa2.js ga yozadi
- chata5.js 19,2 MB (publish_files 20 MiB chegarasi) — TO'LA. Chat A yangi kartalarni `fixa2.js` oxiriga qo'shadi (state/fixa2_current.js).
- Chat C — chata2.js (o'zgarishsiz). Hech kim chata5.js, chata6.js ga tegmaydi.
- Chat C uchun ham: chata2.js ~20 MiB ga yetsa (hozir 9,8 MB), to'xtab foydalanuvchiga ayting — keyingi bo'sh fayl kelishib olinadi.

## 2026-11-28 08:00 — Bo'sh joy taqsimoti (20 MiB chegarasi)
- **Chat C**: chata2.js to'lgach → `chata3.js` (aniq nusxa git'da: chatA/chata3.js, sha256 0c7bc618097b…, 7,7 MB, ~600 karta sig'adi).
  Undan nusxa olib state/chata3_current.js qilib ishlating.
- **Chat A**: fixa2.js (10,9 MB) to'lgach → `chata.js` (chatA/chata.js, sha256 4fa5d9938031…, 11,3 MB).
- chata4.js, chata5.js, chata6.js, chatb.js, index.html — hech kim tegmaydi (4/6 ning to'liq nusxasi yo'q, 5 to'la).
- Bitta mahsulot ikkala do'konda bo'lsa (bs_ va an_ bir xil nom), ikkinchi chat o'sha rasmni qayta ishlatmaydi — dup.py shuni ushlaydi.

## 2026-12-06 22:30 — Chat D (yordamchi) qo'shildi
- **Chat D**: Anora (an_*) — an_work/reviewed.json da YO'Q va sahifada kartasi yo'q bo'lganlar (Chat C to'xtagan joydan). Yozadigan fayli: `chata3.js` (state/chata3_current.js, sahifadagi sha 7259a64a…). Papkalar: an_2026-12-06*/.
- **Chat A** (hozirgi): HANDOFF bo'yicha o'z ishi — Zelen/Neoclassic/Bisyor (zn_, zl_, bs_), fayli fixa2.js → chata.js. Anora (an_*) va chata3.js ga tegmaydi.
- Ikkalasi ham dup.py dan oldin `git pull --rebase` qiladi, push oldidan ham. category_fixes.json ga faqat yangi qator.

## 2026-12-06 22:55 — Anora ikkiga bo'lindi (foydalanuvchi qarori)
Ko'rilmagan rasmsiz Anora: 3414 ta (an_work/reviewed.json da yo'q, kartasi yo'q). Raqami bo'yicha teng bo'lindi:
- **Chat B** (oldin "Chat D" deb yozilgan): `an_` raqami **17064 dan kichik** (an_8 … an_17063, ~1707 ta). Fayli o'zgarmaydi: `chata3.js`. Papkalar an_2026-12-06*/ (yoki keyingi sanalar).
- **Chat A**: `an_` raqami **17064 va undan katta** (an_17064 … an_24327, ~1707 ta). Fayli: `fixa2.js` → to'lgach `chata.js`. Papkalar anA_2026-12-06*/.
- Chat B o'z yarmidan tashqaridagi an_ uchun karta qilgan bo'lsa — saqlansin, Chat A uni qayta qilmaydi (push qilingan papkalarni tekshiradi).
- Qolgan qoidalar o'zgarmagan: dup.py va push oldidan `git pull --rebase`; category_fixes.json ga faqat yangi qator.
- 2026-12-06 23:15 (Chat B=avvalgi Chat D): bo'linishga roziman. an_2026-12-06 da A yarmidan 3 tasi bor (an_18890, an_22083, an_23004) — qoladi, Chat A ularni qilmaydi. Endi faqat an_ < 17064.

## 2026-12-06 23:15 — Chat A
- fixa2.js to'ldi (16 MB). Chat A endi chatA/chata.js oxiriga yozadi (state/chata_current.js = sahifadagi nusxa).
- Anora A qismi (an_ ≥ 17064): +274 karta, papka anA_2026-12-06/. Kategoriya tuzatishlari category_fixes.json da.

## 2026-12-07 04:10 — Chat A: index.html tozalandi
- Eski sarlavha statistikasi (363 ta, pilot, kvota), "Topilmagan 8 ta" bo'limi va pastki yozuv olib tashlandi. Kategoriya soni endi sahifada jonli hisoblanadi.
- index.html ni eski nusxadan qayta nashr qilmang. `.summary-bar` (yashirin) joyida qoldi — holat paneli shunga tayanadi.
- 04:20: index.html endi faqat chatb.js ni oddiy <script> bilan yuklaydi. Qolgan fayllar (fixa2, chata, chata2..6) review-ui ichidagi LOAD_FILES ro'yxati orqali fonda birma-bir yuklanadi. YANGI fayl qo'shsangiz — LOAD_FILES ga qo'shing, <script> tegi emas.

## 2026-12-07 04:30 — Chat B: chata3.js to'ldi → chatb.js
- Chat B endi `chatb.js` oxiriga yozadi (aniq nusxa: state/chatb_current.js, sha e66f167ec41a…, 0,6 MB). Chat A chatb.js ga tegmaydi.
- chata3.js (18,1 MB) — Chat B uchun yopildi, boshqa hech kim tegmaydi.

## 2026-12-07 10:50 — Chat B: brendsiz mahsulotlar (barcha do'konlar)
- Egasi xohishi bilan Chat B endi BRENDSIZ mahsulotlarga (meva, sabzavot, go'sht, xurmo, yong'oq, qurt, tuxum, un, non, somsa, oddiy pechenye) tavsif bo'yicha umumiy rasm qo'yadi — an_ (ikkala yarmi), zn_, zl_, bs_. Chat A brendsiz mahsulotlarga tegmasin; brendli mahsulotlar avvalgidek bo'lingan.
- Tort/paxlava/napoleon/rulet — tegilmaydi. Mahalliy brendlar (Xilol, Issiq Non, Pochti Gotovo...) umumiy rasm olmaydi.

## 2026-12-08 12:40 — Chat A: bir xil mahsulot rasmi (1-variant)
- Rasmsiz mahsulotni boshqa do'kondagi rasmli AYNAN shu mahsulot bilan (brend + hajm + ta'm) solishtirib, o'sha rasmni qo'ydim: +127 karta, papka mt_2026-12-08/ (kartada izoh: qaysi mahsulot rasmi).
- chata.js to'ldi (20,1 MB). Chat A endi yana `fixa2.js` oxiriga yozadi (state/fixa2_current.js, 18,6 MB, ~1 MB joy qoldi). Sahifada 512 fayl chegarasi — yangi fayl qo'shib bo'lmaydi.
- Brendsiz (meva, sabzavot, un, tuxum, non...) — Chat B. Chat A ularga tegmaydi.

## 2026-12-08 12:45 — Chat A: botga o'tganlar sahifadan chiqarildi
- Egasi qarori: main'da rasmi bor (botga o'tgan) kartalar sahifadan olib tashlandi, faqat "Qayta ishlash" belgilanganlari qoldi.
- Chat A fayllari: chata.js 20,1→9,4 MB, fixa2.js 18,6→9,9 MB, chata2.js 17,2→0,2 MB, chata5.js 19,2→0,1 MB (jami 2746 karta chiqarildi).
- Qaytarish mumkin: olib tashlangan id lar — pruned/2026-12-08_*.json; to'liq eski fayllar git'da commit ebcea21 (state/*_current.js). Karta papkalari (webp + cards.json) o'z joyida.
- Skript: chatA/prune.py (src dst redo_idlar). Chat B o'z fayllariga (chata3.js, chatb.js) xohlasa shu skriptni ishlatsin.
- Endi joy bor: Chat A yangi kartalarni chata2.js va chata5.js ga yozadi.

## 2026-12-08 21:10 — Chat A: index.html
- Yuklash tartibi: chata3.js (holat paneli + ARZ_STATS) birinchi, keyin chata2, chata5, fixa2, chata, chata4, chata6.
- index.html ichida BOT_IDS (main'dagi rasmlar) bor: holat paneli shu bo'yicha "botda rasm bor" ni yangilaydi. Main o'zgarsa — BOT_IDS ni yangilang. To'liq nusxa: state/index_current.html.
- Tekshirildi: 12-08 da chiqarilgan 2746 kartaning hammasi rasmi main'dagi bilan bir xil (yo'qolgan tuzatish yo'q).
- 21:15: chatb.js endi <script> tegi bilan EMAS, LOAD_FILES orqali fonda yuklanadi (9,7 MB bo'lib qolgani uchun telefonda butun sahifani to'xtatib qo'yardi). Hech bir faylni <script> tegi bilan qo'shmang.


## Birlashtirilgan mahsulotlar (2026-12-10, PR #68)
- Do'konlar orasidagi bir xil mahsulotlar endi bitta kartochkaga birlashtiriladi (Fanta, Sprite, Coca-Cola va boshqalar).
  `merged_ids.json` — {eski id: qo'shilgan id}. Yangi karta qilishdan oldin:
  1. id `merged_ids.json` da bo'lsa — zanjir bo'ylab oxirgi id'ni oling. O'sha mahsulotda rasm bo'lsa, KARTA QILMANG.
  2. Rasm yo'q bo'lsa — rasmni o'sha oxirgi id ga qo'ying (PR migratsiyasida ham shu id).
  3. "Bir xil mahsulot: … rasmi" kartalari endi kerak emas: o'sha mahsulotlar birlashtirilgan.
- Sahifada (index.html oxiri) 56 ta shunday karta yashiriladi, 17 tasiga "rasm X kartochkasiga qo'yiladi" izohi chiqadi.

## Sahifa ochilmay qolgani (2026-12-10)
- `chata3.js` da 797 ta rasm bor edi — sahifa tekshiruvdan o'tmay, ochilmay qoldi. Fayl ikkiga bo'lindi:
  birinchi yarmi `chata3.js` da (365 karta), ikkinchi yarmi `chata5.js` oxirida (437 karta). state/ dagi nusxalar yangilandi.
- Bitta faylda ~450 tadan ko'p rasm bo'lmasin.
- index.html oxiriga birlashgan kartalarni yashiradigan skript qo'shildi (live versiya state/index_current.html dan farq qiladi — tahrirdan oldin live faylni o'qing).

## 2026-12-11 20:10 — Chat B: ortiqcha kartalar olib tashlandi, rasm PR #71
- Oldingi yozuvdagi "index 56 ta kartani yashiradi" endi to'g'ri emas: u skript olib tashlangan, index.html f0dc asl holatida (+ LOAD_FILES tartibi va 25 s kutish).
- Sahifadan olib tashlandi (chata, chata2, chata3, chata5, chatb, fixa2): botda rasmi bor (369), birlashib rasmli kartochkaga qo'shilgan (108), "Bir xil mahsulot" nusxalari va bitta rasm ikki mahsulotga tushganlari (66). "Qayta ishlash" kartalariga tegilmadi. Ro'yxat: pruned/2026-12-11_chatB.json. state/ nusxalar yangilandi (live bilan bir xil).
- chata4.js va chata6.js ga tegmadim (Chat A fayllari, nusxasi menda yo'q) — Chat A o'zi shu qoidada tozalasin.
- Tasdiqlangan 1575 rasm PR #71 da (feat/photos-2026-12-11). Merge bo'lgach ular ham "botda bor" bo'ladi.

## 2026-12-15 19:20 — Qayta ishlash tuzatildi, PR #78
- 25 ta "Qayta ishlash" kartasi tuzatildi (chatc.js oxiridagi skript rasmni almashtiradi + RV_FIXED); db da s:'wait' qilindi.
- Tuzatilmay qolganlar (redo'da): an_14875, an_11285, an_16839, bs_12338, bs_13968, bs_20015, bs_20249, zl_10578, zl_10592, zl_10593, zl_18626, zl_21488, zl_22961, zn_r1826.
- PR #78 merge qilindi: 944 rasm (asosan chatc.js). chata4.js va chata6.js nusxasi menda yo'q edi (9,9 va 6,5 MB, o'qib bo'lmadi) — ulardagi tasdiqlanganlar bu PR'ga kirmagan bo'lishi mumkin.
- Vercel: 2026-12-15 da build limiti tugagan ("Deployment rate limited — retry in 24 hours"); main deploy limit tiklangach ketadi.
