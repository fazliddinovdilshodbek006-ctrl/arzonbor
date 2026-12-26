import test from 'node:test';
import assert from 'node:assert/strict';
import { AutoMatcher } from '../src/autoMatch.js';
import { SectionLearner } from '../src/sectionLearner.js';
import { classifyProduct, similarity } from '../src/importRules.js';
import { storeNameToUzbek } from '../src/storeName.js';

const base = new AutoMatcher([
  { id: 'cola', name: 'Coca-Cola 1 L', prices: [12000] },
  { id: 'zero', name: 'Coca-Cola Zero 1 L', prices: [12000] },
  { id: 'soap', name: 'Suyuq sovun Olivia 500 ml', prices: [12000] },
  { id: 'puree', name: 'Nestle olma pyuresi 90 g', prices: [10000] },
  { id: 'nestle2', name: 'Nestle kasha 200 g', prices: [20000] },
  { id: 'yogurt', name: 'Yogurt Danone 670 g', prices: [24000] },
  { id: 'cream', name: 'Prostokvashino smetana 300 g', prices: [15000] },
  { id: 'ariel', name: 'Kir yuvish kukuni Ariel 3 kg', prices: [75000] },
  ...['250 g', '400 g', '900 g', '6 kg'].flatMap((s, i) => [
    { id: `ar${i}`, name: `Kir yuvish kukuni Ariel ${s}`, prices: [9000 * (i + 1)] },
    { id: `ap${i}`, name: `Aprel kir yuvish kukuni ${s}`, prices: [9000 * (i + 1)] },
  ]),
]);
const kind = (name: string, price: number) => {
  const m = base.find([name, storeNameToUzbek(name)], price);
  return m ? `${m.kind}:${m.productId}` : null;
};

test('auto match: same brand, size and price in another script', () => {
  assert.equal(kind('кока кола 1л', 12500), 'same:cola');
  assert.equal(kind('сметана Простоквашино 300г', 15500), 'same:cream');
});
test('auto match: another flavour shares the card, never the product', () => {
  assert.equal(kind('жидкое мыло Olivia магнолия 500мл', 13000), 'flavour:soap');
  assert.equal(kind('йогурт Danone малина 670г', 25000), 'flavour:yogurt');
  assert.equal(kind('кока кола zero 1л', 12000), 'same:zero');
});
test('auto match: another size, kind or brand is another product', () => {
  assert.equal(kind('йогурт Danone 270г', 24000), null);
  assert.equal(kind('шоколад Nestle 90г', 10000), null);
  assert.equal(kind('Aprel kir yuvish kukuni 3 kg', 75000), null);
});
test('auto match: one name, clearly different price waits for a person', () => {
  assert.equal(kind('йогурт Danone 670г', 34000), 'same:yogurt');
  assert.equal(kind('йогурт Danone 670г', 48000), 'price:yogurt');
});

test('store names: Russian, misspelt and glued names come out in Uzbek Latin', () => {
  assert.equal(storeNameToUzbek('мороженое пломбир 80г'), 'Muzqaymoq plombir 80 g');
  assert.equal(storeNameToUzbek('кондиционер для белья перос 1л').startsWith('Kir konditsioneri'), true);
  assert.match(storeNameToUzbek('туалетная вода Avon 45мл'), /^Atir suvi Avon 45 ml$/);
  assert.match(storeNameToUzbek('напиток соса сола 0,5мл'), /Coca-Cola 0,5 L$/);
  assert.doesNotMatch(storeNameToUzbek('сухарики флинт1 абракадабра 100г'), /[а-яё]/i);
});

test('sections: learnt from the catalogue, not guessed', () => {
  const L = new SectionLearner([
    ...['Zorro kofe 100 g', 'Zorro kofe klassik', 'Zorro espresso'].map((n) => ({ names: [n], section: 'ICHIMLIK' as const })),
    ...['Pufik salfetka', 'Pufik shampun', 'Pufik sovun'].map((n) => ({ names: [n], section: 'GIGIYENA' as const })),
  ]);
  assert.equal(L.decide('уйинчок мошина', classifyProduct('уйинчок мошина')), 'OYINCHOQLAR');
  assert.equal(L.decide('печенье лимонное', null), 'SHIRINLIK_GAZAK');
  assert.equal(L.decide('бррр', null), null);
});

test('similarity: the fast comparison equals the plain one', () => {
  const plain = (a: string, b: string) => {
    let p = new Array(b.length + 1).fill(0);
    for (const x of a) {
      const c = new Array(b.length + 1).fill(0);
      for (let j = 1; j <= b.length; j++) c[j] = x === b[j - 1] ? p[j - 1] + 1 : Math.max(p[j], c[j - 1]);
      p = c;
    }
    return a.length + b.length ? (200 * p[b.length]) / (a.length + b.length) : 100;
  };
  let seed = 7;
  const rnd = (n: number) => (seed = (seed * 16807) % 2147483647) % n;
  for (let i = 0; i < 3000; i++) {
    const s = () => Array.from({ length: rnd(90) }, () => 'abcde '[rnd(6)]).join('');
    const a = s();
    const b = s();
    assert.equal(similarity(a, b), plain(a, b));
  }
});
