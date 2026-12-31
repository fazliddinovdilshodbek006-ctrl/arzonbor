import test from 'node:test';
import assert from 'node:assert/strict';
import { AutoMatcher } from '../src/autoMatch.js';
import { importKey, nameSizes } from '../src/importRules.js';
import { storeNameToUzbek } from '../src/storeName.js';
import { fixGreenWord, greenReading, translateProductName } from '../src/translate.js';
import { buildProductNameForms, toUzbekCyrillic } from '../src/script.js';
import { cleanProductName } from '../src/importRules.js';
import type { CatalogueItem } from '../src/importRules.js';

const one = (card: CatalogueItem, name: string, price: number, byWeight = false) => {
  const m = new AutoMatcher([card]).find([name, storeNameToUzbek(name)], price, byWeight);
  return m ? m.kind : null;
};
const size = (name: string) => nameSizes(importKey(name)).map((x) => `${x.v}${x.c ?? ''}`).join('|');

// ── 1. sizes in base units ───────────────────────────────────────────────────

test('sizes: litres and kilos read in millilitres and grams', () => {
  for (const [a, b] of [
    ['0,9 L', '900 ml'],
    ['0,06 kg', '60 g'],
    ['0,8 kg', '800 g'],
    ['1 L', '1000 ml'],
    ['1,5 L', '1500 ml'],
    ['1.5л', '1500мл'],
    ['0,8 кгр', '800 гр'],
    ['1 000 ml', '1 L'],
    ['1 500 g', '1,5 kg'],
  ]) assert.equal(size(`Sut ${a}`), size(`Sut ${b}`), `${a} = ${b}`);
  assert.equal(size('Sut 0,9 L'), '900v');
  assert.equal(size('Murch 0,06 kg'), '60m');
});

test('sizes: the same pack written in other units joins', () => {
  const pairs: Array<[string, string]> = [
    ['Nestle sut 900 ml', 'NESTLE SUT 0,9 L'],
    ['Kamis ziravor 60 g', 'KAMIS ZIRAVOR 0,06 KG'],
    ['Dolce shakar 800 g', 'DOLCE SHAKAR 0,8 KG'],
    ['Coca-Cola 1000 ml', 'COCA COLA 1 L'],
    ['Coca-Cola 1500 ml', 'COCA COLA 1,5 L'],
    ['Fanta 1 L', 'FANTA 1 000 ML'],
  ];
  for (const [card, row] of pairs) assert.equal(one({ id: 'c', name: card, prices: [10000] }, row, 10200), 'same', row);
});

test('sizes: a litre against a kilo is likely one pack, but a person says so', () => {
  assert.equal(one({ id: 'c', name: 'Musaffo kefir 1 L', prices: [15000] }, 'MUSAFFO KEFIR 1KG', 15500), 'review');
  // other sizes still never join
  assert.equal(one({ id: 'c', name: 'Musaffo kefir 1 L', prices: [15000] }, 'MUSAFFO KEFIR 0,5 L', 15000), null);
});

// ── 2. one word written two ways ─────────────────────────────────────────────

test('misspellings: brand, size and price agree, one word written another way → review, never one card', () => {
  assert.equal(one({ id: 'c', name: 'Aysberg karami', prices: [20000], byWeight: true }, 'OV. KAPUSTA AYZBERK KG', 21000, true), 'review');
  assert.equal(one({ id: 'c', name: 'Aysberg', prices: [20000], byWeight: true }, 'Ayzberg', 21000, true), 'review');
  assert.equal(one({ id: 'c', name: 'Brokkoli', prices: [30000], byWeight: true }, 'Broklen', 31000, true), 'review');
  assert.equal(one({ id: 'c', name: 'Karam Brokkoli', prices: [30000], byWeight: true }, 'KAPUSTA BRUKLIN KG', 31000, true), 'review');
  assert.equal(one({ id: 'c', name: 'Prostokvashino kefir 1 L', prices: [15000] }, 'PROSTAKVASHA KEFIR 1L', 15500), 'review');
  assert.equal(one({ id: 'c', name: 'Doppi sok 1 L', prices: [15000] }, 'DUPPI SOK 1L', 15500), 'review');
  // a one-letter slip in a word that isn't the brand, beside the same brand
  assert.equal(one({ id: 'c', name: 'Roshen konfet Barbaris 1 kg', prices: [20000] }, 'ROSHEN KONFET PARBARES 1KG', 20500), 'review');
  assert.equal(one({ id: 'c', name: 'Asl Baraka pishloq Gauda 200 g', prices: [20000] }, 'ASL BARAKA PISHLOQ KAUTA 200G', 20500), 'review');
});

test('misspellings: the review says which words differ', () => {
  const m = new AutoMatcher([{ id: 'c', name: 'Doppi sok 1 L', prices: [15000] }]).find(['DUPPI SOK 1L'], 15500);
  assert.equal(m?.kind, 'review');
  assert.deepEqual(m?.diff, ['dupi', 'dopi']);
});

test('misspellings: a far price, another size or two different vegetables are not a slip', () => {
  assert.equal(one({ id: 'c', name: 'Pomidor', prices: [15000], byWeight: true }, 'Bodring', 15000, true), null);
  // a slip in the brand itself, with nothing else shared, is not enough
  assert.equal(one({ id: 'c', name: 'Gauda 200 g', prices: [20000] }, 'KAUTA 200G', 20000), null);
  // price 2x apart
  assert.equal(one({ id: 'c', name: 'Doppi sok 1 L', prices: [15000] }, 'DUPPI SOK 1L', 30000), null);
  // another size
  assert.equal(one({ id: 'c', name: 'Doppi sok 1 L', prices: [15000] }, 'DUPPI SOK 0,5L', 15000), null);
});

// ── 3. the card's name without its kind word ─────────────────────────────────

test("card without its kind word: 'Roziviy' / 'Pamidor roziviy', 'Shoda' / 'Pomidor Shoda' → review", () => {
  assert.equal(one({ id: 'c', name: 'Roziviy', prices: [18000], byWeight: true, category: 'MEVA_SABZAVOT' }, 'Pamidor roziviy', 19000, true), 'review');
  assert.equal(one({ id: 'c', name: 'Shoda', prices: [18000], byWeight: true, category: 'MEVA_SABZAVOT' }, 'OV. POMIDOR SHODA KG', 19000, true), 'review');
  assert.equal(one({ id: 'c', name: 'Musaffo', prices: [15000], category: 'SUT_TUXUM' }, 'Musaffo kefir', 15500), 'review');
});

test('card without its kind word: the word must be the kind the card\'s section sells', () => {
  // a card that names its own vegetable is another thing
  assert.equal(one({ id: 'c', name: 'Qizil karam', prices: [15000], byWeight: true, category: 'MEVA_SABZAVOT' }, 'Apelsin qizil', 15000, true), null);
  // "Shoda" filed among drinks: a vegetable word doesn't fit
  assert.equal(one({ id: 'c', name: 'Shoda', prices: [18000], byWeight: true, category: 'ICHIMLIK' }, 'OV. POMIDOR SHODA KG', 19000, true), null);
  // kefir doesn't fit a card filed among sweets
  assert.equal(one({ id: 'c', name: 'Musaffo', prices: [15000], category: 'SHIRINLIK_GAZAK' }, 'Musaffo kefir', 15500), null);
  // two words more: not this rule
  assert.equal(one({ id: 'c', name: 'Shoda', prices: [18000], byWeight: true, category: 'MEVA_SABZAVOT' }, 'Pomidor Shoda Turkiya', 19000, true), null);
});

// ── 4–7. names ───────────────────────────────────────────────────────────────

const uz = (name: string) => storeNameToUzbek(name);

test("green: tea → 'yashil choy', a colour → 'yashil', only produce greens → ko'kat", () => {
  assert.equal(greenReading('AMIR TEA ZELEN LISTOVOY CHAY'), 'tea');
  assert.equal(greenReading('OV. ZELEN'), 'greens');
  assert.equal(greenReading('Beryozovaya rosha zelenaya marka'), 'colour');
  assert.doesNotMatch(uz('AMIR TEA ZELEN LISTOVOY CHAY 100GR'), /ko'kat/i);
  assert.match(uz('AMIR TEA ZELEN LISTOVOY CHAY 100GR'), /yashil/);
  assert.equal(uz('ASAD ZELEN TEA'), 'Asad yashil tea');
  assert.equal(uz('LIPTON ZELENIY CHAY 25 PAK'), 'Lipton yashil choy 25 pak');
  assert.equal(uz('LIPTON ZELEN 25PAK'), 'Lipton yashil 25pak');
  assert.equal(uz('ZELYONYY CHAY AKBAR'), 'Yashil choy Akbar');
  assert.equal(uz('Зелёный чай Акбар'), 'Yashil choy Akbar');
  assert.equal(uz('Березовая роща зелёная марка 100г'), 'Berezovaya rosha yashil marka 100 g');
  assert.equal(translateProductName('Чай зеленый Lipton 25 шт').uzLatin, 'Yashil choy Lipton 25 dona');
  // produce greens keep ko'kat
  assert.equal(uz('OV. ZELEN'), "Ov. ko'kat");
  assert.equal(uz('ОВ.ЗЕЛЕН'), "Ov.ko'kat");
  assert.equal(uz('ZELEN SHIVIT'), "Ko'kat shivit");
  assert.equal(uz('ЗЕЛЕН УКРОП'), "Ko'kat shivit");
  // the Russian noun "зелень" stays greens where nothing says otherwise; a green lemon is green
  assert.equal(uz('Зелень Chensay'), "Ko'kat Chensay");
  assert.equal(uz('FR. LIMON ZELYONNIY SHT'), 'Fr. limon yashil dona');
});

test("green: a name that already says ko'kat in a tea or colour name is put right, produce keeps it", () => {
  assert.equal(fixGreenWord("Amir Tea ko'kat barg choy"), 'Amir Tea yashil barg choy');
  assert.equal(fixGreenWord("Asad ko'kat Tea"), 'Asad yashil Tea');
  assert.equal(fixGreenWord("Lipton Green ko'kat 25 pak"), 'Lipton Green yashil 25 pak');
  assert.equal(fixGreenWord("Beryozovaya Rosha ko'kat marka"), 'Beryozovaya Rosha yashil marka');
  assert.equal(fixGreenWord('Липтон кўкат чой'), 'Липтон яшил чой');
  assert.equal(fixGreenWord("Ko'kat ruchka"), 'Yashil ruchka');
  // a store's own "Ko'kat …" on a name that doesn't say what it is stays
  assert.equal(fixGreenWord("Ko'kat Miyata"), "Ko'kat Miyata");
  for (const n of ["Ko'kat", "Ov. ko'kat", "Ko'kat shivit", "Ko'kat qizilcha/lavlagi", "Ko'kat, sarimsoq, rediska", 'Кўкат']) assert.equal(fixGreenWord(n), n);
  assert.equal(translateProductName("Amir Tea ko'kat barg choy").uzLatin, 'Amir Tea yashil barg choy');
});

test("'Tuksiz' (smooth-skinned peach) stays tuksiz, never tuzsiz", () => {
  for (const n of ['FR ANJIR SHAFTOLI TUKSIZ KG', 'Anjir Shaftoli Tuksiz', 'АНЖИР ШАФТОЛИ ТУКСИЗ', 'ФР. ПЕРСИК ТУКСИЗ']) {
    const out = uz(n);
    assert.match(out, /tuksiz/i, n);
    assert.doesNotMatch(out, /tuzsiz/i, n);
  }
  const forms = buildProductNameForms(cleanProductName('Anjir Shaftoli Tuksiz'));
  assert.equal(forms.nameLatin, 'Anjir Shaftoli Tuksiz');
  assert.equal(forms.nameCyrillic, 'Анжир Шафтоли Туксиз');
});

test("'Rukla' (arugula) is rukola, not ruchka", () => {
  for (const n of ['RUKLA', 'OV. RUKLA', 'Рукла', 'ОВ. РУКЛА']) {
    const out = uz(n);
    assert.match(out, /rukola/i, n);
    assert.doesNotMatch(out, /ruchka|qo'l/i, n);
  }
  assert.equal(translateProductName(cleanProductName('Рукла')).uzCyrillic, 'Рукола');
});

test('pirojnoe in Cyrillic is «пирожное»', () => {
  assert.equal(toUzbekCyrillic('Pirojnoe'), 'Пирожное');
  assert.equal(toUzbekCyrillic('pirojnoe kartoshka'), 'пирожное картошка');
  assert.equal(translateProductName('Пирожное картошка 50г').uzCyrillic, 'Пирожное картошка 50 г');
  assert.equal(buildProductNameForms('PIROJNOE KARTOSHKA').nameCyrillic.toLowerCase(), 'пирожное картошка');
});
