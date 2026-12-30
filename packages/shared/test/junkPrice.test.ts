import { test } from 'node:test';
import assert from 'node:assert/strict';
import { JUNK_PRICE_MAX, PLACEHOLDER_PRICES, REAL_PRICE_FILTER, isJunkPrice, junkPriceReason } from '../src/junkPrice.js';

test('zero, negative and tiny prices are junk', () => {
  for (const p of [0, -5, 1, 86, 99, NaN, Infinity]) assert.equal(isJunkPrice(p), true, String(p));
});

test('rows of nines from 99 999 up are junk', () => {
  for (const p of [99_999, 999_990, 999_999, 9_999_990, 9_999_999, 99_999_999]) assert.equal(isJunkPrice(p), true, String(p));
});

test('ordinary prices stay, including small nines and prices that only look like nines', () => {
  for (const p of [100, 150, 199, 200, 500, 99_990, 990, 999, 9_990, 9_999, 12_500, 19_990, 89_990, 98_990, 99_900, 109_990, 199_990, 990_000, 999_000, 1_999_990, 2_000_000, JUNK_PRICE_MAX]) {
    assert.equal(isJunkPrice(p), false, String(p));
  }
});

test('over 50 million is junk', () => {
  assert.equal(isJunkPrice(JUNK_PRICE_MAX + 1), true);
});

test('the database filter list holds every nines placeholder under the upper limit', () => {
  const nines: number[] = [];
  for (let digits = 5; digits <= 8; digits += 1) {
    const all9 = Number('9'.repeat(digits));
    for (const p of [all9 - 9, all9]) if (isJunkPrice(p) && p <= JUNK_PRICE_MAX) nines.push(p);
  }
  assert.deepEqual([...PLACEHOLDER_PRICES].sort((a, b) => a - b), nines.sort((a, b) => a - b));
  for (const p of PLACEHOLDER_PRICES) assert.equal(isJunkPrice(p), true);
  assert.deepEqual(REAL_PRICE_FILTER.notIn, [...PLACEHOLDER_PRICES]);
});

test('reasons are given in plain words', () => {
  assert.equal(junkPriceReason(12_000), null);
  assert.match(junkPriceReason(86)!, /past/);
  assert.match(junkPriceReason(999_999)!, /soxta/);
  assert.match(junkPriceReason(0)!, /yo'q/);
});
