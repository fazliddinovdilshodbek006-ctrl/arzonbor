/**
 * Store file import: name tidying, sections and finding the same product in
 * another store's list. Made-up names in the style of real till exports.
 * Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { MatchIndex, classifyProduct, cleanProductName, importKey } from '../src/importRules.js';

test('importKey folds script and spelling', () => {
  assert.equal(importKey('Сникерс'), importKey('Snickers'));
  assert.equal(importKey("yog'"), importKey('ёғ'));
  assert.equal(importKey('Qatiq'), importKey('Катик'));
});

test('cleanProductName tidies till names', () => {
  assert.equal(cleanProductName('NA_Молоко сгущенное 1000гр'), 'Молоко сгущённое 1000 g');
  assert.equal(cleanProductName('HARIBO ФРУКТОВЫЙ МАРМЕЛАД 80 Г'), 'Haribo фруктовый мармелад 80 g');
  assert.equal(cleanProductName('Pistalet nabor'), 'Pistolet nabor');
  assert.equal(cleanProductName('Горчитца'), 'Горчица');
  assert.equal(cleanProductName('печенье - Ulker - Albeni 72г'), 'Печенье Ulker Albeni 72 g');
  assert.equal(cleanProductName('Махеевь провансаль 630 г'), 'Махеевъ провансаль 630 g');
});

test('classifyProduct: sections and non-groceries', () => {
  const sec = (n: string, kg = false) => classifyProduct(n, kg)?.section;
  assert.equal(sec('Кефир Musaffo 1% 1000 g'), 'SUT_TUXUM');
  assert.equal(sec('Coca-Cola 1,5 l'), 'ICHIMLIK');
  assert.equal(sec('Shokolad Alpen Gold 90 g'), 'SHIRINLIK_GAZAK');
  assert.equal(sec('Kolbasa doktorskaya'), 'GOSHT_KOLBASA');
  assert.equal(sec('Olma qizil', true), 'MEVA_SABZAVOT');
  assert.equal(sec('Persil kir yuvish kukuni 3 kg'), 'MAISHIY_KIMYO');
  assert.equal(sec('Non baton'), 'NON');
  for (const n of ['Velosiped bolalar', 'Kabel USB Type-C', 'Daftar 48 varaq', 'Lego 103']) {
    assert.equal(classifyProduct(n)?.group, 'excluded', n);
  }
  assert.equal(classifyProduct('Buri'), null);
});

const catalogue = new MatchIndex([
  { id: 'pepsi15', name: 'Pepsi, ПЭТ бутилка 1,5 L', prices: [9000] },
  { id: 'gubka', name: 'Gupka', prices: [10000] },
  { id: 'gubkadush', name: 'Gupka dush', prices: [12000] },
  { id: 'huggies-boy', name: "Huggies o'g'il bolalar uchun 5, 15 dona", prices: [95000] },
  { id: 'krember', name: 'Krember, шоколад таъмли ёғли қиём 300 г', prices: [14000] },
  { id: 'vim5l', name: 'Vim gel 5 l', prices: [40000] },
]);
const same = (name: string, price: number) => {
  const m = catalogue.find([name], price);
  return m?.verdict === 'same' ? m.productId : null;
};

test('matching: same product written differently', () => {
  assert.equal(same('PEPSI пэт бутилка 1.5л', 9500), 'pepsi15');
  assert.equal(same('Pepsi 1500 ml', 9000), 'pepsi15');
  assert.equal(same('Krember, шоколад таъмли ёғли қиём билан, металл пакет 300 г', 13000), 'krember');
});

test('matching: different size, purpose, gender or unit stays apart', () => {
  assert.equal(same('Pepsi 1 L', 7000), null);
  assert.equal(same('Gupka', 10000), 'gubka');
  assert.equal(same('Gupka dush', 12000), 'gubkadush');
  assert.equal(same("Huggies qiz bolalar uchun 5, 15 dona", 95000), null);
  assert.equal(same('Vim gel 5 kg', 40000), null);
});

const drinks = new MatchIndex([
  { id: 'fanta05', name: 'Fanta 0,5 L', prices: [7000] },
  { id: 'fanta-can05', name: 'FANTA, Orange алюминий банка 0,5 л', prices: [35000] },
  { id: 'fanta-glass033', name: 'Fanta, шиша бутилка 0,33 L', prices: [35000] },
  { id: 'fanta-lemon033', name: 'Fanta, Lemon 0,33 L', prices: [13000] },
  { id: 'fanta-anor045', name: 'Fanta Anor алюминий банка 0,45 L', prices: [10000] },
  { id: 'bliss-sok', name: 'Bliss SOK 1 L', prices: [14000] },
  { id: 'malina', name: 'Malina', prices: [28000] },
  { id: 'apelsin', name: 'Apelsin kg', prices: [20000] },
]);
const sameDrink = (name: string, price: number) => {
  const m = drinks.find([name], price);
  return m?.verdict === 'same' ? m.productId : null;
};

test('matching: flavour words in any language, and the brand default flavour', () => {
  // plain Fanta is the orange one; orange = apelsin; "ширин", "Vitamin C" don't matter
  assert.equal(sameDrink('Fanta, Fanta Orange Vitamin C ширин, ПЭТ бутилка 0,5 l', 7000), 'fanta05');
  assert.equal(sameDrink('Fanta apelsin, C vitaminli, PET butilkada 0,5 L', 7000), 'fanta05');
  assert.equal(sameDrink('Fanta limonli 0,33 l', 13000), 'fanta-lemon033');
  assert.equal(sameDrink('Fanta anor, temir bankada 0,45 L', 10000), 'fanta-anor045');
  // another flavour is another product
  assert.equal(sameDrink('Fanta grape 0,5 l', 7000), null);
  assert.equal(sameDrink('Fanta 0,33 l', 13000), null);
});

test('matching: plastic, glass and can of one drink are different products', () => {
  assert.equal(sameDrink('Fanta temir banka 0,5 l', 35000), 'fanta-can05');
  assert.equal(sameDrink('Fanta PET 0,5 l', 35000), null);
  assert.equal(sameDrink('Fanta plastik 0,33 l', 35000), null);
  assert.equal(sameDrink('Fanta shisha 0,33 l', 35000), 'fanta-glass033');
});

test('matching: tea is not juice, a flavoured biscuit is not the fruit', () => {
  assert.equal(sameDrink('Bliss choy 1 L', 14000), null);
  assert.equal(sameDrink('Malinali pechenye', 28000), null);
  assert.equal(sameDrink('Apelsin', 20000), 'apelsin');
});

test('sections: non-drinks that used to land among drinks', () => {
  const sec = (n: string) => classifyProduct(n)?.section;
  assert.equal(sec('Hayat, восточный закат Hayat пэт флакон 400 ml'), 'MAISHIY_KIMYO');
  assert.equal(sec('Romantika havo tozalagich, kapuchino 300 ml'), 'MAISHIY_KIMYO');
  assert.equal(sec('Zolotoy kakao'), 'YORMA_DON');
  assert.equal(sec('Какао порошок классик 80 g'), 'YORMA_DON');
  assert.equal(sec('Pulpy evkaliptli saqich'), 'SHIRINLIK_GAZAK');
  assert.equal(sec('Molli yogurt, multifrukt 285 g'), 'SUT_TUXUM');
  assert.equal(sec('Slaboda масло 5 L'), 'YORMA_DON');
  // still drinks
  assert.equal(sec('Nesquik какао 420 g'), 'ICHIMLIK');
  assert.equal(sec('Fanta, ичимлик, шиша идиш 0,25 L'), 'ICHIMLIK');
});

test('matching: white onion is not green onion, caffeine-free is not plain', () => {
  const idx = new MatchIndex([
    { id: 'kok', name: "Ko'k piyoz", prices: [20000] },
    { id: 'zero', name: 'Coca-Cola Zero 0,33 L', prices: [8000] },
  ]);
  assert.notEqual(idx.find(['Piyoz oq kg'], 20000)?.verdict, 'same');
  assert.notEqual(idx.find(['Coca-Cola Zero Caffeine алюминий банка 0,33 l'], 8000)?.verdict, 'same');
});

test('MatchIndex: one product written another way (Vodiy Market, Dec 2026)', () => {
  const index = new MatchIndex([
    { id: 'coca', name: 'Coca-Cola газланган ширин пэт бутилка 0,5 L', prices: [7000] },
    { id: 'kofe', name: 'КОФЕ ЧЕРНАЯ КАРТА 95Г', names: ['Qahva qora karta 95 g'], prices: [48000] },
    { id: 'sting', name: 'Sting, алюминий банка 0.449 L', prices: [8000] },
    { id: 'magnat', name: 'Quddus Magnat 100gr', prices: [6000] },
    { id: 'family', name: 'Family ПЭТ бутилка 10 л', prices: [11000] },
    { id: 'dadu', name: 'Dadu muzqaymoq 110 g', prices: [7000] },
    { id: 'grizli', name: 'Grizli 50 g', prices: [7000] },
  ]);
  const same = (name: string, price: number) => {
    const m = index.find([name], price);
    return m?.verdict === 'same' ? m.productId : null;
  };
  // brand spelt as it sounds
  assert.equal(same('Koka Cola 0.5 L', 7000), 'coca');
  assert.equal(same('Femili 10.0 L', 10000), 'family');
  // Uzbek name meets the Russian one through the product's translated form
  assert.equal(same('Qahva qora karta 95 g', 48000), 'kofe');
  // grams and millilitres are one size
  assert.equal(same('Sting 449 g', 8000), 'sting');
  // word order
  assert.equal(same('Dadu 110 g muzqaymoq', 7000), 'dadu');
  // only one name gives the size: same at a close price, not at a far one
  assert.equal(same('Magnat', 6000), 'magnat');
  assert.equal(same('Magnat', 9000), null);
  // a different size stays a different product
  assert.equal(same('Grizli 85 g', 8000), null);
});

test('MatchIndex: doubtful pairs go to review, the closest whole name wins (Dec 2026)', () => {
  const index = new MatchIndex([
    { id: 'vim', name: 'Vim 5 l', prices: [60000] },
    { id: 'qulupnay', name: 'Qulupnay', prices: [30000] },
    { id: 'jshort', name: "Johnson's детский шампунь 200 ml", prices: [32000] },
    { id: 'jlong', name: "Шампунь детский Johnson's Baby с экстрактом Ромашки", prices: [32000] },
    { id: 'lazzat', name: 'Lazzat', prices: [15000] },
    { id: 'yog', name: "Yog' 1ltr", prices: [22000] },
    { id: 'fruto', name: "FrutoNyanya bo'tqa 200 g", prices: [32000] },
  ]);
  const m = (name: string, price: number) => index.find([name], price);
  // kilograms against litres in a big pack are never joined by themselves
  assert.notEqual(m('Vim gel 5 kg', 60000)?.verdict, 'same');
  // a flavour word alone is not a product
  assert.notEqual(m('Qulupnay 30 g', 30000)?.verdict, 'same');
  // the card with the very same name, not a shorter one that also shares words
  assert.equal(m("Шампунь детский Johnson's Baby с экстрактом Ромашки", 32000)?.productId, 'jlong');
  // one shared word is a lead, never proof
  assert.equal(m('Kolbasa Lazzat', 15000)?.verdict, 'unsure');
  // "1ltr" is one litre; a glued brand is the same brand
  assert.equal(m("Yog' 1 L", 22000)?.verdict, 'same');
  assert.equal(m("Bo'tqa fruto nyanya 200 g", 30000)?.productId, 'fruto');
});

test('MatchIndex: Zero is its own drink (Koka Cola 0.5 L z, Dec 2026)', () => {
  const index = new MatchIndex([
    { id: 'plain', name: 'Coca-Cola газланган ширин пэт бутилка 0,5 L', prices: [7000] },
    { id: 'zero', name: 'Coca-Cola Zero 0,5 L', prices: [8000] },
    { id: 'elma', name: 'Салфетки Elma Z 200 dona', prices: [14000] },
  ]);
  const m = (name: string, price: number) => index.find([name], price);
  // a lone "z" after the volume is Zero: never the plain bottle, the Zero one when there is one
  assert.notEqual(m('Koka Cola 0.5 L z', 8000)?.productId === 'plain' && m('Koka Cola 0.5 L z', 8000)?.verdict === 'same', true);
  assert.equal(m('Koka Cola 0.5 L z', 8000)?.productId, 'zero');
  assert.equal(m('Koka Cola 0.5 L z', 8000)?.verdict, 'same');
  assert.equal(m('Кока-Кола без сахара 0,5 л', 8000)?.productId, 'zero');
  // only the plain card in the base: Zero goes to review, not joined
  const plainOnly = new MatchIndex([{ id: 'plain', name: 'Coca-Cola газланган ширин пэт бутилка 0,5 L', prices: [7000] }]);
  assert.equal(plainOnly.find(['Koka Cola 0.5 L z'], 8000)?.verdict, 'unsure');
  assert.equal(plainOnly.find(['Coca-Cola Light 0,5 L'], 7000)?.verdict, 'unsure');
  // "z banka" is the tin can, not Zero: never the glass bottle
  const sh = new MatchIndex([{ id: 'sh', name: 'Koka Cola 0.25 sh shisha', prices: [7000] }]);
  assert.notEqual(sh.find(['Koka Cola 0.25 z banka'], 7000)?.verdict, 'same');
  // "Z" in a name without litres is not Zero
  assert.equal(m('Elma Z 200 dona', 14000)?.productId, 'elma');
});
