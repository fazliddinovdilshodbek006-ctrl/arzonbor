/**
 * Search across scripts: 100+ queries over a small made-up catalogue (no
 * store data). Each product is prepared exactly like the API does it
 * (apps/api/src/names/pipeline.ts) and searched with the same steps as
 * GET /products/search: word match → letters inside words → typo fix.
 * Run: npm test (from the repo root).
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildProductNameForms } from '../src/script.js';
import { translateProductName } from '../src/translate.js';
import {
  buildSearchKey,
  correctToken,
  scoreSearchMatch,
  searchTokens,
  shouldHidePrefixOnlyMatches,
} from '../src/search.js';

interface Item {
  id: string;
  name: string;
  /** search words a store import adds (product type in other languages) */
  extra?: string;
}

const CATALOGUE: Item[] = [
  { id: 'guruch-lat', name: 'Guruch Lazer 1 kg' },
  { id: 'guruch-ru', name: 'Рис Лазер 1кг', extra: 'guruch гуруч' },
  { id: 'guruch-cyr', name: 'Гуруч Девзира 5 кг' },
  { id: 'yog-lat', name: 'O‘simlik yog‘i Oltin 1 L', extra: 'масло растительное' },
  { id: 'yog-cyr', name: 'Ўсимлик ёғи Кунгабоқар 5 л', extra: 'масло растительное' },
  { id: 'sariyog-lat', name: "Sariyog' 7 Утра 82,5% 200 г", extra: 'масло сливочное' },
  { id: 'sariyog-ru', name: 'Масло сливочное Простоквашино 180 г', extra: "sariyog' сариёғ" },
  { id: 'qatiq-lat', name: 'Qatiq 2,5% 0,5 L' },
  { id: 'qatiq-cyr', name: 'Қатиқ уйда 1 л' },
  { id: 'shakar-lat', name: 'Shakar oq 1 kg', extra: 'сахар' },
  { id: 'shakar-cyr', name: 'Шакар қум 5 кг', extra: 'сахар' },
  { id: 'choy-lat', name: "Choy ko'k Ahmad 100 g", extra: 'чай' },
  { id: 'choy-cyr', name: 'Қора чой Бодом 250 г', extra: 'чай' },
  { id: 'gosht-lat', name: "Go'sht mol 1 kg", extra: 'мясо говядина' },
  { id: 'gosht-cyr', name: 'Мол гўшти юмшоқ 1 кг', extra: 'мясо говядина' },
  { id: 'tuxum-lat', name: 'Tuxum 10 dona', extra: 'яйца' },
  { id: 'tuxum-cyr', name: 'Тухум C1 30 дона', extra: 'яйца' },
  { id: 'non-lat', name: 'Non buxanka', extra: 'хлеб' },
  { id: 'non-cyr', name: 'Оби нон патир', extra: 'хлеб лепешка' },
  { id: 'shokolad-lat', name: 'Shokolad Alpen Gold sutli 90 g' },
  { id: 'shokolad-cyr', name: 'Шоколад Бабаевский тўқ 100 г' },
  { id: 'yogurt-lat', name: "Yog'urt qulupnayli 120 g", extra: 'йогурт' },
  { id: 'yogurt-ru', name: 'Йогурт Эрмигурт клубника 100 г' },
  { id: 'pishloq-lat', name: 'Pishloq Gollandiya 200 g', extra: 'сыр' },
  { id: 'pishloq-ru', name: 'Сыр Российский 300 г', extra: 'pishloq пишлоқ' },
  { id: 'un-lat', name: 'Un oliy nav 2 kg', extra: 'мука' },
  { id: 'un-cyr', name: 'Ун 1-нав 50 кг', extra: 'мука' },
  { id: 'makaron', name: 'Makaron Makfa spagetti 400 g', extra: 'макароны' },
  { id: 'bodring', name: 'Тузланган бодринг 680 г', extra: 'огурцы' },
  { id: 'yelim', name: 'Yelim PVA 50 ml' },
  { id: 'pitsa', name: 'Pitsa sousi 250 g' },
  { id: 'motsarella', name: 'Моцарелла Alsafi 125 г' },
  { id: 'suv-lat', name: "Ma'danli suv Nestle 1,5 L", extra: 'вода' },
  { id: 'suv-cyr', name: 'Маъданли сув Ҳидролайф 0,5 л', extra: 'вода' },
  { id: 'sut-lat', name: 'Sut 3,2% 1 L', extra: 'молоко' },
  { id: 'sut-cyr', name: 'Сут Musaffo 2,5% 0,9 л', extra: 'молоко' },
  { id: 'pechenye-ru', name: 'Печенье Юбилейное 112 г' },
  { id: 'pechenye-lat', name: 'Pechenye Yubileynoye 250 g' },
  { id: 'xurmo-lat', name: 'Xurmo quritilgan 500 g' },
  { id: 'xurmo-cyr', name: 'Ҳурмо 1 кг' },
  { id: 'cola-lat', name: 'Coca-Cola 1,5 L' },
  { id: 'cola-cyr', name: 'Кока-Кола 0,5 л' },
  { id: 'yongoq', name: "Yong'oq tozalangan 200 g", extra: 'орехи' },
  { id: 'qaymoq', name: 'Қаймоқ 20% 400 г', extra: 'сметана' },
  { id: 'mosh', name: 'Mosh 1 kg' },
  { id: 'unitaz', name: 'Unitaz tozalagich Domestos 1 L' },
  // no search words from the import: found in the other language only through the dictionary
  { id: 'butter-plain', name: "Sariyog' Lactel 82,5% 400 g" },
  { id: 'cheese-ru-plain', name: 'Сыр плавленый Hochland 200 г' },
  { id: 'juice-ru-plain', name: 'Сок яблочный Bliss 1 л' },
  { id: 'tea-uz-plain', name: "Ko'k choy Ahmad 100 g" },
];

/** Same fields and search key as apps/api/src/names/pipeline.ts. */
const PREPARED = CATALOGUE.map((p) => {
  const forms = buildProductNameForms(p.name);
  const tr = translateProductName(p.name);
  const lat = tr.uzLatin ?? forms.nameLatin;
  const cyr = tr.uzCyrillic ?? forms.nameCyrillic;
  return { ...p, searchKey: buildSearchKey([lat, p.name, cyr, tr.ru, null, p.extra ?? '', tr.searchWords.join(' ')]) };
});

const VOCABULARY = new Map<string, number>();
for (const p of PREPARED) {
  for (const w of new Set(p.searchKey.split(/[ |]+/))) {
    if (w.length >= 3 && !/^\d/.test(w)) VOCABULARY.set(w, (VOCABULARY.get(w) ?? 0) + 1);
  }
}

function find(tokens: string[]): string[] {
  let scored = PREPARED.map((p) => ({ p, score: scoreSearchMatch(p.searchKey, tokens) })).filter(
    (x): x is { p: (typeof PREPARED)[number]; score: NonNullable<ReturnType<typeof scoreSearchMatch>> } => x.score !== null,
  );
  if (shouldHidePrefixOnlyMatches(tokens) && scored.some((x) => x.score.tier >= 2)) scored = scored.filter((x) => x.score.tier >= 2);
  if (scored.length === 0 && tokens.every((t) => t.length >= 4)) {
    scored = PREPARED.filter((p) => tokens.every((t) => p.searchKey.includes(t))).map((p) => ({ p, score: { tier: 1 as const, inName: false } }));
  }
  return scored
    .sort((a, b) => b.score.tier - a.score.tier || Number(b.score.inName) - Number(a.score.inName))
    .map((x) => x.p.id);
}

/** Mirrors GET /products/search. */
function search(query: string): string[] {
  const tokens = searchTokens(query);
  if (tokens.length === 0) return [];
  const results = find(tokens);
  if (results.length > 0) return results;
  const corrected = tokens.map((t) => {
    for (const w of VOCABULARY.keys()) if (w.startsWith(t)) return t;
    return correctToken(t, VOCABULARY) ?? t;
  });
  return corrected.every((t, i) => t === tokens[i]) ? [] : find(corrected);
}

// [query, products that must be found, products that must NOT be found]
const CASES: Array<[string, string[], string[]?]> = [
  // ── Uzbek Latin ──
  ['guruch', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['lazer', ['guruch-lat', 'guruch-ru']],
  ['devzira', ['guruch-cyr']],
  ["o'simlik yog'i", ['yog-lat', 'yog-cyr']],
  ['yog', ['yog-lat', 'yog-cyr']],
  ['kungaboqar', ['yog-cyr']],
  ["sariyog'", ['sariyog-lat', 'sariyog-ru']],
  ['qatiq', ['qatiq-lat', 'qatiq-cyr']],
  ['shakar', ['shakar-lat', 'shakar-cyr']],
  ['choy', ['choy-lat', 'choy-cyr']],
  ['qora choy', ['choy-cyr']],
  ["go'sht", ['gosht-lat', 'gosht-cyr']],
  ["mol go'shti", ['gosht-cyr']],
  ['tuxum', ['tuxum-lat', 'tuxum-cyr']],
  ['non', ['non-lat', 'non-cyr']],
  ['patir', ['non-cyr']],
  ['shokolad', ['shokolad-lat', 'shokolad-cyr']],
  ['pishloq', ['pishloq-lat', 'pishloq-ru']],
  ['un', ['un-lat', 'un-cyr'], ['unitaz']],
  ['bodring', ['bodring']],
  ["ma'danli suv", ['suv-lat', 'suv-cyr']],
  ['suv', ['suv-lat', 'suv-cyr']],
  ['sut', ['sut-lat', 'sut-cyr']],
  ['xurmo', ['xurmo-lat', 'xurmo-cyr']],
  ['qaymoq', ['qaymoq']],
  ['mosh', ['mosh']],
  ['motsarella', ['motsarella']],
  ['pitsa', ['pitsa']],
  ['yelim', ['yelim']],
  ['pechenye', ['pechenye-ru', 'pechenye-lat']],
  ['yubileynoye', ['pechenye-ru', 'pechenye-lat']],
  ['kola', ['cola-lat', 'cola-cyr']],
  ['coca cola', ['cola-lat', 'cola-cyr']],
  ["yong'oq", ['yongoq']],
  ['tozalangan', ['yongoq']],
  // ── Uzbek Cyrillic ──
  ['гуруч', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['лазер', ['guruch-lat', 'guruch-ru']],
  ['ўсимлик ёғи', ['yog-lat', 'yog-cyr']],
  ['ёғ', ['yog-lat', 'yog-cyr']],
  ['сариёғ', ['sariyog-lat', 'sariyog-ru']],
  ['қатиқ', ['qatiq-lat', 'qatiq-cyr']],
  ['шакар', ['shakar-lat', 'shakar-cyr']],
  ['чой', ['choy-lat', 'choy-cyr']],
  ['гўшт', ['gosht-lat', 'gosht-cyr']],
  ['мол гўшти', ['gosht-cyr']],
  ['тухум', ['tuxum-lat', 'tuxum-cyr']],
  ['нон', ['non-lat', 'non-cyr']],
  ['шоколад', ['shokolad-lat', 'shokolad-cyr']],
  ['пишлоқ', ['pishloq-lat', 'pishloq-ru']],
  ['ун', ['un-lat', 'un-cyr'], ['unitaz']],
  ['маъданли сув', ['suv-lat', 'suv-cyr']],
  ['сут', ['sut-lat', 'sut-cyr']],
  ['ҳурмо', ['xurmo-lat', 'xurmo-cyr']],
  ['хурмо', ['xurmo-lat', 'xurmo-cyr']],
  ['ёнғоқ', ['yongoq']],
  ['қаймоқ', ['qaymoq']],
  ['маш', []], // "mosh" is мош in Cyrillic; "маш" is a different word — no promise either way
  ['мош', ['mosh']],
  ['елим', ['yelim']],
  ['пицца', ['pitsa']],
  ['моцарелла', ['motsarella']],
  ['печенье', ['pechenye-ru', 'pechenye-lat']],
  ['макарон', ['makaron']],
  ['бодринг', ['bodring']],
  ['кока кола', ['cola-lat', 'cola-cyr']],
  // ── Russian (works where the import added Russian words or the name is Russian) ──
  ['масло', ['sariyog-lat', 'sariyog-ru', 'yog-lat', 'yog-cyr']],
  ['масло сливочное', ['sariyog-lat', 'sariyog-ru']],
  ['рис', ['guruch-ru']],
  ['сахар', ['shakar-lat', 'shakar-cyr']],
  ['чай', ['choy-lat', 'choy-cyr']],
  ['мясо', ['gosht-lat', 'gosht-cyr']],
  ['яйца', ['tuxum-lat', 'tuxum-cyr']],
  ['хлеб', ['non-lat', 'non-cyr']],
  ['сыр', ['pishloq-lat', 'pishloq-ru']],
  ['мука', ['un-lat', 'un-cyr']],
  ['молоко', ['sut-lat', 'sut-cyr']],
  ['вода', ['suv-lat', 'suv-cyr']],
  ['йогурт', ['yogurt-lat', 'yogurt-ru']],
  ['сметана', ['qaymoq']],
  ['огурцы', ['bodring']],
  ['масло', ['butter-plain']],
  ['сливочное масло', ['butter-plain']],
  ['pishloq', ['cheese-ru-plain']],
  ['пишлоқ', ['cheese-ru-plain']],
  ['sharbat', ['juice-ru-plain']],
  ['olma sharbati', ['juice-ru-plain']],
  ['зеленый чай', ['tea-uz-plain']],
  ['чай', ['tea-uz-plain']],
  ['lactel', ['butter-plain']],
  ['лактель', ['butter-plain']],
  ['хохланд', ['cheese-ru-plain']],
  // ── apostrophe variants ──
  ['o‘simlik yog‘i', ['yog-lat', 'yog-cyr']],
  ['oʻsimlik yogʻi', ['yog-lat', 'yog-cyr']],
  ['o`simlik yog`i', ['yog-lat', 'yog-cyr']],
  ['o’simlik yog’i', ['yog-lat', 'yog-cyr']],
  ['osimlik yogi', ['yog-lat', 'yog-cyr']],
  ['go‘sht', ['gosht-lat', 'gosht-cyr']],
  ['goʻsht', ['gosht-lat', 'gosht-cyr']],
  ['go`sht', ['gosht-lat', 'gosht-cyr']],
  ['gosht', ['gosht-lat', 'gosht-cyr']],
  ['sariyog‘', ['sariyog-lat', 'sariyog-ru']],
  ['sariyog', ['sariyog-lat', 'sariyog-ru']],
  ['ma`danli', ['suv-lat', 'suv-cyr']],
  ['madanli', ['suv-lat', 'suv-cyr']],
  ['yong‘oq', ['yongoq']],
  ['yongoq', ['yongoq']],
  // ── upper / lower case ──
  ['GURUCH', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['Guruch', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['ГУРУЧ', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['ShAkAr', ['shakar-lat', 'shakar-cyr']],
  ['ҚАТИҚ', ['qatiq-lat', 'qatiq-cyr']],
  ["O'SIMLIK YOG'I", ['yog-lat', 'yog-cyr']],
  ['Мол Гўшти', ['gosht-cyr']],
  ['SUT', ['sut-lat', 'sut-cyr']],
  // ── small typos ──
  ['guruh', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['gurch', ['guruch-lat', 'guruch-ru', 'guruch-cyr']],
  ['shakkar', ['shakar-lat', 'shakar-cyr']],
  ['shokalad', ['shokolad-lat', 'shokolad-cyr']],
  ['shokolat', ['shokolad-lat', 'shokolad-cyr']],
  ['pishlok', ['pishloq-lat', 'pishloq-ru']],
  ['katik', ['qatiq-lat', 'qatiq-cyr']],
  ['hurmo', ['xurmo-lat', 'xurmo-cyr']],
  ['kungabokar', ['yog-cyr']],
  ['tuhum', ['tuxum-lat', 'tuxum-cyr']],
  ['makoron', ['makaron']],
  ['bodiring', ['bodring']],
  ['гурүч', []], // Kazakh ү — no promise, must not crash
  ['шоколат', ['shokolad-lat', 'shokolad-cyr']],
  ['моцарела', ['motsarella']],
  ['mozzarella', ['motsarella']],
  ['pechene', ['pechenye-ru', 'pechenye-lat']],
  ['sement', []],
  // ── sizes ──
  ['guruch 1 kg', ['guruch-lat']],
  ['гуруч 5 кг', ['guruch-cyr']],
  ['sut 1l', ['sut-lat']],
  ['сут 0,9 л', ['sut-cyr']],
  ['shakar 1kg', ['shakar-lat']],
  ['tuxum 10', ['tuxum-lat']],
  ['200 g', ['sariyog-lat', 'pishloq-lat', 'yongoq']],
  ['200 гр', ['sariyog-lat', 'pishloq-lat', 'yongoq']],
];

test(`at least 100 queries`, () => assert.ok(CASES.length >= 100, `${CASES.length} queries`));

for (const [query, mustFind, mustNotFind = []] of CASES) {
  test(`qidiruv: "${query}"`, () => {
    const found = search(query);
    const missing = mustFind.filter((id) => !found.includes(id));
    assert.deepEqual(missing, [], `"${query}" did not find ${missing.join(', ')} (found: ${found.join(', ') || 'nothing'})`);
    const wrong = mustNotFind.filter((id) => found.includes(id));
    assert.deepEqual(wrong, [], `"${query}" should not find ${wrong.join(', ')}`);
  });
}

test('two-letter word "un" matches "un" as a whole word, not "uni" as a near-whole word', () => {
  assert.equal(scoreSearchMatch('un 1 nav', ['un'])?.tier, 3);
  assert.equal(scoreSearchMatch('mandarin uni', ['un'])?.tier, 1);
  assert.equal(scoreSearchMatch('sutli shokolad', ['sut'])?.tier, 2);
});
