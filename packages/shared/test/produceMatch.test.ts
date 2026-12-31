import test from 'node:test';
import assert from 'node:assert/strict';
import { AutoMatcher, unitHint } from '../src/autoMatch.js';
import { MatchIndex, importKey } from '../src/importRules.js';
import { storeNameToUzbek } from '../src/storeName.js';

// What another store already sells (names as the catalogue keeps them).
const base = new AutoMatcher([
  { id: 'pink', name: 'Pamidor roziviy', names: ['PAMIDOR ROZIVIY KG'], prices: [23000], byWeight: true },
  { id: 'dill', name: 'Shivit', names: ['Ukrop'], prices: [2000, 2000] },
  { id: 'cori', name: 'Kashnich', prices: [3000, 3000] },
  { id: 'cori-kg', name: 'Kashnich, kg', prices: [25000, 30000], byWeight: true },
  { id: 'basil', name: 'Rayhon', names: ['Rayxon'], prices: [2000, 2000, 3000] },
  { id: 'quince', name: 'Behi', prices: [25000, 24000], byWeight: true },
  { id: 'potato-kg', name: 'Kartoshka 1 kg', prices: [7000] },
  { id: 'onion-red', name: 'Qizil piyoz', prices: [10000, 11000], byWeight: true },
  { id: 'orange-iran', name: 'Apelsin Eron', prices: [17000], byWeight: true },
  { id: 'cola1', name: 'Coca-Cola 1 L', prices: [12000] },
  { id: 'butter', name: 'Saryog 1 kg', prices: [90000] },
  { id: 'soap', name: 'Мыло детское 160г', prices: [9000] },
]);
const kind = (name: string, price: number, byWeight = false) => {
  const m = base.find([name, storeNameToUzbek(name)], price, byWeight);
  return m ? `${m.kind}:${m.productId}` : null;
};

test('produce: word order, Russian and Uzbek, spelling — one product', () => {
  assert.equal(kind('Roziviy pamidor', 24000, true), 'same:pink');
  assert.equal(kind('помидор розовый', 22000, true), 'same:pink');
  assert.equal(kind('Ukrop', 2000), 'same:dill');
  assert.equal(kind('shivit', 2500), 'same:dill');
  assert.equal(kind('IKROP', 2000), 'same:dill');
  assert.equal(kind('кинза', 3000), 'same:cori');
  assert.equal(kind("Oshko'k", 3000), 'same:cori');
  assert.equal(kind('Rayhon bargi', 2000), 'same:basil');
  assert.equal(kind('базилик', 2000), 'same:basil');
});

test("produce: a till's section marks (OV., FR., ZELEN, KG) are not part of the name", () => {
  assert.equal(kind('OV. ZELEN RAYHON BARG', 2000), 'same:basil');
  assert.equal(kind('FR. BEHI KG', 26000, true), 'same:quince');
  assert.equal(kind('Rayxon', 2000), 'same:basil'); // a branch of the same chain: the same text
});

test('produce: by the kilo against by the piece or bunch is never one product', () => {
  assert.equal(kind('OV. ZELEN KASHNICH SHT', 28000), null); // a bunch, not the kilo
  // one name says "a bunch", the other doesn't say: likely, but a person checks
  const bunch = new AutoMatcher([{ id: 'figs', name: 'Gilos', prices: [62000] }]);
  assert.equal(bunch.find(['FR GILOSH PACK SHT'], 60000)?.kind, 'review');
  assert.equal(kind('Kartoshka 1 dona', 7000), null);
  assert.equal(unitHint(importKey('OV. ZELEN UKROP KG')), 'kg');
  assert.equal(unitHint(importKey('Kashnich bog\'')), 'pc');
  assert.equal(unitHint(importKey('Kartoshka 1 kg')), null);
});

test('produce: a grade or origin word apart → a person decides, never one card straight away', () => {
  assert.equal(kind('ROZIVI PAMIDOR YIRIK', 23000, true), 'review:pink');
  assert.match(String(base.find(['Kashnich mayda kg'], 26000, true)?.diff), /mayda/);
  assert.equal(kind('Apelsin Turkiya', 17000, true), null); // another country's oranges
  assert.equal(kind('Oq piyoz', 10000, true), null); // white against red onion
});

test('produce: the price is the last check', () => {
  assert.equal(kind('Ukrop', 2700), 'review:dill'); // 35% dearer: a person looks
  assert.equal(kind('Ukrop', 5000), 'price:dill'); // 2.5x: one name, clearly different price
  assert.equal(kind('Ukrop', 9000), null);
});

test('sizes and counts must agree exactly', () => {
  assert.equal(kind('Saryog 500 g', 45000), null);
  assert.equal(kind('Saryog 1000 g', 90000), 'same:butter');
  assert.equal(kind('Coca-Cola 1,5 L', 12000), null);
  assert.equal(kind('кока кола 1л', 12500), 'same:cola1');
});

test('unbranded goods with one kind and size: listed for a person, not joined', () => {
  assert.equal(kind('DETSKOE MILO 160 GR', 9500), 'review:soap');
});

test('a drink is never matched as fruit sold by the kilo', () => {
  const m = new AutoMatcher([{ id: 'peach', name: 'Shaftoli', prices: [15000] }]);
  assert.equal(m.find(['FR PERSIK NEKTAR KG'], 15000, true), null);
});

test('the review matcher (MatchIndex) folds the same words', () => {
  const ix = new MatchIndex([{ id: 'dill', name: 'Shivit', prices: [2000] }, { id: 'pink', name: 'Pamidor roziviy', prices: [23000] }]);
  assert.equal(ix.find(['Укроп'], 2000)?.productId, 'dill');
  assert.equal(ix.find(['помидор розовый'], 23000)?.productId, 'pink');
});
