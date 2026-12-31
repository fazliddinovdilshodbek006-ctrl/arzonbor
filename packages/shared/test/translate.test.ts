/**
 * Russian ↔ Uzbek product name translation. Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { compileDictionary, translateProductName as t, agreeAdjective } from '../src/translate.js';

const cases: Array<[string, { uz?: string | null; cyr?: string | null; ru?: string | null; brand?: string | null }]> = [
  // the owner's examples: brand stays, product words are translated
  ['Масло сливочное 7 Утра 82,5% 200 г', { uz: "Sariyog' 7 Utra 82,5% 200 g", cyr: 'Сариёғ 7 Утра 82,5% 200 г', brand: '7 Utra' }],
  ['Samara osh tuzi', { uz: 'Samara osh tuzi', cyr: 'Самара ош тузи', ru: 'Самара поваренная соль', brand: 'Samara' }],
  // a name that isn't in the brand list stays as written in the Russian name
  ['Pishloq Gollandiya 200 g', { ru: 'Сыр Gollandiya 200 г' }],
  // Russian adjective after the noun → before it in Uzbek
  ['Сыр плавленый President 400 g', { uz: 'Eritilgan pishloq President 400 g', ru: 'Сыр плавленый Президент 400 г', brand: 'President' }],
  ['Сок яблочный 1 л', { uz: 'Olmali sharbat 1 L', ru: 'Сок яблочный 1 л' }],
  ['Чай зеленый Lipton 25 шт', { uz: 'Yashil choy Lipton 25 dona', cyr: 'Яшил чой Липтон 25 дона' }],
  // Russian prepositions → Uzbek postpositions
  ['Йогурт со вкусом клубники 2,5% 100 г', { uz: "Qulupnay ta'mli yogurt 2,5% 100 g" }],
  ['Шоколад молочный с орехами Alpen Gold 90 g', { uz: "Yong'oq bilan sutli shokolad Alpen Gold 90 g", brand: 'Alpen Gold' }],
  ['Килька в томатном соусе', { uz: 'Tomat sousida kilka' }],
  ['Шампунь для волос Dove 400 мл', { uz: 'Sochlar uchun shampun Dove 400 ml' }],
  ['Жевательная резинка без сахара', { uz: 'Shakarsiz saqich' }],
  // Uzbek → Russian, with case forms and adjective agreement
  ["Yashkino qulupnay ta'mli yogurt 200 g", { uz: "Yashkino qulupnay ta'mli yogurt 200 g", ru: 'Яшкино йогурт со вкусом клубники 200 г' }],
  ['Snickers сутли 48 g', { ru: 'Сникерс молочный 48 г', cyr: 'Сникерс сутли 48 г' }],
  ['Мол гўшти юмшоқ 1 кг', { ru: 'Говядина мягкая 1 кг' }],
  ['Guruch Lazer 1 kg', { ru: 'Рис Лазер 1 кг' }],
  ['Рис Лазер 1кг', { uz: 'Guruch Lazer 1 kg' }],
  ['Tuxum 10 ta', { ru: 'Яйца 10 шт' }],
  // fixes found in the sample
  ['Сосиска варёная Ro\'zmetov 400 g', { uz: "Qaynatilgan sosiska Ro'zmetov 400 g", ru: 'Сосиска варёная Рузметов 400 г' }],
  ['Уксус яблочный 6% с/б 250 ml', { uz: 'Olmali sirka 6% s/b 250 ml' }],
  ['Ermak кора без соли 150 g', { uz: 'Ermak kora tuzsiz 150 g' }],
  ["Кўк чой лимон ва асал таъмли пэт бутилка 0,5 L", { ru: 'Зеленый чай со вкусом лимона и меда пэт бутылка 0,5 л' }],
  ['Ovsyaniy Pechenye 5 zlakov', { ru: null }],
  ['Чай Curtis Earl grey 25 пакетиков', { ru: 'Чай Кертис Earl grey 25 пакетиков' }],
  // nothing is guessed: unknown or ambiguous words stop the translation
  ['Масло 1 л', { uz: null }],
  ['Печенье с непонятным словом', { uz: null }],
  ['Yashkino shokoladli jem bilan', { ru: null }], // would need "с шоколадным джемом"
];

for (const [name, want] of cases) {
  test(`tarjima: ${name}`, () => {
    const r = t(name);
    if ('uz' in want) assert.equal(r.uzLatin, want.uz);
    if ('cyr' in want) assert.equal(r.uzCyrillic, want.cyr);
    if ('ru' in want) assert.equal(r.ru, want.ru);
    if ('brand' in want) assert.equal(r.brand?.latin ?? null, want.brand);
  });
}

test('the original name is never changed', () => {
  const name = 'Масло сливочное 7 Утра 82,5% 200 г';
  const copy = name.slice();
  t(name);
  assert.equal(name, copy);
});

test('Russian word typed in Latin letters', () => {
  assert.equal(t('Kilka v tomatnom souse').uzLatin, 'Kilka tomat sousida');
});

test('owner dictionary entries win, and can switch built-in ones off', () => {
  const dict = compileDictionary({ terms: [{ ru: 'масло', uz: "sariyog'" }] });
  assert.equal(t('Масло 1 л', dict).uzLatin, "Sariyog' 1 L");
  const off = compileDictionary({ disabledRu: ['сыр'] });
  assert.equal(t('Сыр 200 г', off).uzLatin, null);
});

test('owner brands', () => {
  const dict = compileDictionary({ brands: [{ latin: 'Bonfetti', cyrillic: 'Бонфетти' }] });
  assert.equal(t('Bonfetti печенье 200 г', dict).ru, 'Бонфетти печенье 200 г');
  assert.equal(t('Bonfetti печенье 200 г', dict).uzCyrillic, 'Бонфетти печенье 200 г');
});

test('search words cover both languages', () => {
  const w = t('Масло сливочное 7 Утра 82,5% 200 г').searchWords;
  assert.ok(w.includes("sariyog'") && w.includes('масло сливочное') && w.includes('7 Утра'));
});

test('Russian adjective agreement', () => {
  assert.equal(agreeAdjective('молочный', 'f'), 'молочная');
  assert.equal(agreeAdjective('молочный', 'n'), 'молочное');
  assert.equal(agreeAdjective('молочный', 'p'), 'молочные');
  assert.equal(agreeAdjective('мягкий', 'f'), 'мягкая');
  assert.equal(agreeAdjective('свежий', 'n'), 'свежее');
  assert.equal(agreeAdjective('русский', 'p'), 'русские');
});

test('Latin words that only look Russian are not translated', () => {
  assert.match(t('Akfa LED lampa 18 W').uzLatin ?? '', /LED lampa/);
  assert.doesNotMatch(t('Podvodka MAC').uzLatin ?? '', /ko'knor/);
  assert.doesNotMatch(t('Novax jilet 3X').uzLatin ?? '', /Gillette/);
});
