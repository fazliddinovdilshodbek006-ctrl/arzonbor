import test from 'node:test';
import assert from 'node:assert/strict';
import { AutoMatcher } from '../src/autoMatch.js';
import { MatchIndex, importKey, matchParts, packsCompare } from '../src/importRules.js';
import { storeNameToUzbek } from '../src/storeName.js';
import { getDefaultDictionary } from '../src/index.js';
import { planNewRows, type CatalogueRow } from '../../../apps/api/src/import/autoPlan.js';

// The owner's rule: a package said on one name only is no difference (brand and size decide, the
// price is checked as before); both names saying different packages is another product — a person
// looks, it is never joined straight away.
const auto = (card: string, row: string, price = 7000, cardPrice = price) => {
  const m = new AutoMatcher([{ id: 'x', name: card, prices: [cardPrice] }]).find([row, storeNameToUzbek(row)], price);
  return m ? m.kind : null;
};
const index = (card: string, row: string, price = 7000) => new MatchIndex([{ id: 'x', name: card, prices: [price] }]).find([row, storeNameToUzbek(row)], price)?.verdict ?? null;

test('a package on one name only: one product', () => {
  assert.equal(auto('Coca-Cola 0,5 L', 'Coca-Cola, PET butilka 0,5 L'), 'same');
  assert.equal(auto('Coca-Cola, PET butilka 0,5 L', 'Coca-Cola 0,5 L'), 'same');
  assert.equal(auto('Fanta banka 0,33 L', 'Fanta 0,33 L'), 'same');
  assert.equal(auto('Fanta 0,33 L', 'Fanta banka 0,33 L'), 'same');
  assert.equal(auto('Coca-Cola 0,5 L', 'Кока-Кола бут. 0,5 л'), 'same');
  assert.equal(auto('Coca-Cola 0,5 L', 'Coca-cola 0,5 л пл.бут'), 'same');
  assert.equal(auto('Coca-Cola 0,33 L', 'Coca-Cola temir banka 0,33 L'), 'same');
  assert.equal(auto('Nestle sut 1 L', 'Nestle sut 1 L korobka'), 'same');
  assert.equal(auto('Lipton choy 100 g', 'Lipton choy 100 g pachka'), 'same');
  assert.equal(auto("Bonduelle no'xat 400 g", "Bonduelle no'xat 400 g bankali"), 'same');
  assert.equal(auto('Kaymak 200 g', 'Kaymak 200 g stakan'), 'same');
  assert.equal(index('Coca-Cola 0,5 L', 'Coca-Cola, PET butilka 0,5 L'), 'same');
  assert.equal(index('Fanta banka 0,33 L', 'Fanta 0,33 L'), 'same');
});

test('a package on one name only: the price check still holds', () => {
  assert.equal(auto('Coca-Cola 0,5 L', 'Coca-Cola, PET butilka 0,5 L', 14000, 7000), 'price');
});

test('both names say the package and it differs: a person decides, never one product', () => {
  assert.equal(auto('Coca-Cola shisha 0,5 L', 'Coca-Cola banka 0,5 L'), 'review');
  assert.equal(auto('Coca-Cola shisha 0,5 L', 'Coca-Cola PET 0,5 L'), 'review');
  // "butilka" alone doesn't say glass or plastic
  assert.equal(auto('Coca-Cola, PET butilka 0,5 L', 'Coca-Cola butilka 0,5 L'), 'review');
  assert.equal(index('Coca-Cola shisha 0,5 L', 'Coca-Cola banka 0,5 L'), 'unsure');
  assert.match(String(new AutoMatcher([{ id: 'x', name: 'Coca-Cola shisha 0,5 L', prices: [7000] }]).find(['Coca-Cola banka 0,5 L'], 7000)?.diff), /shisha/);
  // the same package said two ways is the same
  assert.equal(auto('Fanta banka 0,33 L', 'Fanta ж/б 0,33 L'), 'same');
  assert.equal(auto('Coca-Cola PET 0,5 L', 'Coca-Cola plastik butilka 0,5 L'), 'same');
});

test('package words: what the name says about its pack', () => {
  const p = (s: string) => matchParts(importKey(s)).packs;
  assert.equal(p('Coca-Cola, PET butilka 0,5 L'), 'pet');
  assert.equal(p('Bodring shisha banka 1 L'), 'glass');
  assert.equal(p('Fanta 0,33 L bankada'), 'can');
  assert.equal(p('Coca-Cola 0,5 L butilka'), 'bottle');
  assert.equal(p('Coca-Cola 0,5 L'), null);
  // a container first in the name is the product itself
  assert.deepEqual(matchParts(importKey('Paket mayka 30x50')).words.includes('paket'), true);
  assert.equal(packsCompare(null, 'pet'), 'one');
  assert.equal(packsCompare('glass', 'can'), 'differ');
});

test('a plain name goes to the plain card, a PET one to the PET card, when both are there', () => {
  const m = new AutoMatcher([
    { id: 'glass', name: 'Coca-Cola shisha 0,5 L', prices: [7000] },
    { id: 'plain', name: 'Coca-Cola 0,5 L', prices: [7000] },
    { id: 'pet', name: 'Coca-Cola PET 0,5 L', prices: [7000] },
  ]);
  assert.equal(m.find(['Coca-Cola 0,5 L'], 7000)?.productId, 'plain');
  assert.equal(m.find(['Coca-Cola plastik butilka 0,5 L'], 7000)?.productId, 'pet');
  assert.equal(m.find(['Coca-Cola 0,5 L shishada'], 7000)?.productId, 'glass');
});

test('import: a plain name never makes a second plain product on a card that has one', () => {
  const row = (id: string, name: string, label: string | null, amount: number): CatalogueRow => ({
    id, name, nameOriginal: null, nameLatin: name, nameCyrillic: null, nameRu: null, category: 'ICHIMLIK', familyId: 'F', variantLabel: label, prices: [{ amount, storeId: 's1' }],
  });
  const cat = [row('plain', 'Coca-Cola 0,5 L', null, 7000), row('van', 'Coca-Cola Vanil 0,5 L', 'Vanil', 12000)];
  const run = (name: string, price: number) => {
    const dto = { review: [], linked: [], created: [], unknown: [], held: [], skipped: 0 } as unknown as Parameters<typeof planNewRows>[0];
    const res = planNewRows(dto, [{ code: 'c1', name, price, byWeight: false }], cat, {
      storeId: 's2', brands: [], dict: getDefaultDictionary(), choices: {}, ownProducts: new Set(), joined: new Set(), seenNames: new Set(), barcodeOf: () => undefined,
    });
    return { dto: dto as unknown as { review: Array<{ productId?: string; why: string }>; linked: Array<{ productId: string }> }, res };
  };
  // the PET bottle joins the plain product
  assert.equal(run('Coca-Cola, PET butilka 0,5 L', 7200).dto.linked[0]?.productId, 'plain');
  // near the Vanil price, far from the plain one: held against the plain product, not a new plain card
  const far = run('Coca-Cola 0,5 L', 12500);
  assert.equal(far.res.created.length, 0);
  assert.equal(far.dto.review[0]?.productId, 'plain');
  // a real flavour still joins the card
  assert.equal(run('Coca-Cola Cherry 0,5 L', 7000).res.created[0]?.familyId, 'F');
});
