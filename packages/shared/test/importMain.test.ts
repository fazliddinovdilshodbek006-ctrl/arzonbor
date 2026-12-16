import { test } from 'node:test';
import assert from 'node:assert/strict';
import { MatchIndex, cleanProductName } from '../src/importRules.ts';

test("asosiy qism + yaqin narx: bir mahsulot", () => {
  const idx = new MatchIndex([{ id: 'a', name: 'Musaffo yogurt 95 g', prices: [4000] }]);
  const m = idx.find(['Musaffo yogurt 95 g klassik'], 4200);
  assert.equal(m?.verdict, 'same');
});

test("narx uzoq bo'lsa alohida", () => {
  const idx = new MatchIndex([{ id: 'a', name: 'Napoleon', prices: [14000] }]);
  assert.notEqual(idx.find(['Napoleon'], 27000)?.verdict, 'same');
});

test("ta'm farqi alohida qoladi", () => {
  const idx = new MatchIndex([{ id: 'a', name: 'Lays smetana 80 g', prices: [9000] }]);
  assert.notEqual(idx.find(['Lays pishloq 80 g'], 9000)?.verdict, 'same');
});

test("fayl ichidagi yangi mahsulotga qo'shiladi", () => {
  const idx = new MatchIndex([]);
  idx.add({ id: 'new:0', name: 'Musa chuchvara, kg', prices: [42000] });
  assert.equal(idx.find(['Musa chuchvara kg'], 41000)?.productId, 'new:0');
});

test("kirill so'zlar lotinga", () => {
  assert.match(cleanProductName('Чой кора 100 гр'), /qora/);
});
