/**
 * Store price files whose columns move, get renamed or lose their headers;
 * the safety check; and the "arzonladi / qimmatladi" (price change) mark.
 * Made-up files in the style of real till exports. Run: npm test.
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  buildSavedMapping,
  detectColumns,
  findHeaderRow,
  isValidBarcode,
  realBarcode,
  parseSavedMapping,
  type PriceField,
} from '../src/priceFile.js';
import { checkImportSafety, unconfirmedBlockers, type SafetyInput } from '../src/importSafety.js';
import { changePercent, nextChangeState, shownPriceChange } from '../src/priceChange.js';

const NAMES = ['Coca-Cola 1,5 л', 'Молоко Musaffo 1 л', 'Snickers 50 г', 'Олма қизил', 'Persil 3 кг', 'Pepsi 1 л', 'Нон баton', 'Kefir 1%', 'Fanta 0,5', 'Sprite 1,5'];
const BARCODES = ['5449000000996', '4780000000013', '5000159461122', '4780000000020', '9000101300217', '4600494000010', '4780000000037', '4780000000044', '5449000011527', '5449000014535'];

/** 40 rows: name, cost price, selling price, stock, code, unit, barcode */
function file() {
  const rows: unknown[][] = [];
  for (let i = 0; i < 40; i++) {
    const price = 3000 + i * 1750;
    rows.push([`${NAMES[i % 10]} №${i}`, Math.round(price * 0.8), price, i % 7 === 0 ? -3 : i % 5 === 0 ? 0 : (i % 13) + 0.5, `A${1000 + i}`, i % 4 === 0 ? 'кг' : 'шт', BARCODES[i % 10]]);
  }
  return rows;
}
const HEADERS = ['Наименование', 'Цена закупки', 'Цена продажи', 'Остаток', 'Артикул', 'Ед. изм.', 'Штрих-код'];
const cols = (d: ReturnType<typeof detectColumns>) =>
  Object.fromEntries(Object.entries(d.picks).map(([f, p]) => [f, p!.index])) as Partial<Record<PriceField, number>>;

test('barcode check digit', () => {
  assert.equal(isValidBarcode('5449000000996'), true);
  assert.equal(isValidBarcode(5449000000996), true);
  assert.equal(isValidBarcode('5449000000995'), false);
  assert.equal(isValidBarcode('12345'), false);
  assert.equal(realBarcode('5449000000996'), '5449000000996');
  assert.equal(realBarcode('2000000000008'), null); // a shop's own label
});

test('columns by header: selling price, not cost price', () => {
  const d = detectColumns(HEADERS, file());
  assert.deepEqual(cols(d), { barcode: 6, price: 2, name: 0, stock: 3, code: 4, unit: 5 });
  assert.equal(d.changes.length, 0);
  assert.equal(d.unsure.length, 0);
});

test('columns by content when the file has no headers', () => {
  const all = file();
  assert.equal(findHeaderRow(all), -1);
  const d = detectColumns([], all);
  assert.equal(d.picks.name?.index, 0);
  assert.equal(d.picks.barcode?.index, 6);
  assert.equal(d.picks.stock?.index, 3);
  assert.equal(d.picks.unit?.index, 5);
  // two price-like columns and no header: the guess must be checked by a person
  assert.ok(d.unsure.includes('price'));
});

test('remembered columns survive reordering and renamed headers', () => {
  const first = file();
  const saved = buildSavedMapping(HEADERS, first, cols(detectColumns(HEADERS, first)), first.length);
  const back = parseSavedMapping(JSON.stringify(saved));
  assert.equal(back?.fields.price?.header, 'Цена продажи');

  // next week: columns reordered, "Цена продажи" now "Narx (sotuv)", an extra column added
  const order = [6, 0, 3, 2, 4, 5, 1];
  const h2 = order.map((i) => HEADERS[i]);
  h2[3] = 'Narx (sotuv)';
  h2.push('Izoh');
  const rows2 = first.map((r) => [...order.map((i) => r[i]), 'x']);
  const d = detectColumns(h2, rows2, back);
  assert.equal(d.picks.price?.index, 3);
  assert.equal(d.picks.name?.index, 1);
  assert.equal(d.picks.barcode?.index, 0);
  assert.ok(d.changes.some((c) => c.includes('Sotuv narxi')), 'price column change is reported');
  assert.ok(d.changes.some((c) => c.includes("joyi o'zgargan")), 'moved column is reported');
});

test('a remembered column that now holds something else is reported', () => {
  const first = file();
  const saved = buildSavedMapping(HEADERS, first, cols(detectColumns(HEADERS, first)));
  // the till now puts stock under the old price header
  const rows2 = first.map((r) => [r[0], r[1], r[3], r[2], r[4], r[5], r[6]]);
  const d = detectColumns(HEADERS, rows2, saved);
  assert.ok(d.changes.some((c) => c.includes('boshqacha')));
});

test('old saved format ({field: header}) still reads', () => {
  const back = parseSavedMapping(JSON.stringify({ name: 'Наименование', price: 'Цена продажи' }));
  assert.equal(back?.fields.name?.header, 'Наименование');
  const d = detectColumns(HEADERS, file(), back);
  assert.equal(d.picks.price?.index, 2);
  assert.equal(d.picks.price?.source, 'saved');
});

test('header row is found below a title', () => {
  const all = [['Отчёт по остаткам'], [], HEADERS, ...file()];
  assert.equal(findHeaderRow(all), 2);
});

const base: SafetyInput = {
  rows: 1000, skipped: 10, knownCodes: 900, matchedCodes: 880, updated: 60, suspicious: 3,
  missing: 20, storeInStock: 900, markMissing: true, linked: 5, created: 20, unknown: 3, lastRows: 990,
};

test('safety: a normal weekly file passes', () => {
  assert.deepEqual(checkImportSafety(base), []);
});

test('safety: wrong store or wrong code column is stopped', () => {
  const issues = checkImportSafety({ ...base, matchedCodes: 40, missing: 860 });
  assert.ok(issues.some((x) => x.code === 'codes_unmatched' && x.level === 'block'));
  assert.ok(issues.some((x) => x.code === 'many_missing' && x.level === 'block'));
});

test('safety: wrong price column (many big jumps) is stopped', () => {
  const issues = checkImportSafety({ ...base, updated: 100, suspicious: 400 });
  assert.ok(issues.some((x) => x.code === 'many_suspicious'));
});

test('safety: cut-short file and changed columns are stopped; ticking unblocks', () => {
  const issues = checkImportSafety({ ...base, rows: 400, columnChanges: ['Narx ustuni o\'zgargan.'] });
  const codes = issues.filter((x) => x.level === 'block').map((x) => x.code).sort();
  assert.deepEqual(codes, ['columns_changed', 'rows_dropped']);
  assert.equal(unconfirmedBlockers(issues, ['rows_dropped']).length, 1);
  assert.equal(unconfirmedBlockers(issues, ['rows_dropped', 'columns_changed']).length, 0);
});

test('safety: a new store with few links gets a warning, not a block', () => {
  const issues = checkImportSafety({ ...base, knownCodes: 0, matchedCodes: 0, updated: 0, suspicious: 0, missing: 0, storeInStock: 0, linked: 100, created: 400, lastRows: undefined });
  assert.deepEqual(issues.map((x) => [x.code, x.level]), [['few_linked', 'warn']]);
});

const day = (n: number) => new Date(Date.UTC(2026, 11, 1) + n * 86_400_000);

const iso = (n: number) => day(n).toISOString();

test('price change: a drop shows from which day, how many so\'m and what percent', () => {
  const row = { amount: 10500, prevAmount: 12000, prevSince: day(0), changedAt: day(20) };
  assert.deepEqual(shownPriceChange(row), { direction: 'down', from: 12000, to: 10500, amount: 1500, percent: 12.5, since: iso(0), changedAt: iso(20) });
});

test('price change: a rise shows too', () => {
  const row = { amount: 14000, prevAmount: 12500, prevSince: iso(3), changedAt: iso(9) };
  assert.deepEqual(shownPriceChange(row), { direction: 'up', from: 12500, to: 14000, amount: 1500, percent: 12, since: iso(3), changedAt: iso(9) });
});

test('price change: no 30-day rule, no lower limit; a raise then a cut shows against the raised price', () => {
  // 10 000 -> 14 000 (day 15) -> 11 000 (day 25): the latest change is 14 000 -> 11 000
  const s1 = nextChangeState({ amount: 10000, since: day(0) }, 14000, day(15));
  assert.deepEqual(s1, { prevAmount: 10000, prevSince: day(0), changedAt: day(15) });
  const s2 = nextChangeState({ amount: 14000, since: day(15) }, 11000, day(25));
  assert.deepEqual(s2, { prevAmount: 14000, prevSince: day(15), changedAt: day(25) });
  assert.deepEqual(shownPriceChange({ amount: 11000, ...s2! }), { direction: 'down', from: 14000, to: 11000, amount: 3000, percent: 21.4, since: iso(15), changedAt: iso(25) });
  assert.equal(shownPriceChange({ amount: 19800, prevAmount: 20000 })!.amount, 200);
  assert.equal(changePercent(20000, 19800), 1);
  assert.equal(changePercent(300000, 299900), 0.03);
  assert.equal(changePercent(10000, 10300), 3);
});

test('price change: same price or a price new to the store changes nothing; never changed shows nothing', () => {
  assert.equal(nextChangeState({ amount: 5000, since: day(0) }, 5000, day(20)), null);
  assert.equal(nextChangeState(null, 5000, day(20)), null);
  assert.equal(shownPriceChange({ amount: 5000 }), null);
  assert.equal(shownPriceChange({ amount: 5000, prevAmount: null }), null);
  assert.equal(shownPriceChange({ amount: 5000, prevAmount: 5000, prevSince: day(0) }), null);
});

test('price change: the mark stays until the next change, however old', () => {
  const row = { amount: 9000, prevAmount: 10000, prevSince: day(0), changedAt: day(1) };
  assert.equal(shownPriceChange(row)!.since, iso(0));
});
