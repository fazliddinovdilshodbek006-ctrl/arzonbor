import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseYesposStores, yesposRows } from '../src/yespos.ts';

const products = [
  { id: 549, name: 'Coca-cola 0.5L ', sku: '10523' },
  { id: 550, name: 'Coca-cola 1.0L', sku: '10524' },
  { id: 551, name: "O'chirilgan", sku: '10525' },
  { id: 552, name: 'Kodsiz', sku: ' ' },
  { id: 553, name: 'Takror kod', sku: '10523' },
];
const info = [
  { product_id: 549, price: 7000, stock: 12 },
  { product_id: 550, price: 11000, stock: 0 },
  { product_id: 551, price: 0, stock: 4 },
  { product_id: 552, price: 5000, stock: 1 },
  { product_id: 553, price: 7000, stock: 1 },
];

test("narxsiz (0) mahsulot qatorga kirmaydi, kod sku bo'ladi", () => {
  const r = yesposRows(products, info, 'sku');
  assert.deepEqual(r.rows.map((x) => x.code), ['10523', '10524']);
  assert.equal(r.rows[0].name, 'Coca-cola 0.5L');
  assert.equal(r.noPrice, 1);
  assert.equal(r.noCode, 1);
  assert.equal(r.duplicateCodes, 1);
});

test("code: 'id' bo'lsa kod yp:<id>", () => {
  const r = yesposRows(products, info, 'id');
  assert.equal(r.rows[0].code, 'yp:549');
  assert.equal(r.rows.length, 4);
});

test('sozlama: bo\'sh, to\'g\'ri va xato', () => {
  assert.deepEqual(parseYesposStores(''), []);
  const [c] = parseYesposStores('[{"storeId":"s1","keyEnv":"YESPOS_KEY_ANORA","branch":1}]');
  assert.equal(c.mode, 'dry');
  assert.equal(c.code, 'sku');
  assert.throws(() => parseYesposStores('[{"storeId":"s1"}]'));
});

test('YESPOS_APPLY switches listed stores to writing', () => {
  const raw = '[{"storeId":"zelen","keyEnv":"YESPOS_KEY_ZELEN","branch":2,"mode":"dry"},{"storeId":"anora","keyEnv":"YESPOS_KEY_ANORA","branch":1}]';
  assert.deepEqual(parseYesposStores(raw).map((c) => c.mode), ['dry', 'dry']);
  assert.deepEqual(parseYesposStores(raw, ' zelen ').map((c) => c.mode), ['apply', 'dry']);
  assert.deepEqual(parseYesposStores(raw, '').map((c) => c.mode), ['dry', 'dry']);
});
