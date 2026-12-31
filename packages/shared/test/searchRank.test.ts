/**
 * "The searched thing first": milk before biscuits for "sut", meat before
 * chuchvara for "go'sht". Made-up products shaped like the store imports
 * (name + `searchExtra` holding other spellings and the product type).
 * Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { productTypeWords, rankByType } from '../src/searchRank.js';
import { searchTokens } from '../src/search.js';

const p = (name: string, searchExtra: string) => ({ name, searchExtra });

const catalogue = [
  p('Lactel sut 1 L 3,2%', 'лактел сут 1 л sut сут молоко milk'),
  p('Musaffo sut 950 ml', 'мусаффо сут 950 мл sut сут молоко milk'),
  p('Молоко Nestle 1 L', 'молоко nestle sut сут молоко milk'),
  p('Krafers korov sut', 'краферс коров молоко pechenye печенье cookies biscuit'),
  p('Krember shakarli eritilgan sut ta\'mi bilan', 'крембер pechenye печенье cookies'),
  p('Sadaf sut smetana 20%', 'садаф сут сметана smetana сметана sour cream'),
  p('Safo sut muzqaymoq', 'сафо сут музқаймоқ muzqaymoq мороженое ice cream'),
  p('Zayka 8,5%', 'зайка quyultirilgan sut сгущенка sgushyonka condensed milk'),
  p("Mol go'shti kg", "мол гўшти go'sht гўшт мясо meat говядина beef"),
  p("Qo'y go'shti kg", "қўй гўшти go'sht гўшт мясо meat баранина"),
  p("Chuchvara go'sht 500 g", 'чучвара chuchvara пельмени dumplings'),
  p("Kolbasa Doktorskaya go'shtli", 'колбаса kolbasa колбаса sausage'),
  p('Qo\'lda qo\'shilgan sut', ''),
];

function ranked(query: string) {
  const tokens = searchTokens(query);
  const r = rankByType(catalogue, tokens);
  return (level: 0 | 1 | 2) => catalogue.filter((x) => r.get(x) === level).map((x) => x.name);
}

test('type words leave out the name itself', () => {
  const words = productTypeWords(catalogue[3]);
  assert.ok(words.has('pechene'));
  for (const w of ['krafers', 'korov', 'sut']) assert.ok(!words.has(w), w);
});

test('"sut": milk is the main match, biscuits and smetana are not', () => {
  const at = ranked('sut');
  assert.deepEqual(at(2).sort(), ['Lactel sut 1 L 3,2%', 'Musaffo sut 950 ml', 'Молоко Nestle 1 L'].sort());
  // "коров молоко" in its other spelling looks like a type word, so the biscuits
  // only drop to "mentions it"; the search leaves them out altogether
  // (sut is only in another section's name there: see searchFlavour.test.ts).
  assert.ok(!at(2).includes('Krafers korov sut'));
  assert.ok(at(0).includes('Sadaf sut smetana 20%'));
  assert.ok(at(0).includes('Safo sut muzqaymoq'));
  // condensed milk is a kind of milk — between the two
  assert.ok(at(1).includes('Zayka 8,5%'));
  // nothing known about its type → not pushed down
  assert.ok(at(1).includes("Qo'lda qo'shilgan sut"));
});

test('Russian query finds the same main matches', () => {
  const at = ranked('молоко');
  assert.ok(at(2).includes('Lactel sut 1 L 3,2%'));
  assert.ok(!at(2).includes('Krafers korov sut'));
});

test('"go\'sht": meat first, chuchvara and kolbasa after', () => {
  const at = ranked("go'sht");
  assert.deepEqual(at(2).sort(), ["Mol go'shti kg", "Qo'y go'shti kg"].sort());
  assert.ok(at(0).includes("Chuchvara go'sht 500 g"));
  assert.ok(at(0).includes("Kolbasa Doktorskaya go'shtli"));
});

test('"cola": the Coca-Cola brand is a main match, like other colas', () => {
  const cokes = [
    { name: 'Coca-Cola, ПЭТ бутилка 2 L', brand: 'Coca-Cola', searchExtra: 'кока-кола, пэт бутилка 2 л kola кола cola coca-cola' },
    { name: 'Pepsi 330 ml', brand: 'Pepsi', searchExtra: 'kola pepsi 330ml' },
    { name: 'Krafers kola pechenye', brand: null, searchExtra: 'краферс pechenye печенье cookies' },
  ];
  const r = rankByType(cokes, searchTokens('cola'));
  assert.equal(r.get(cokes[0]), 2);
  assert.equal(r.get(cokes[1]), 2);
});
