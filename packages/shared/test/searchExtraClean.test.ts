/**
 * Extra search words name the product itself, not its neighbours on the shelf.
 * Extras copied from the live catalogue (Dec 31 2026).
 * Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cleanSearchExtra } from '../src/searchExtraClean.js';
import { buildSearchKey, scoreSearchMatch, searchTokens } from '../src/search.js';

const greens = (cyr: string, latin: string) => `${cyr} ko'katlar кўкатлар зелень greens ${latin} ko'kat укроп кинза`;

test('greens: basil, lettuce and coriander lose "укроп"; only coriander keeps "кинза"', () => {
  assert.equal(cleanSearchExtra(greens('райхон', 'rayxon'), ['Rayxon', 'Rayhon']), "райхон ko'katlar кўкатлар зелень greens rayxon ko'kat");
  assert.equal(cleanSearchExtra(greens('айзберг', 'ayzberg'), ['Ayzberg']), "айзберг ko'katlar кўкатлар зелень greens ayzberg ko'kat");
  assert.equal(cleanSearchExtra(greens('кашнич кг', 'kashnich kg'), ['Kashnich kg']), "кашнич кг ko'katlar кўкатлар зелень greens kashnich kg ko'kat кинза");
  // the dill card: its own name keeps "укроп"
  assert.equal(
    cleanSearchExtra("укроп ko'katlar кўкатлар зелень greens ukrop ko'kat кинза", ['Ukrop', 'Shivit']),
    "укроп ko'katlar кўкатлар зелень greens ukrop ko'kat",
  );
});

test('searching "ukrop" no longer finds basil, "kinza" no longer finds dill', () => {
  const basil = buildSearchKey(['Rayhon', cleanSearchExtra(greens('райхон', 'rayxon'), ['Rayxon'])]);
  const dill = buildSearchKey(['Shivit', cleanSearchExtra("укроп ko'katlar зелень greens ukrop ko'kat кинза", ['Ukrop'])]);
  assert.equal(scoreSearchMatch(basil, searchTokens('ukrop')), null);
  assert.equal(scoreSearchMatch(dill, searchTokens('kinza')), null);
  assert.notEqual(scoreSearchMatch(dill, searchTokens('ukrop')), null);
  assert.notEqual(scoreSearchMatch(basil, searchTokens("ko'kat")), null);
});

test('fruit, canned fish, nuts, tea: the shelf word stays, other items go', () => {
  assert.equal(
    cleanSearchExtra('ананас mevalar мевалар фрукты fruits meva клубника гранат персик', ['Ananas']),
    'ананас mevalar мевалар фрукты fruits meva',
  );
  assert.equal(
    cleanSearchExtra('шпроты baliq konservasi балиқ консерваси рыбные консервы canned fish konserva шпроты килька сардина тунец сельдь', ['Baltic Gold Shprot 270 g']),
    'шпроты baliq konservasi балиқ консерваси рыбные консервы canned fish konserva шпроты',
  );
  assert.equal(cleanSearchExtra('бодом кг орехи nuts арахис миндаль фисташки кешью', ['Bodom kg']), 'бодом кг орехи nuts миндаль');
  assert.equal(cleanSearchExtra("choy чой tea кўк qora 8810 qora pachka", ['Choy 8810. Qora pachka 1 kg']), 'choy чой tea qora 8810 qora pachka');
  assert.equal(cleanSearchExtra('choy чой tea кўк qora', ['Oolong Green Tea 125 g']), 'choy чой tea кўк');
});

test('rival kinds: a shampoo drops the soap words, a soap the shampoo words, a nameless one keeps both', () => {
  const extra = 'shampun шампунь shampoo бальзам balzam sovun совун мыло soap жидкое';
  assert.equal(cleanSearchExtra(extra, ['Dove shampun 200 ml']), 'shampun шампунь shampoo бальзам balzam');
  assert.equal(cleanSearchExtra(extra, ['Olivia oq sovun']), 'sovun совун мыло soap жидкое');
  assert.equal(cleanSearchExtra(extra, ['Absolut, ultra himoya, 90 g']), extra);
});

test('another cola does not get "Coca-Cola"; Coca-Cola keeps it', () => {
  const extra = 'kola кола cola coca-cola кока-кола кока coca';
  assert.equal(cleanSearchExtra(extra, ['Dream Cola 0,25 L']), 'kola кола cola');
  assert.equal(cleanSearchExtra(extra, ['Coca-Cola 1,5 L']), extra);
});

test('words outside a shelf list, and products of other shelves, stay as they are', () => {
  // peas & corn: "no'xat" here is the product's own type, not a legume list
  const peas = "no'xat va makkajo'xori konservasi нўхат ва маккажўхори консерваси canned peas & corn bonduelle фасоль";
  assert.equal(cleanSearchExtra(peas, ['Bonduelle, 400 g']), peas);
  assert.equal(cleanSearchExtra('pishloq пишлоқ сыр cheese', ['Alisa sir 200 g']), 'pishloq пишлоқ сыр cheese');
  assert.equal(cleanSearchExtra('', ['x']), '');
  // a word of the product's own name never goes
  assert.equal(cleanSearchExtra("chips чипс lays укроп кинза ko'kat", ['Lays укроп']), "chips чипс lays укроп ko'kat");
});
