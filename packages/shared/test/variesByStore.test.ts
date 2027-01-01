import { test } from 'node:test';
import assert from 'node:assert/strict';
import { variesByStore } from '../src/variesByStore.js';

const v = (category: string, name: string, isApproximate = false, unit = 'dona') => variesByStore({ category, name, isApproximate, unit });

test('fresh produce always shows the mark', () => {
  assert.equal(v('MEVA_SABZAVOT', 'Salat bargi'), true);
  assert.equal(v('MEVA_SABZAVOT', 'Qizil karam', true), true);
});

test('eggs show it, chocolate eggs and egg mayonnaise do not', () => {
  assert.equal(v('SUT_TUXUM', 'Bedana tuxumi'), true);
  assert.equal(v('SUT_TUXUM', 'Tuxum Shabnam Parranda 30 dona'), true);
  assert.equal(v('SUT_TUXUM', 'Activia yogurt 3%'), false);
  assert.equal(v('SHIRINLIK_GAZAK', 'Shokoladli tuxum Kinder 20 g'), false);
});

test('raw meat without a pack size, not sausages or packs', () => {
  assert.equal(v('GOSHT_KOLBASA', "Mol go'shti"), true);
  assert.equal(v('GOSHT_KOLBASA', 'Tovuq son'), true);
  assert.equal(v('GOSHT_KOLBASA', "Go'sht 300 g"), false);
  assert.equal(v('GOSHT_KOLBASA', 'Kolbasa aristokrat'), false);
  assert.equal(v('GOSHT_KOLBASA', 'Baliq konserva tomatli kilka'), false);
});

test('shop-baked bread, not packed bread', () => {
  assert.equal(v('NON', 'Non'), true);
  assert.equal(v('NON', 'Patir'), true);
  assert.equal(v('NON', 'Non tostlik 500 g'), false);
  assert.equal(v('NON', 'Bulochka kunjutli'), false);
});

test('packaged goods elsewhere never show it', () => {
  assert.equal(v('ICHIMLIK', 'Flavis ichimligi 1,25 L'), false);
  assert.equal(v('YORMA_DON', 'Guruch Lazer 1 kg'), false);
  assert.equal(v('YORMA_DON', 'Guruch Devzira', false, 'kg'), true);
});
