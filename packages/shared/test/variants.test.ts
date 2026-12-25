import test from 'node:test';
import assert from 'node:assert/strict';
import { variantNames } from '../src/variants.js';

test('Dinay: one title, flavours as labels, plain one has none', () => {
  const v = variantNames(['Dinay 0,33 L', "Dinay nok ta'mli ichimlik 0,33 l", "Dinay anor ta'mli, temir bankada 0,33 L", "Dinay multifrukt ta'mli, temir bankada 0,33 L"]);
  assert.equal(v.title, 'Dinay 0,33 L');
  assert.deepEqual(v.labels, [null, 'Nok', 'Anor', 'Multifrukt']);
});

test('no plain one: the shared words make the title', () => {
  const v = variantNames(['Madad Malina 3 L', 'Madad Multi 3 L', "Madad olxo'ri 3 L"]);
  assert.equal(v.title, 'Madad 3 L');
  assert.deepEqual(v.labels, ['Malina', 'Multi', "Olxo'ri"]);
});

test('Cyrillic names', () => {
  const v = variantNames(['Динай 0,5 л', 'Динай олма таъмли 0,5 л']);
  assert.equal(v.title, 'Динай 0,5 л');
  assert.deepEqual(v.labels, [null, 'Олма']);
});

test('decimals stay whole and a pack size never becomes a label', () => {
  const v = variantNames(["Lactel sariyog' 82,5% 400 g", "Lactel tabiiy sariyog' 82,5% 400 g"]);
  assert.equal(v.title, "Lactel sariyog' 82,5% 400 g");
  assert.deepEqual(v.labels, [null, 'Tabiiy']);
});

test('the same name twice gives the same (empty) label', () => {
  assert.deepEqual(variantNames(['Kinder Bueno 43 g', 'Kinder Bueno 43 g']).labels, [null, null]);
});

test('a brand in the other script is still the brand; "onor" is anor', () => {
  const v = variantNames(['Dinay 0,33 л', 'Dinay Нок таъмли 0,33 л', 'Динай Онор Банишний 0,33 л']);
  assert.deepEqual(v.labels, [null, 'Нок', 'Анор']);
});

test('the kind of drink stays in the title when all share it', () => {
  assert.equal(variantNames(['Kanz Bexi sharbat 3 L', 'Kanz Shaftoli sharbat 3 L']).title, 'Kanz sharbat 3 L');
});
