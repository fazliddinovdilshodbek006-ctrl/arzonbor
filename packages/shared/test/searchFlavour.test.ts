/**
 * "A flavour word is not the product": the owner's own cases. Names, sections
 * and families copied from the live catalogue (Dec 31 2026); the search is
 * run the way GET /products/search runs it.
 * Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildSearchKey, scoreSearchMatch, searchTokens } from '../src/search.js';
import { liStem, queryForms, rankByFlavour } from '../src/searchFlavour.js';

interface P {
  name: string;
  nameRu?: string | null;
  brand?: string | null;
  category: string;
  variantLabel?: string | null;
  familyName?: string | null;
  searchExtra?: string;
  storeCount: number;
  searchKey: string;
}

const p = (name: string, category: string, storeCount = 1, more: Partial<Omit<P, 'name' | 'category' | 'searchKey'>> & { extra?: string } = {}): P => ({
  name,
  category,
  storeCount,
  ...more,
  searchExtra: more.extra ?? '',
  searchKey: buildSearchKey([name, more.nameRu, more.extra]),
});

const catalogue: P[] = [
  // kartoshka
  p('Yangi kartoshka, kg', 'MEVA_SABZAVOT', 4, { nameRu: 'Свежий картофель кг' }),
  p('Kartoshka Nanay', 'MEVA_SABZAVOT', 3, { nameRu: 'Картофель Nanay' }),
  p("Lay's tabiiy kartoshka chipsi 70 g", 'SHIRINLIK_GAZAK', 9, { brand: "Lay's", familyName: "Lay's chipsi 70 g", variantLabel: 'Tabiiy kartoshka', extra: 'lays чипсы из натурального картофеля 70г' }),
  p("Lay's chili va laym ta'mli kartoshka chipsi 125 g", 'SHIRINLIK_GAZAK', 3, { brand: "Lay's", nameRu: 'Чипсы картоф. Лейс Чили и Лайм 125 г' }),
  p('Grizzly kartoshka chipsi, tubusda 130 g', 'SHIRINLIK_GAZAK', 3),
  p('Mirax kartoshka chips 160 g', 'SHIRINLIK_GAZAK', 2, { extra: 'mirax potato chips 160 gr' }),
  p('Yashkino kartoshka, kg', 'SHIRINLIK_GAZAK', 4, { nameRu: 'Yawkino картофель кг' }),
  p('Kartoshka Hroom 70 g', 'SHIRINLIK_GAZAK', 4),
  p('Kartoshka pirojnoe', 'NON', 1),
  p('Somsa kartoshkali', 'NON', 1),
  p('Magic Spice kartoshka kraxmali 50 g', 'YORMA_DON', 3),
  p('Rollton ziravor kartoshka uchun 70 g', 'YORMA_DON', 2, { brand: 'Rollton', extra: 'rollton priprava dlya kartofel 70gr' }),
  p('Santa bremor seledochka k kartoshka 350 g', 'GOSHT_KOLBASA', 2),
  // sarimsoq
  p('Sarimsoq', 'MEVA_SABZAVOT', 4, { nameRu: 'Чеснок' }),
  p("Sarimsoq, yog'li", 'MEVA_SABZAVOT', 2),
  p("Flint sarimsoq va piyoz ta'mli 60 g", 'SHIRINLIK_GAZAK', 5, { brand: 'Flint', familyName: 'Flint 60 g', variantLabel: 'Sarimsoq va piyoz' }),
  p('Suxariki Flint sarimsoq', 'SHIRINLIK_GAZAK', 2, { nameRu: 'Сухарики Флинт чеснок' }),
  p('Suxariki Grizzon Kroutons sarimsoq 30 g', 'SHIRINLIK_GAZAK', 2, { familyName: 'Grizzon Kroutons 30 g', variantLabel: 'Sarimsoq Grenki', extra: 'сухарики grizzon kroutons чеснок 30г гренки' }),
  p('Grenki sarimsoq 100 g', 'SHIRINLIK_GAZAK', 2, { extra: 'greenki chesnok 100g' }),
  p('Veranda chili sousi, sarimsoq va qalampirli 190 ml', 'YORMA_DON', 2, { nameRu: 'Veranda соус чили чеснок и перец 190 мл' }),
  p('Ketshup Picnic sarimsoqli 500 g', 'YORMA_DON', 3, { brand: 'Picnic' }),
  p('Heinz Ketchup S Chesnokom I Pryanostyami 320 g', 'YORMA_DON', 2, { brand: 'Heinz', extra: 'sarimsoq' }),
  p('Shampun fati sarimsoqli 800 ml', 'GIGIYENA', 1, { familyName: 'Shampun fati 800 ml', variantLabel: 'Sarimsoqli' }),
  p('Eritilgan pishloq Cream Cheese sarimsoq 400 g', 'SUT_TUXUM', 2, { familyName: 'Eritilgan pishloq Cream Cheese 400 g', variantLabel: 'Sarimsoq' }),
  p('Sarimsoq kukuni 50 g', 'YORMA_DON', 2),
  p('Quritilgan sarimsoq 30 g', 'YORMA_DON', 1, { extra: 'ziravorlar специи' }),
  p('Piyoz', 'MEVA_SABZAVOT', 6, { nameRu: 'Лук' }),
  p("Lay's sarimsoq 150 g", 'SHIRINLIK_GAZAK', 6, { brand: "Lay's", familyName: "Lay's 150 g", variantLabel: 'Sarimsoq' }),
  p("Lay's pishloqli 150 g", 'SHIRINLIK_GAZAK', 6, { brand: "Lay's", familyName: "Lay's 150 g", variantLabel: 'Pishloq' }),
  // pomidor
  p('Roziviy pomidor', 'MEVA_SABZAVOT', 8),
  p('Pomidor', 'MEVA_SABZAVOT', 7, { nameRu: 'Помидор' }),
  p('Toshkent pomidori', 'MEVA_SABZAVOT', 2),
  p("Bars pomidor sousidagi butun Boltiq kilkasi 250 g", 'GOSHT_KOLBASA', 7, { nameRu: 'Килька Барс балтийская неразделанная в томатном соусе, 250 г' }),
  p('Tanho pomidor ketchupi 330 g', 'YORMA_DON', 8, { brand: 'Tanho', familyName: 'Tanho ketchup 330 g', variantLabel: 'Pomidor' }),
  p('Pomidor pastasi Bahor 500 g', 'YORMA_DON', 3),
  // olma, banan
  p('Olma Golden', 'MEVA_SABZAVOT', 5),
  p('Baxmal olma', 'MEVA_SABZAVOT', 4, { nameRu: 'Baxmal яблоко' }),
  p('Sok Sochnaya dolina olma banan', 'ICHIMLIK', 3),
  p('Sochnaya Dolina olma sharbati 1 L', 'ICHIMLIK', 9, { familyName: 'Sochnaya Dolina sharbati 1 L', variantLabel: 'Olma' }),
  p('Quritilgan olma 200 g', 'SHIRINLIK_GAZAK', 1),
  p('Olmali pirog', 'NON', 1),
  p('Banan', 'MEVA_SABZAVOT', 8, { nameRu: 'Банан' }),
  p('Yurtim banan 0,5 L', 'ICHIMLIK', 7, { familyName: 'Yurtim 0,5 L', variantLabel: 'Banan' }),
  p('Barni biskvit pirojnoe bananli 150 g', 'SHIRINLIK_GAZAK', 5, { familyName: 'Barni biskvit pirojnoe 150 g', variantLabel: 'Bananli' }),
  p('Mimister Banan 100 g', 'SHIRINLIK_GAZAK', 3),
  p('Van Vantsi Keks 330 g Banan-Mango', 'SHIRINLIK_GAZAK', 3),
  p('Sutli kokteyl Nesquik banan 2% 1 L', 'SUT_TUXUM', 3, { brand: 'Nesquik' }),
  p('Chupa Chups konfet banan', 'SHIRINLIK_GAZAK', 9, { brand: 'Chupa Chups' }),
  p('Bebeto marmelad banan', 'SHIRINLIK_GAZAK', 9, { brand: 'Bebeto' }),
  p('Mentos saqich banan', 'SHIRINLIK_GAZAK', 9, { brand: 'Mentos' }),
  p('Fruto Nyanya bolalar uchun etli banan sharbati 200 ml', 'BOLALAR', 3),
  // sut
  p('Lactel sut 3,2% 1 L', 'SUT_TUXUM', 8, { brand: 'Lactel', nameRu: 'Лактель молоко 3,2% 1 л' }),
  p('Musaffo sut 3,2% 950 ml', 'SUT_TUXUM', 5, { nameRu: 'Мусаффо молоко 3,2% 950 мл' }),
  p('Krafers korov sut', 'SHIRINLIK_GAZAK', 2, { extra: 'краферс коров молоко pechenye печенье cookies' }),
  p("Krember shakarli eritilgan sut ta'mi bilan", 'SHIRINLIK_GAZAK', 2),
  p('Safo sut muzqaymoq', 'SHIRINLIK_GAZAK', 2),
  p('Alpen Gold sutli shokolad 85 g', 'SHIRINLIK_GAZAK', 6, { brand: 'Alpen Gold' }),
  p('Nutrilak bolalar suti 350 g', 'BOLALAR', 3, { brand: 'Nutrilak' }),
  p('Sadaf sut smetana 20%', 'SUT_TUXUM', 2),
  p('Bolalar uchun tish pastasi 50 ml', 'BOLALAR', 3),
  p('Bolalar suti 400 g', 'BOLALAR', 2),
  // other searches must stay as they were
  p("Lipton ko'k choy 25 paket", 'ICHIMLIK', 6, { brand: 'Lipton', familyName: 'Lipton choy 25 paket', variantLabel: "Ko'k" }),
  p('Artek vafli 200 g', 'SHIRINLIK_GAZAK', 3),
];

/** GET /products/search, minus the database: candidates, flavour fit, then fit and store count. */
function search(query: string): string[] {
  const tokens = searchTokens(query);
  const stems = tokens.map((t) => queryForms(t).at(-1)!);
  const found = catalogue.filter((x) => (scoreSearchMatch(x.searchKey, tokens) ?? scoreSearchMatch(x.searchKey, stems)) !== null);
  const fit = rankByFlavour(found, tokens);
  const kept = found.some((x) => fit.get(x)! > 0) ? found.filter((x) => fit.get(x)! > 0) : found;
  return kept.sort((a, b) => fit.get(b)! - fit.get(a)! || b.storeCount - a.storeCount).map((x) => x.name);
}

const without = (list: string[], names: string[]) => names.filter((n) => list.includes(n));

test('"-li" words and their stems', () => {
  assert.equal(liStem('kartoshkali'), 'kartoshka');
  assert.equal(liStem('sarimsokli'), 'sarimsok');
  assert.equal(liStem('ichimlik'), null);
  assert.equal(liStem('li'), null);
  assert.deepEqual(queryForms('sarimsokli'), ['sarimsokli', 'sarimsok']);
  assert.deepEqual(queryForms('sutli'), ['sutli']);
});

test('"kartoshka": potatoes, not potato chips; the pastry stays, lower', () => {
  const r = search('kartoshka');
  assert.deepEqual(r.slice(0, 2), ['Yangi kartoshka, kg', 'Kartoshka Nanay']);
  assert.deepEqual(
    without(r, [
      "Lay's tabiiy kartoshka chipsi 70 g",
      "Lay's chili va laym ta'mli kartoshka chipsi 125 g",
      'Grizzly kartoshka chipsi, tubusda 130 g',
      'Mirax kartoshka chips 160 g',
      'Yashkino kartoshka, kg',
      'Somsa kartoshkali',
      'Magic Spice kartoshka kraxmali 50 g',
      'Santa bremor seledochka k kartoshka 350 g',
    ]),
    [],
  );
  assert.ok(r.includes('Kartoshka pirojnoe'));
  // spice "for potatoes" is a potato-related form: kept, after the potatoes
  assert.ok(r.indexOf('Rollton ziravor kartoshka uchun 70 g') > 1);
});

test('"sarimsoq": garlic and garlic spice, no croutons, chips, ketchup or shampoo', () => {
  const r = search('sarimsoq');
  assert.deepEqual(r.slice(0, 2), ['Sarimsoq', "Sarimsoq, yog'li"]);
  assert.deepEqual(r.slice(2).sort(), ['Quritilgan sarimsoq 30 g', 'Sarimsoq kukuni 50 g'].sort());
});

test('"lays sarimsoqli": Lay\'s with garlic', () => {
  assert.deepEqual(search('lays sarimsoqli'), ["Lay's sarimsoq 150 g"]);
  assert.deepEqual(search("Lay's sarimsoq"), ["Lay's sarimsoq 150 g"]);
});

test('"sarimsoqli" typed on purpose: garlic-flavoured goods first', () => {
  const r = search('sarimsoqli');
  assert.ok(r.indexOf('Ketshup Picnic sarimsoqli 500 g') < r.indexOf('Sarimsoq'));
  assert.ok(r.includes("Lay's sarimsoq 150 g"));
});

test('"pomidor": tomatoes and tomato paste, no ketchup or canned fish', () => {
  const r = search('pomidor');
  assert.deepEqual(r.slice(0, 3), ['Roziviy pomidor', 'Pomidor', 'Toshkent pomidori']);
  assert.deepEqual(r.slice(3), ['Pomidor pastasi Bahor 500 g']);
});

test('"olma" and "banan": the fruit, not juices or cakes with that flavour', () => {
  assert.deepEqual(search('olma'), ['Olma Golden', 'Baxmal olma', 'Quritilgan olma 200 g']);
  // many sweets and drinks end with "banan"; the fruit still decides (baby juice stays, after it)
  assert.deepEqual(search('banan'), ['Banan', 'Fruto Nyanya bolalar uchun etli banan sharbati 200 ml']);
});

test('"sut": milk (and baby milk), not milk chocolate, biscuits or ice cream', () => {
  const r = search('sut');
  assert.deepEqual(r.slice(0, 2), ['Lactel sut 3,2% 1 L', 'Musaffo sut 3,2% 950 ml']);
  assert.ok(r.includes('Nutrilak bolalar suti 350 g'));
  assert.deepEqual(without(r, ['Krafers korov sut', "Krember shakarli eritilgan sut ta'mi bilan", 'Safo sut muzqaymoq', 'Alpen Gold sutli shokolad 85 g']), []);
});

test('a flavour word alone in another search: "piyoz", "pishloq"', () => {
  assert.deepEqual(search('piyoz'), ['Piyoz']);
  const cheese = search('pishloq');
  assert.ok(cheese.includes('Eritilgan pishloq Cream Cheese sarimsoq 400 g'));
  assert.ok(!cheese.includes("Lay's pishloqli 150 g"));
});

test('kinds and brands still find their own products', () => {
  assert.ok(search('chips').includes("Lay's tabiiy kartoshka chipsi 70 g"));
  assert.ok(search('lays').includes("Lay's tabiiy kartoshka chipsi 70 g"));
  assert.deepEqual(search('choy'), ["Lipton ko'k choy 25 paket"]);
  assert.deepEqual(search('vafli'), ['Artek vafli 200 g']);
  // "uchun" (for kids) is who it's for, not a flavour
  assert.ok(search('bolalar').includes('Bolalar uchun tish pastasi 50 ml'));
  assert.ok(search('ketchup').includes('Tanho pomidor ketchupi 330 g'));
  // a family's variantLabel that names the kind ("Sarimsoq Grenki") is not only a flavour
  assert.ok(search('grenki').includes('Suxariki Grizzon Kroutons sarimsoq 30 g'));
});
