import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildProductNameForms } from '../src/script.ts';

const cyr = (s: string) => buildProductNameForms(s).nameCyrillic;

test('a compound joined by - . / keeps one script', () => {
  assert.equal(cyr('USB kabel Type-C 6A'), 'USB кабел Type-C 6А');
  assert.equal(cyr('Tish pastasi R.O.C.S Pro Baby'), 'Тиш пастаси R.O.C.S Про Бэби');
  assert.equal(cyr('Qora qalam Yalong YL201307/Y'), 'Қора қалам Ялонг YL201307/Y');
  assert.equal(cyr('Quvvatlagich-KDK 27-G 05'), 'Қувватлагич-KDK 27-G 05');
});

test('Uzbek words in a compound are still converted', () => {
  assert.match(cyr('Ayuba C19/Magnit'), /Магнит/);
  assert.match(cyr('Quvvatlagich-KDK'), /^Қувватлагич-KDK$/);
});

test('Russian -oe / -ie endings get -ое / -ие, not «-оэ»', () => {
  assert.equal(cyr('Pirojnoe mevali'), 'Пирожное мевали');
  assert.equal(cyr('Yubileynoe pechenye'), 'Юбилейное печенье');
  assert.equal(cyr('chernoe'), 'черное');
  assert.equal(cyr('Sobranie'), 'Собрание');
  assert.equal(cyr('Aloe vera'), 'Алоэ вера');
});
