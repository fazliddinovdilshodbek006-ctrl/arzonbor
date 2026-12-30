/**
 * Latin ↔ Cyrillic rules for product names. Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildProductNameForms, parseProductSize, toUzbekCyrillic, toUzbekLatin } from '../src/script.js';

const toCyr: Array<[string, string]> = [
  ['Guruch', 'Гуруч'],
  ["O'simlik yog'i", 'Ўсимлик ёғи'],
  ['O‘simlik yog‘i', 'Ўсимлик ёғи'],
  ['Oʻsimlik yogʻi', 'Ўсимлик ёғи'],
  ['O`simlik yog`i', 'Ўсимлик ёғи'],
  ['O’simlik yog’i', 'Ўсимлик ёғи'],
  ['Shakar', 'Шакар'],
  ['Choy', 'Чой'],
  ['Qatiq', 'Қатиқ'],
  ['Xurmo', 'Хурмо'],
  ['Hosil', 'Ҳосил'],
  ['Yelim', 'Елим'],
  ['Yog‘urt', 'Ёғурт'],
  ['Yo‘l', 'Йўл'],
  ["yo'q", 'йўқ'],
  ['Yangi', 'Янги'],
  ['Yulduz', 'Юлдуз'],
  ['Elektr', 'Электр'],
  ['Poeziya', 'Поэзия'],
  ["Ma'danli suv", 'Маъданли сув'],
  ["San'at", 'Санъат'],
  ["Is'hoq", 'Исҳоқ'],
  ['Ishoq', 'Исҳоқ'],
  ['Podyezd', 'Подъезд'],
  ['Sement', 'Цемент'],
  ['Sirka', 'Сирка'], // vinegar, not цирк
  ['Pitsa', 'Пицца'],
  ['Motsarella', 'Моцарелла'],
  ['Geolokatsiya', 'Геолокация'],
  ['Pechenye', 'Печенье'],
  ['Ketsa', 'Кетса'],
  ['GURUCH', 'ГУРУЧ'],
  ['Mol go‘shti 1 kg', 'Мол гўшти 1 кг'],
  ['Sut 1 L', 'Сут 1 л'],
  ['Yogurt 200gr', 'Йогурт 200 г'],
  ['Telegram’dagi', 'Телеграмдаги'],
];

for (const [lat, cyr] of toCyr) {
  test(`lotin → kirill: ${lat}`, () => assert.equal(toUzbekCyrillic(lat), cyr));
}

const toLat: Array<[string, string]> = [
  ['Гуруч', 'Guruch'],
  ['Ўсимлик ёғи', "O'simlik yog'i"],
  ['Қатиқ', 'Qatiq'],
  ['Ҳурмо', 'Hurmo'],
  ['Хурмо', 'Xurmo'],
  ['Елим', 'Yelim'],
  ['Сметана', 'Smetana'],
  ['Электр', 'Elektr'],
  ['Маъданли', "Ma'danli"],
  ['Подъезд', 'Podyezd'],
  ['Исҳоқ', "Is'hoq"],
  ['Цемент', 'Sement'],
  ['Моцарелла', 'Motsarella'],
  ['Пицца', 'Pitsa'],
  ['Печенье', 'Pechenye'],
  ['Бульон', 'Bulyon'],
  ['Йўғурт', "Yo'g'urt"],
  ['Джинн', 'Jinn'],
  ['Сыр', 'Sir'],
  ['ШОКОЛАД', 'SHOKOLAD'],
  ['Сут 1л', "Sut 1 L"],
  ['Шакар 500 гр', 'Shakar 500 g'],
];

for (const [cyr, lat] of toLat) {
  test(`kirill → lotin: ${cyr}`, () => assert.equal(toUzbekLatin(cyr), lat));
}

test('brands keep their spelling in mixed names', () => {
  assert.equal(toUzbekCyrillic('Snickers сутли 48 g'), 'Snickers сутли 48 г');
  assert.equal(toUzbekCyrillic('Alpro бодомли 1 L'), 'Alpro бодомли 1 л');
});

test('foreign words in Latin names are written as they are read', () => {
  assert.equal(toUzbekCyrillic('Coca-Cola 1,5 L'), 'Кока-Кола 1,5 л');
  assert.equal(toUzbekCyrillic('Air Fresh'), 'Эйр Фреш');
  assert.equal(toUzbekCyrillic('Wellnax okean'), 'Велнакс океан');
  assert.equal(toUzbekCyrillic('Colorex 1 L'), 'Колорекс 1 л'); // not in the list: letter by letter
  assert.equal(toUzbekCyrillic('LED lampa 16 W'), 'LED лампа 16 W'); // acronyms stay
});

test('Latin/Cyrillic look-alike letters inside one word are fixed', () => {
  assert.equal(toUzbekLatin('Плавленый cыр'), 'Plavleniy sir'); // Latin "c" in сыр
});

test('quotes are not read as tutuq belgisi', () => {
  assert.equal(toUzbekCyrillic("Choy 'Qora'"), "Чой 'Қора'");
});

test('pack sizes', () => {
  assert.deepEqual(parseProductSize('Guruch 1 kg'), { value: 1000, unit: 'g' });
  assert.deepEqual(parseProductSize('Sut 0,5 L'), { value: 500, unit: 'ml' });
  assert.deepEqual(parseProductSize('Сок 1л'), { value: 1000, unit: 'ml' });
  assert.deepEqual(parseProductSize('Tuxum 10 dona'), { value: 10, unit: 'dona' });
  assert.deepEqual(parseProductSize('Печенье 200 гр'), { value: 200, unit: 'g' });
  assert.equal(parseProductSize('Смесь 12x300 g'), null); // multipack: left for a person
  assert.equal(parseProductSize('Паста 400 g300 g'), null); // two sizes: left for a person
  assert.equal(parseProductSize('Non buxanka'), null);
});

test('review reasons', () => {
  assert.deepEqual(buildProductNameForms('Масло сливочное 82,5% 200 г').reviewReasons, ['russian']);
  assert.ok(buildProductNameForms('Ketsa').reviewReasons.includes('ts_ambiguous'));
  assert.deepEqual(buildProductNameForms('Guruch Lazer 1 kg').reviewReasons, []);
  assert.deepEqual(buildProductNameForms('Ўсимлик ёғи 1 л').reviewReasons, []);
  assert.ok(buildProductNameForms('Jalapeno Turşu 640 g').reviewReasons.includes('unknown_letters'));
});

test('owner exceptions override the rules', () => {
  assert.equal(toUzbekCyrillic('Silindr'), 'Цилиндр');
  assert.equal(toUzbekCyrillic('Sarimsoq', [['sarimsoq', 'саримсоқ']]), 'Саримсоқ');
  assert.equal(toUzbekCyrillic('Kanyon', [['kanyon', 'каньон']]), 'Каньон');
});

test('the store name itself is never changed', () => {
  const original = 'O‘simlik  yog‘i, 1л';
  const copy = original.slice();
  buildProductNameForms(original);
  assert.equal(original, copy);
});
