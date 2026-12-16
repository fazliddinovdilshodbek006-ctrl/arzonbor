/**
 * Store price files whose columns move, get renamed or lose their headers;
 * the safety check; and the "arzonladi" (price dropped) rule.
 * Made-up files in the style of real till exports. Run: npm test.
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  buildSavedMapping,
  detectColumns,
  findHeaderRow,
  isValidBarcode,
  parseSavedMapping,
  type PriceField,
} from '../src/priceFile.js';
import { checkImportSafety, unconfirmedBlockers, type SafetyInput } from '../src/importSafety.js';
import { detectPriceDrop, nextDropState, shownPriceDrop } from '../src/priceDrop.js';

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

test('arzonladi: a real drop against the 30-day lowest price', () => {
  const history = [{ amount: 12000, startedAt: day(0) }];
  assert.deepEqual(detectPriceDrop(history, 10500, day(20)), { from: 12000, to: 10500, amount: 1500, percent: 12.5 });
});

test('arzonladi: fake discount (raise, then "discount") gets no badge', () => {
  const history = [
    { amount: 10000, startedAt: day(0) },
    { amount: 14000, startedAt: day(15) },
  ];
  assert.equal(detectPriceDrop(history, 11000, day(25)), null);
  // the raise was over 30 days ago: then 14 000 → 11 000 is a real drop
  assert.deepEqual(detectPriceDrop(history, 11000, day(50)), { from: 14000, to: 11000, amount: 3000, percent: 21.4 });
});

test('arzonladi: any drop counts, however small; too little history gets no badge', () => {
  assert.deepEqual(detectPriceDrop([{ amount: 10000, startedAt: day(0) }], 9700, day(20)), { from: 10000, to: 9700, amount: 300, percent: 3 });
  assert.deepEqual(detectPriceDrop([{ amount: 20000, startedAt: day(0) }], 19800, day(20)), { from: 20000, to: 19800, amount: 200, percent: 1 });
  assert.deepEqual(detectPriceDrop([{ amount: 300000, startedAt: day(0) }], 299900, day(20)), { from: 300000, to: 299900, amount: 100, percent: 0.03 });
  assert.equal(detectPriceDrop([{ amount: 5000, startedAt: day(0) }], 5000, day(20)), null); // same price
  assert.equal(detectPriceDrop([{ amount: 10000, startedAt: day(0) }], 8000, day(3)), null); // known 3 days only
  assert.equal(detectPriceDrop([], 8000, day(3)), null);
});

test('arzonladi: shown for 14 days while the price stays down', () => {
  const row = { amount: 10500, dropFrom: 12000, droppedAt: day(20) };
  assert.ok(shownPriceDrop(row, day(25)));
  assert.equal(shownPriceDrop(row, day(40)), null);
  assert.equal(shownPriceDrop({ ...row, amount: 12000 }, day(25)), null);
});

test('arzonladi: next state on a rise, a further cut and a new drop', () => {
  const history = [
    { amount: 12000, startedAt: day(0) },
    { amount: 10500, startedAt: day(20) },
  ];
  const current = { amount: 10500, dropFrom: 12000, droppedAt: day(20) };
  assert.deepEqual(nextDropState(current, history, 11500, day(24)), { dropFrom: null, droppedAt: null });
  assert.deepEqual(nextDropState(current, history, 10000, day(24)), { dropFrom: 12000, droppedAt: day(20) });
  assert.deepEqual(nextDropState(null, [{ amount: 12000, startedAt: day(0) }], 10500, day(20)), { dropFrom: 12000, droppedAt: day(20) });
});
