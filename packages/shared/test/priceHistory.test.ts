import { test } from 'node:test';
import assert from 'node:assert/strict';
import { averagePriceSteps, priceSteps } from '../src/priceChange.js';

const d = (day: number) => new Date(Date.UTC(2026, 11, day)).toISOString();

test('priceSteps folds repeats, sorts by date and compares each step with the one before', () => {
  const steps = priceSteps(
    [
      { amount: 13500, startedAt: d(12) },
      { amount: 14000, startedAt: d(1) },
      { amount: 14000, startedAt: d(5) }, // same price again: not a change
      { amount: 13000, startedAt: d(16) },
    ],
    { amount: 13000, since: d(16) },
  );
  assert.deepEqual(
    steps.map((s) => [s.amount, s.startedAt.slice(0, 10), s.change?.direction ?? null, s.change?.amount ?? null, s.change?.percent ?? null]),
    [
      [14000, '2026-12-01', null, null, null],
      [13500, '2026-12-12', 'down', 500, 3.6],
      [13000, '2026-12-16', 'down', 500, 3.7],
    ],
  );
});

test('priceSteps adds the current price when the history does not end on it', () => {
  const steps = priceSteps([{ amount: 15000, startedAt: d(1) }], { amount: 16000, since: d(10) });
  assert.equal(steps.length, 2);
  assert.deepEqual(steps[1].change, { direction: 'up', amount: 1000, percent: 6.7 });
});

test('priceSteps: a price that never changed is a single step', () => {
  assert.equal(priceSteps([{ amount: 9000, startedAt: d(1) }], { amount: 9000, since: d(1) }).length, 1);
  assert.equal(priceSteps([], { amount: 9000, since: null }).length, 1);
});

test('priceSteps keeps only the last steps, still with their change', () => {
  const rows = Array.from({ length: 20 }, (_, i) => ({ amount: 10000 + (i % 2) * 500, startedAt: d(i + 1) }));
  const steps = priceSteps(rows, null, 6);
  assert.equal(steps.length, 6);
  assert.ok(steps[0].change);
});

test('averagePriceSteps averages what each store had at each moment', () => {
  const a = [
    { amount: 14000, startedAt: d(1) },
    { amount: 13000, startedAt: d(10) },
  ];
  const b = [
    { amount: 15000, startedAt: d(1) },
    { amount: 16000, startedAt: d(12) },
  ];
  const steps = averagePriceSteps([a, b]);
  assert.deepEqual(
    steps.map((s) => [s.amount, s.startedAt.slice(0, 10), s.change?.direction ?? null]),
    [
      [14500, '2026-12-01', null],
      [14000, '2026-12-10', 'down'],
      [14500, '2026-12-12', 'up'],
    ],
  );
});
