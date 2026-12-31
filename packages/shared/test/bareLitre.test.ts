import test from 'node:test';
import assert from 'node:assert/strict';
import { AutoMatcher, BARE_NOTE, PIECE_WORDS, unitHint } from '../src/autoMatch.js';
import { MatchIndex, drinkSizes, importKey, nameSizes } from '../src/importRules.js';
import { finalProduct, mergedCodeTargets } from '../src/mergeChain.js';
import { getDefaultDictionary } from '../src/index.js';
import { planNewRows, type CatalogueRow } from '../../../apps/api/src/import/autoPlan.js';

// Till files often write a drink's size with no unit: "Coca-Cola 0,5", "0.5 ж/б", "Pepsi 1,5".
// On a drink a lone decimal 0.2–3.0 is litres; such a match is joined straight away only when the
// brand and every other word agree exactly and the price is within 30%, otherwise a person looks.

const sizes = (name: string, section?: string) => {
  const key = importKey(name);
  const r = drinkSizes(key, nameSizes(key), section);
  return { sizes: r.sizes.map((x) => (x.c ? { v: x.v, c: x.c } : { v: x.v })), bare: r.bare };
};

test('a drink: a bare decimal is litres', () => {
  assert.deepEqual(sizes('Coca-Cola 0,5'), { sizes: [{ v: '500', c: 'v' }], bare: true });
  assert.deepEqual(sizes('Pepsi 1,5'), { sizes: [{ v: '1500', c: 'v' }], bare: true });
  assert.deepEqual(sizes('Fanta 0.33'), { sizes: [{ v: '330', c: 'v' }], bare: true });
  assert.deepEqual(sizes('Кока-кола 0.5 ж/б'), { sizes: [{ v: '500', c: 'v' }], bare: true });
  // the row's section says drink even when the name doesn't
  assert.equal(sizes('Hydrolife 1,5', 'ICHIMLIK').bare, true);
  // bottled milk drinks
  assert.equal(sizes('Kefir Musaffo 0,9').bare, true);
  // fat % is not the size: only 0,9 is read as litres
  assert.deepEqual(sizes('Moloko 2,5% 0,9').sizes, [{ v: '2.5' }, { v: '900', c: 'v' }]);
});

test('not a drink, or not a bare decimal: nothing changes', () => {
  for (const n of ['Non 3500', 'Uzum 66-068', 'Choy Ahmad 95', "Oila yog'i 1,8", 'Coca-Cola 0,5 L', 'Coca-Cola 500 ml', 'Coca-Cola 5,5', 'Pepsi 2']) {
    assert.equal(sizes(n).bare, false, n);
  }
  assert.deepEqual(sizes('Non 3500').sizes, [{ v: '3500' }]);
  // two bare decimals: nothing sure
  assert.equal(sizes('Coca-Cola 0,5 1,5').bare, false);
});

const card = (id: string, name: string, price: number, category = 'ICHIMLIK') => ({ id, name, prices: [price], category });
const auto = (row: string, price: number, cat = [card('cc', 'Coca-Cola 0,5 L', 8000), card('pep', 'Pepsi 1,5 L', 14000)]) =>
  new AutoMatcher(cat).find([row], price);

test('auto: exact words and a close price join; anything less goes to the review list', () => {
  assert.equal(auto('Coca-Cola 0,5', 8200)?.kind, 'same');
  assert.equal(auto('COCA-COLA 0.5 ж/б', 8000)?.productId, 'cc');
  assert.equal(auto('COCA-COLA 0.5 ж/б', 8000)?.kind, 'same');
  assert.equal(auto('Pepsi 1,5', 14500)?.kind, 'same');
  // 36% dearer: a person looks
  const far = auto('Pepsi 1,5', 19000);
  assert.equal(far?.kind, 'review');
  assert.ok(far?.diff?.includes(BARE_NOTE));
  // a word more on one name: a person looks
  const more = auto('Fanta 0,5', 7000, [card('f', 'Fanta Exotic 0,5 L', 7000)]);
  assert.notEqual(more?.kind, 'same');
  // another flavour of the card is not joined to it straight away either
  const flav = auto('Coca-Cola Vanil 0,5', 8000, [card('cc', 'Coca-Cola 0,5 L', 8000), card('pep', 'Pepsi 0,5 L', 8000)]);
  assert.notEqual(flav?.kind, 'same');
  assert.notEqual(flav?.kind, 'flavour');
  // the units written on both: as before
  assert.equal(auto('Pepsi 1,5 L', 14000)?.kind, 'same');
  // the same bare way on both names: as before
  assert.equal(auto('Pepsi 1,5', 14000, [card('p', 'Pepsi 1,5', 14000)])?.kind, 'same');
});

test('auto: bare numbers in other goods are no size', () => {
  const cat = [card('n', 'Non 500 g', 3500, 'NON'), card('u', 'Uzum 1 kg', 20000, 'MEVA_SABZAVOT')];
  assert.equal(new AutoMatcher(cat).find(['Non 3,5'], 3500), null);
  assert.equal(new AutoMatcher([card('o', "Oila yog'i 1,8 L", 30000, 'YORMA_DON')]).find(["Oila yog'i 1,8"], 30000), null);
});

test('match index: exact joins, a far price is only unsure', () => {
  const ix = new MatchIndex([card('pep', 'Pepsi 1,5 L', 14000)]);
  assert.equal(ix.find(['Pepsi 1,5'], 14500)?.verdict, 'same');
  const far = ix.find(['Pepsi 1,5'], 19000);
  assert.equal(far?.verdict, 'unsure');
  assert.equal(far?.unsure, 'size');
  assert.equal(new MatchIndex([card('n', 'Non 500 g', 3500, 'NON')]).find(['Non 3,5'], 3500), null);
});

test('store import: the row goes to the review list, not a new card', () => {
  const row = (id: string, name: string, amount: number): CatalogueRow => ({
    id, name, nameOriginal: name, nameLatin: name, nameCyrillic: null, nameRu: null, category: 'ICHIMLIK', familyId: null, variantLabel: null, prices: [{ amount, storeId: 's1' }],
  });
  const run = (name: string, price: number) => {
    const dto = { review: [], linked: [], created: [], unknown: [], held: [], skipped: 0 } as unknown as Parameters<typeof planNewRows>[0];
    const res = planNewRows(dto, [{ code: 'c1', name, price, byWeight: false }], [row('pep', 'Pepsi 1,5 L', 14000)], {
      storeId: 's2', brands: [], dict: getDefaultDictionary(), choices: {}, ownProducts: new Set(), joined: new Set(), seenNames: new Set(), barcodeOf: () => undefined,
    });
    return { dto: dto as unknown as { review: Array<{ productId?: string }>; linked: Array<{ productId: string }> }, res };
  };
  assert.equal(run('Pepsi 1,5', 14200).dto.linked[0]?.productId, 'pep');
  const far = run('Pepsi 1,5', 19000);
  assert.equal(far.res.created.length, 0);
  assert.equal(far.dto.review[0]?.productId, 'pep');
});

test('sold by the piece: "pachka" and the other words, folded as names are', () => {
  for (const w of PIECE_WORDS) assert.equal(importKey(w), w, w);
  assert.equal(importKey('pachka'), 'paka');
  for (const n of ['Ukrop pachka', 'Укроп пачка', 'Banan vakuum', 'Rayhon upakovka', "Shivit bog'", 'Pomidor sht']) assert.equal(unitHint(importKey(n)), 'pc', n);
  assert.equal(unitHint(importKey('Pomidor kg')), 'kg');
  // "10 pachka" is a size, not a way of selling
  assert.equal(unitHint(importKey('Choy 10 pachka')), null);
});

test('a merged-away code points to the card that stands now', () => {
  const live = new Set(['B', 'C']);
  const exists = (id: string) => live.has(id);
  assert.equal(finalProduct('B', new Map(), exists), 'B');
  // A was merged into X, X later into C
  assert.equal(finalProduct('X', new Map([['X', 'C']]), exists), 'C');
  assert.equal(finalProduct('X', new Map([['X', 'Y'], ['Y', 'B']]), exists), 'B');
  // the chain ends at a product that is gone, or loops
  assert.equal(finalProduct('X', new Map([['X', 'Y']]), exists), null);
  assert.equal(finalProduct('X', new Map([['X', 'Y'], ['Y', 'X']]), exists), null);
  const targets = mergedCodeTargets(
    [
      { code: '101', intoId: 'B' },
      { code: '102', intoId: 'X' },
      { code: '103', intoId: 'Z' },
    ],
    new Map([['X', 'C']]),
    exists,
  );
  assert.deepEqual([...targets], [['101', 'B'], ['102', 'C']]);
});
