/**
 * Reading a store's product list without a person going through it row by row:
 *
 *  - cleanProductName: tidies a till name (extra prefixes, glued units,
 *    ALL CAPS, common misspellings, brand spellings) before the Latin /
 *    Cyrillic name step;
 *  - classifyProduct: the product's section, or "excluded" for goods that are
 *    not groceries (toys, electronics, stationery, dishes);
 *  - MatchIndex: finds the same product already in the catalogue (another
 *    store's), so both prices are compared on one card.
 *
 * The rules themselves are in importData.ts.
 */
import { UZ_WORDS } from './uzWords.js';
import type { ProductCategoryId } from './categories.js';
import {
  BRAND_SECTIONS,
  DESCRIPTION_WORDS,
  FILLER_WORDS,
  IMPORT_BRANDS,
  IMPORT_RULES,
  PURPOSE_WORDS,
  SPELLING_FIXES,
  VARIANT_WORDS,
  FLAVOR_SYNONYMS,
  PACKAGE_NOUNS,
  PACKAGE_WORDS,
  BRAND_DEFAULT_FLAVOR,
  PRODUCT_KIND_WORDS,
  PRODUCE_SYNONYMS,
  HERB_WORDS,
  PRIORITY_RULES,
  type ImportGroup,
} from './importData.js';

// ───────────────────────── loose key ─────────────────────────

const C2L: Record<string, string> = {
  а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'yo', ж: 'j', з: 'z', и: 'i', й: 'y', к: 'k', л: 'l',
  м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't', у: 'u', ф: 'f', х: 'x', ц: 'ts', ч: 'ch', ш: 'sh',
  щ: 'sh', ъ: "'", ы: 'i', ь: '', э: 'e', ю: 'yu', я: 'ya', ў: "o'", қ: 'q', ғ: "g'", ҳ: 'h',
};
const VOWELS = new Set([...'аоуэиеўёюяьъaoeiu']);
const CYR = /[а-яёўқғҳ]/i;

/** Cyrillic letters to Uzbek Latin (е → ye at the start of a word and after a vowel). */
export function cyrillicToLatinLoose(s: string): string {
  let out = '';
  const chars = [...s];
  chars.forEach((ch, i) => {
    const lo = ch.toLowerCase();
    let t = C2L[lo];
    if (t === undefined) {
      out += ch;
      return;
    }
    const prev = i ? chars[i - 1] : ' ';
    if (lo === 'е' && (i === 0 || !/\p{L}/u.test(prev) || VOWELS.has(prev.toLowerCase()))) t = 'ye';
    if (ch !== lo) {
      const next = chars[i + 1] ?? '';
      const nextUpper = next !== next.toLowerCase();
      const prevUpper = prev !== prev.toLowerCase();
      t = nextUpper || (prevUpper && t.length > 1) ? t.toUpperCase() : t.slice(0, 1).toUpperCase() + t.slice(1);
    }
    out += t;
  });
  return out;
}

/**
 * Loose spelling used only for comparing: Latin and Cyrillic, apostrophes,
 * doubled letters and the usual swaps (q/k, x/h, ch/c, sh/s, ye/e, yo/o, ts/c)
 * all fold together. "Сникерс", "snickers" and "Snikers" give "snikers".
 */
export function importKey(text: string): string {
  let s = cyrillicToLatinLoose(String(text).normalize('NFKC').toLowerCase());
  s = s.replace(/[’‘`ʻʼ]/g, "'").replace(/o'/g, 'o').replace(/g'/g, 'g').replace(/'/g, '');
  s = s.replace(/ch/g, 'c').replace(/sh/g, 's');
  s = s
    .replace(/q/g, 'k')
    .replace(/x/g, 'h')
    .replace(/w/g, 'v')
    .replace(/ye/g, 'e')
    .replace(/yo/g, 'o')
    .replace(/ts/g, 'c')
    .replace(/ck/g, 'k')
    .replace(/ph/g, 'f')
    .replace(/ee/g, 'i')
    .replace(/oo/g, 'u');
  s = s.replace(/([a-z])\1+/g, '$1');
  s = s.replace(/[^a-z0-9%.,]+/g, ' ');
  return s.split(' ').filter(Boolean).join(' ');
}

// ───────────────────────── cleaning ─────────────────────────

const UNITS: Array<[string, string]> = [
  ['kg', 'кг|kg|кгр'],
  ['ml', 'мл|ml'],
  ['g', 'грамм|грам|гр|gramm|gram|gr|г|g'],
  ['l', 'литр|litr|lt|л|l'],
  ['dona', 'шт|sht|дона|dona|ta'],
];
const UNIT_CANON = new Map<string, string>();
for (const [c, p] of UNITS) for (const a of p.split('|')) UNIT_CANON.set(a, c);
const UNIT_RX = new RegExp(
  `(\\d+(?:[.,]\\d+)?)\\s*(${UNITS.map(([, p]) => p).join('|')})\\.?(?![0-9A-Za-zА-Яа-яЁёЎўҚқҒғҲҳ])`,
  'gi',
);
const WORD = /[0-9A-Za-zА-Яа-яЁёЎўҚқҒғҲҳ'’`&]+(?:-[0-9A-Za-zА-Яа-яЁёЎўҚқҒғҲҳ'’`&]+)*/g;
const ACRONYMS = new Set(['USB', 'LED', 'AUX', 'PET', 'PP', 'XL', 'XXL', 'TM', 'UHT', 'BBQ', 'HD', 'TV', 'A4', 'MI']);

const fmtNum = (n: string) => {
  let s = n.replace('.', ',');
  if (s.includes(',')) {
    s = s.replace(/0+$/, '').replace(/,$/, '');
    if (s.startsWith(',')) s = '0' + s;
  }
  return s;
};

const matchCase = (src: string, rep: string) =>
  src.length > 1 && src === src.toUpperCase() && src !== src.toLowerCase()
    ? rep.toUpperCase()
    : src[0] !== src[0].toLowerCase()
      ? rep[0].toUpperCase() + rep.slice(1)
      : rep;

function fixCase(s: string): string {
  const letters = [...s].filter((c) => /\p{L}/u.test(c));
  const upper = letters.filter((c) => c !== c.toLowerCase()).length;
  if (letters.length > 3 && upper / letters.length > 0.7) {
    s = s
      .split(/(\s+)/)
      .map((w) => (ACRONYMS.has(w.replace(/[,.]/g, '')) ? w : w.toLowerCase()))
      .join('');
  } else {
    s = s.replace(/(?<![\p{L}])([A-ZА-ЯЁЎҚҒҲ][A-ZА-ЯЁЎҚҒҲ'’]{3,})(?![\p{L}])/gu, (m) =>
      ACRONYMS.has(m) ? m : m[0] + m.slice(1).toLowerCase(),
    );
  }
  return s ? s[0].toUpperCase() + s.slice(1) : s;
}

interface BrandForm {
  latin: string;
  cyrillic?: string;
}
let brandIndex: Map<string, BrandForm> | null = null;
let spellIndex: Map<string, [string, string]> | null = null;
const UZ_WORD_MAP = new Map(UZ_WORDS.map(([k, v]) => [k, v]));

/** Brand spellings (importKey of each spelling → brand), built-in brand list included. */
const brandIndexCache = new WeakMap<object, Map<string, BrandForm>>();
function getBrandIndex(extra: Array<{ latin: string; cyrillic?: string; aliases?: string[] }> = []): Map<string, BrandForm> {
  if (!extra.length && brandIndex) return brandIndex;
  const cached = extra.length ? brandIndexCache.get(extra) : undefined;
  if (cached) return cached;
  const idx = new Map<string, BrandForm>();
  const add = (form: string, b: BrandForm) => {
    const k = importKey(form);
    if (k) idx.set(k, b);
  };
  for (const [latin, forms] of IMPORT_BRANDS) {
    const cyr = forms.find((f) => CYR.test(f));
    const b = { latin, cyrillic: cyr ? cyr[0].toUpperCase() + cyr.slice(1) : undefined };
    add(latin, b);
    forms.forEach((f) => add(f, b));
  }
  for (const e of extra) {
    const b = { latin: e.latin, cyrillic: e.cyrillic };
    add(e.latin, b);
    if (e.cyrillic) add(e.cyrillic, b);
    (e.aliases ?? []).forEach((f) => add(f, b));
  }
  if (!extra.length) brandIndex = idx;
  else brandIndexCache.set(extra, idx);
  return idx;
}

function getSpellIndex(): Map<string, [string, string]> {
  if (!spellIndex) spellIndex = new Map(SPELLING_FIXES.map(([k, lat, cyr]) => [k, [lat, cyr]]));
  return spellIndex;
}

/** Goods sold by the litre or kilo: "гель 2,1 мл" is 2.1 litres. */
const LIQUID = /гел|gel|порош|poro|kukun|масл|maslo|yog'|напит|napit|сок |вода|suv|шамп|жидк|кондиц|dishwash|персил|persil|ariel/i;

export interface CleanChange {
  kind: 'prefix' | 'unit' | 'brand' | 'spelling';
  from: string;
  to: string;
}

/**
 * Tidies a till name. The store's own text is kept elsewhere (nameOriginal);
 * this only feeds the Latin / Cyrillic name step and matching.
 */
export function cleanProductName(
  name: string,
  brands: Array<{ latin: string; cyrillic?: string; aliases?: string[] }> = [],
  changes: CleanChange[] = [],
): string {
  const original = name.normalize('NFKC').replace(/[\t ]/g, ' ').split(/\s+/).filter(Boolean).join(' ');
  let s = original
    .replace(/^\s*NA_/, '')
    .replace(/\(барча турдаги\)/g, ' ')
    .replace(/, жумладан шинниси/g, '')
    .replace(/\s+[-–—]\s+/g, ' ')
    .replace(/\s*,(?!\d)\s*/g, ', ')
    .replace(/,\s*,/g, ',');
  s = s.split(/\s+/).filter(Boolean).join(' ').replace(/^[\s,.\-/]+|[\s,.\-/]+$/g, '');
  if (s !== original) changes.push({ kind: 'prefix', from: original, to: s });

  const withUnits = s.replace(UNIT_RX, (_m, n: string, u: string) => {
    const unit = UNIT_CANON.get(u.toLowerCase()) ?? u;
    // "0,5 ml" on a bottle is half a litre, "0,4 g" of anything is 400 grams
    const v = Number(n.replace(',', '.'));
    const tiny = (/^0[.,]\d/.test(n) && v >= 0.1) || (v < 10 && (/[.,]\d{3}$/.test(n) || (/[.,]\d/.test(n) && LIQUID.test(s))));
    return `${fmtNum(n)} ${tiny && unit === 'ml' ? 'l' : tiny && unit === 'g' ? 'kg' : unit}`;
  });
  if (withUnits !== s) changes.push({ kind: 'unit', from: s, to: withUnits });
  s = fixCase(withUnits);

  const bIdx = getBrandIndex(brands);
  const sIdx = getSpellIndex();
  const words = [...s.matchAll(WORD)];
  let out = '';
  let last = 0;
  for (let i = 0; i < words.length; ) {
    let hit: { n: number; rep: string } | null = null;
    for (const n of [3, 2, 1]) {
      if (i + n > words.length) continue;
      const span = words.slice(i, i + n);
      let spacedOnly = true;
      for (let k = 0; k < n - 1; k++) {
        const gap = s.slice(span[k].index! + span[k][0].length, span[k + 1].index!);
        if (!/^\s+$/.test(gap)) spacedOnly = false;
      }
      if (!spacedOnly) continue;
      const b = bIdx.get(importKey(span.map((w) => w[0]).join(' ')));
      if (b) {
        const src = span.map((w) => w[0]).join(' ');
        hit = { n, rep: CYR.test(src) && b.cyrillic ? b.cyrillic : b.latin };
        break;
      }
    }
    if (!hit) {
      const w = words[i][0];
      const k = importKey(w);
      for (const sfx of ['li', 'lik']) {
        const stem = k.slice(0, -sfx.length);
        if (k.endsWith(sfx) && stem.length >= 4 && bIdx.has(stem)) {
          const b = bIdx.get(stem)!;
          hit = { n: 1, rep: (CYR.test(w) && b.cyrillic ? b.cyrillic : b.latin) + w.slice(-sfx.length) };
          break;
        }
      }
      if (!hit && CYR.test(w)) {
        const uz = UZ_WORD_MAP.get(w.toLowerCase().replace(/ё/g, 'е'));
        if (uz) hit = { n: 1, rep: matchCase(w, uz) };
      }
      const fix = sIdx.get(k);
      if (!hit && fix) {
        const rep = CYR.test(w) ? fix[1] : fix[0];
        if (rep.toLowerCase() !== w.toLowerCase()) hit = { n: 1, rep: matchCase(w, rep) };
      }
    }
    if (hit) {
      const a = words[i].index!;
      const endWord = words[i + hit.n - 1];
      const b = endWord.index! + endWord[0].length;
      const from = s.slice(a, b);
      out += s.slice(last, a) + hit.rep;
      last = b;
      if (from !== hit.rep) changes.push({ kind: /\p{L}/u.test(hit.rep) && bIdx.has(importKey(hit.rep)) ? 'brand' : 'spelling', from, to: hit.rep });
      i += hit.n;
    } else i += 1;
  }
  return out + s.slice(last);
}

// ───────────────────────── sections ─────────────────────────

const RULES = [...PRIORITY_RULES, ...IMPORT_RULES].map((r) => ({ ...r, rx: new RegExp(r.pattern) }));
const BRAND_RULES = BRAND_SECTIONS.map((b) => ({ ...b, rx: new RegExp(`(?<![a-z])${b.key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?![a-z])`) }));
const SIZE_RX = /\d+ ?(g|ml|l|gr)\b/;

export interface ProductClass {
  /** Detailed category ("Shirinliklar", "O'yinchoqlar"). */
  label: string;
  group: ImportGroup;
  section: ProductCategoryId | null;
  /** "rule" — a product word decided it; "brand" — only the brand did (less sure). */
  by: 'rule' | 'brand';
}

/**
 * The product's section from its name. null when the name doesn't say what
 * the product is ("Buri", "Nadi") — such rows wait for the store to explain.
 * `byWeight`: sold by kg (loose fruit and vegetables).
 */
export function classifyProduct(name: string, byWeight = false): ProductClass | null {
  const key = importKey(name);
  for (const r of RULES) {
    if (!r.rx.test(key)) continue;
    // "Jolly anor 100 g" is a drink or a sweet, not a pomegranate
    if (r.section === 'MEVA_SABZAVOT' && !byWeight && SIZE_RX.test(key)) continue;
    return { label: r.label, group: r.group, section: r.section, by: 'rule' };
  }
  for (const b of BRAND_RULES) {
    if (b.rx.test(key)) return { label: b.label, group: b.group, section: b.section, by: 'brand' };
  }
  return null;
}

// ───────────────────────── matching ─────────────────────────

const FILLER = new Set(FILLER_WORDS);
const VARIANT = new Set([...VARIANT_WORDS, ...Object.keys(FLAVOR_SYNONYMS).map(importKey)]);
const PURPOSE = new Set([...PURPOSE_WORDS, ...VARIANT]);
const DESCRIPTION = new Set(DESCRIPTION_WORDS);

const FLAVOR_OF = new Map<string, string>();
for (const [name, forms] of Object.entries(FLAVOR_SYNONYMS)) {
  const canon = importKey(name);
  FLAVOR_OF.set(canon, canon);
  for (const f of forms) for (const w of importKey(f).split(' ')) if (w) FLAVOR_OF.set(w, canon);
}
const PACKAGE_OF = new Map<string, string>();
const KIND_OF = new Map<string, string>();
for (const [kind, forms] of Object.entries(PACKAGE_WORDS)) for (const f of forms) PACKAGE_OF.set(importKey(f), kind);
/** Container nouns ("butilka", "banka", "stakan"…) → their kind: see PACKAGE_NOUNS. */
const CONTAINER_OF = new Map<string, string>();
for (const [kind, forms] of Object.entries(PACKAGE_NOUNS)) for (const f of forms) CONTAINER_OF.set(importKey(f), kind);
const KIND = new Set<string>();
for (const [name, forms] of Object.entries(PRODUCT_KIND_WORDS)) {
  const canon = importKey(name);
  KIND.add(canon);
  KIND_OF.set(canon, canon);
  for (const f of forms) for (const w of importKey(f).split(' ')) if (w) KIND_OF.set(w, canon);
}
const DEFAULT_FLAVOR = new Map(Object.entries(BRAND_DEFAULT_FLAVOR).map(([b, f]) => [importKey(b), importKey(f)]));
/** Produce word (any language / spelling) → its one Uzbek form, as importKey gives it. */
const PRODUCE_OF = new Map<string, string>();
for (const [name, forms] of Object.entries(PRODUCE_SYNONYMS)) {
  const canon = importKey(name);
  PRODUCE_OF.set(canon, canon);
  for (const f of forms) {
    const k = importKey(f);
    if (k && !k.includes(' ')) PRODUCE_OF.set(k, canon);
  }
}
/** The one-form produce words ("pomidor", "sivit", "kasnic"…). */
export const PRODUCE = new Set(PRODUCE_OF.values());
const HERB = new Set(HERB_WORDS.map(importKey));
/** "zelen" / "ko'kat" next to a herb's name: the till's section word, not part of the name. */
const GREENS = new Set(['zelen', 'zelenyy', "ko'kat", "ko'kati", "ko'katlar"].map(importKey));
/** Produce written as two words, or with a word that adds nothing ("osh ko'k", "rayhon bargi"). */
const PRODUCE_PHRASES: Array<[RegExp, string]> = [
  [/(^| )os kok( |$)/g, '$1kasnic$2'],
  [/(^| )(rayhon|bazilik|reyhon) bar(g|gi|gli|k)( |$)/g, '$1rayhon$4'],
];

/**
 * Words of a name as matching sees them: flavour words in any language fold to
 * one form ("orange" = "apelsin" = "апельсиновый"), the Uzbek "-da" / "-li"
 * endings on packaging words are dropped ("bankada" = "banka"), and the
 * package is taken out of the words:
 *  - `pack`: the kind a material word says for sure — plastic bottle, glass,
 *    can or carton (two different kinds make two products);
 *  - `packs`: everything the name says about its package, as one label
 *    ("pet", "glass", "can", "carton", or a container noun's kind: "bottle",
 *    "cup", "bag", "pack", "box", "vacuum"); a material wins over a noun
 *    ("PET butilka" = "pet", "shisha banka" = "glass"). Null when the name says
 *    nothing, or names two materials (nothing sure).
 * A name that doesn't say the package fits any (see packsCompare).
 */
export function matchParts(key: string): { words: string[]; pack: string | null; packs: string | null } {
  const kinds = new Set<string>();
  const nouns = new Set<string>();
  // "ж/б", "ж.б", "ж/банка": the tin can; "с/б", "ст/бут": glass; "пл/бут": plastic bottle
  if (/(^| )(j|z) ?[./]?b(anka)?\.?( |$)/.test(key)) kinds.add('can');
  if (/(^| )(c|s) [./]?b\.?( |$)|(^| )(c|s)\/b\.?( |$)|(^| )st ?[./]?but\.?( |$)/.test(key)) kinds.add('glass');
  if (/(^| )pl ?[./]?but\.?( |$)/.test(key)) kinds.add('pet');
  key = key.replace(/(^| )(st|pl) ?[./]?(but\.?)(?= |$)/g, '$1$3');
  const words: string[] = [];
  // "без сахара", "sugar free": the sugar-free drink, written out
  key = key.replace(/(^| )bez sahar[a-z]*/g, '$1zero').replace(/(^| )sugar ?fr(ee|i)\b/g, '$1zero');
  // a lone "z" closing a drink's name after its volume ("Koka Cola 0,5 l z") is how stores shorten Zero;
  // "z banka" / "z b" is the tin can, and a name without litres keeps "z" as nothing ("Elma Z")
  for (const [rx, to] of PRODUCE_PHRASES) key = key.replace(rx, to);
  const zeroMark = /(^| )z$/.test(key) && nameSizes(key).some((x) => x.c === 'v');
  if (zeroMark) words.push('zero');
  // "0,5 л.zero": a word glued to the unit with a dot is still a word
  for (const raw of nameWords(key.replace(/([a-z])\.(?=[a-z])/g, '$1 '))) {
    let w = raw.replace(/\.+$/, '');
    if (!w || FILLER.has(w)) continue;
    if (w.length > 5 && w.endsWith('da') && (PACKAGE_OF.has(w.slice(0, -2)) || CONTAINER_OF.has(w.slice(0, -2)) || DESCRIPTION.has(w.slice(0, -2)))) w = w.slice(0, -2);
    const kind = PACKAGE_OF.get(w);
    if (kind) {
      kinds.add(kind);
      continue;
    }
    // a container after the product's own words is its pack; first in the name it is the product ("Paket mayka")
    const noun = CONTAINER_OF.get(w);
    if (noun && words.length) {
      nouns.add(noun);
      continue;
    }
    if (w === 'j' || w === 'z') continue;
    words.push(FLAVOR_OF.get(w) ?? KIND_OF.get(w) ?? PRODUCE_OF.get(w) ?? w);
  }
  const out = new Set(words);
  if (words.some((w) => HERB.has(w))) for (const g of GREENS) out.delete(g);
  const pack = kinds.size === 1 ? [...kinds][0] : null;
  const packs = kinds.size ? pack : nouns.size ? [...nouns].sort().join('+') : null;
  return { words: [...out], pack, packs };
}

/** Uzbek words for the package labels of matchParts().packs, for the review list. */
const PACK_LABEL: Record<string, string> = { pet: 'plastik', glass: 'shisha', can: 'banka', carton: 'tetrapak', bottle: 'butilka', cup: 'stakan', bag: 'paket', pack: 'pachka', box: 'karobka', vacuum: 'vakuum' };
export const packLabel = (packs: string) => packs.split('+').map((p) => PACK_LABEL[p] ?? p).join(' ');

/**
 * Two names' packages (matchParts().packs): 'same' — both say the same;
 * 'one' — only one name, or neither, says it (no difference: the owner's rule);
 * 'differ' — both say it and say different things (glass against can, or
 * "butilka" against "PET"): never one product without a person.
 */
export function packsCompare(a: string | null, b: string | null): 'same' | 'one' | 'differ' {
  if (!a || !b) return 'one';
  return a === b ? 'same' : 'differ';
}

/**
 * The flavour a brand has when the name doesn't say one: plain "Fanta 0,5" is
 * the orange one, so "Fanta apelsin 0,5" is the same bottle. Only for brands
 * whose plain product is one flavour.
 */
function dropDefaultFlavor(a: Set<string>, b: Set<string>): void {
  const flavours = (s: Set<string>) => [...s].filter((w) => FLAVOR_OF.has(w));
  const fa = flavours(a);
  const fb = flavours(b);
  if (fa.length && fb.length) return;
  const [has, other] = fa.length ? [a, b] : [b, a];
  const list = fa.length ? fa : fb;
  if (list.length !== 1) return;
  for (const brand of has) {
    if (other.has(brand) && DEFAULT_FLAVOR.get(brand) === list[0]) {
      has.delete(list[0]);
      return;
    }
  }
}

const LCS_MASKS = new Int32Array(128 * 8);
const LCS_ROW = new Int32Array(8);
/**
 * Longest common subsequence, 32 letters at a time (bit-parallel): the same
 * number as the plain table, many times faster, so a store file with tens of
 * thousands of rows can be compared inside one request.
 */
function lcs(a: string, b: string): number {
  const n = a.length;
  const m = b.length;
  if (!n || !m) return 0;
  const w = (n + 31) >> 5;
  if (w > 8 || !isAscii(a) || !isAscii(b)) return lcsTable(a, b);
  for (let i = 0; i < n; i++) LCS_MASKS[a.charCodeAt(i) * 8 + (i >> 5)] |= 1 << (i & 31);
  for (let k = 0; k < w; k++) LCS_ROW[k] = -1;
  for (let j = 0; j < m; j++) {
    const at = b.charCodeAt(j) * 8;
    let carry = 0;
    for (let k = 0; k < w; k++) {
      const s = LCS_ROW[k];
      const u = s & LCS_MASKS[at + k];
      const sum = (s >>> 0) + (u >>> 0) + carry;
      carry = sum > 0xffffffff ? 1 : 0;
      LCS_ROW[k] = (sum | 0) | (s & ~u);
    }
  }
  let zeros = 0;
  for (let i = 0; i < n; i++) if (!((LCS_ROW[i >> 5] >>> (i & 31)) & 1)) zeros++;
  for (let i = 0; i < n; i++) LCS_MASKS[a.charCodeAt(i) * 8 + (i >> 5)] = 0;
  return zeros;
}
function isAscii(s: string): boolean {
  for (let i = 0; i < s.length; i++) if (s.charCodeAt(i) > 127) return false;
  return true;
}
function lcsTable(a: string, b: string): number {
  let prev = new Array<number>(b.length + 1).fill(0);
  for (let i = 1; i <= a.length; i++) {
    const cur = new Array<number>(b.length + 1).fill(0);
    for (let j = 1; j <= b.length; j++) cur[j] = a[i - 1] === b[j - 1] ? prev[j - 1] + 1 : Math.max(prev[j], cur[j - 1]);
    prev = cur;
  }
  return prev[b.length];
}
/** Similarity 0–100 (same as rapidfuzz's ratio). */
export function similarity(a: string, b: string): number {
  if (!a.length && !b.length) return 100;
  return (200 * lcs(a, b)) / (a.length + b.length);
}
const sortRatio = (a: string[], b: string[]) => similarity([...a].sort().join(' '), [...b].sort().join(' '));
/** Compares two word sets; `a` and `b` are sorted. */
function setRatio(a: string[], as: Set<string>, b: string[], bs: Set<string>): number {
  let t0 = '';
  let da = '';
  let db = '';
  for (const x of a) {
    if (bs.has(x)) t0 += t0 ? ` ${x}` : x;
    else da += da ? ` ${x}` : x;
  }
  for (const x of b) if (!as.has(x)) db += db ? ` ${x}` : x;
  if (t0 && (!da || !db)) return 100;
  const t1 = t0 && da ? `${t0} ${da}` : t0 || da;
  const t2 = t0 && db ? `${t0} ${db}` : t0 || db;
  // t0 opens both longer texts, so its own score needs no comparing
  const lead = t0 ? Math.max((200 * t0.length) / (t0.length + t1.length), (200 * t0.length) / (t0.length + t2.length)) : 0;
  return Math.max(lead, similarity(t1, t2));
}
const sorted = (s: Set<string>) => [...s].sort();

/** similarity(a, b) >= min, without comparing words whose lengths already rule it out. */
export const alike = (a: string, b: string, min: number) => 200 * Math.min(a.length, b.length) >= min * (a.length + b.length) && similarity(a, b) >= min;

const numKey = (x: string) => {
  const s = x.replace(',', '.');
  return s.includes('.') ? s.replace(/0+$/, '').replace(/\.$/, '') : s;
};
/**
 * Every way a till writes a unit (as importKey gives it) → kind and how many
 * base units it holds: grams (m), millilitres (v) or pieces (c). "0,9 L" and
 * "900 ml" both come out as 900 ml, "0,06 kg" and "60 gr" as 60 g, "1 000 ml"
 * as 1000 ml.
 */
const UNIT_BASE: Record<string, [string, number]> = {
  g: ['m', 1], gr: ['m', 1], gram: ['m', 1], grm: ['m', 1], kg: ['m', 1000], kgr: ['m', 1000], mg: ['m', 0.001],
  ml: ['v', 1], l: ['v', 1000], lt: ['v', 1000], ltr: ['v', 1000], litr: ['v', 1000],
  dona: ['c', 1], sht: ['c', 1], ta: ['c', 1], tali: ['c', 1], li: ['c', 1],
};
const UNIT_NAMES = 'kgr|kg|mg|gram|grm|gr|g|ml|litr|ltr|lt|l|dona|sht|tali|ta|li';
const SIZE_TOKEN = new RegExp(`(\\d+(?:[.,]\\d+)?)\\s*(${UNIT_NAMES})?(?![a-z])`, 'g');
/** "1 000 ml", "1 500 g": a thousands gap inside a gram / millilitre size. */
const THOUSANDS = /(?<![\d.,])([1-9]\d?) (\d{3})(?=\s*(?:ml|g|gr|gram|grm)(?![a-z]))/g;

/** Numbers in the name with their kind (m = weight, v = volume, c = count), in base units. */
export function nameSizes(key: string): Array<{ v: string; c?: string }> {
  const out = new Map<string, { v: string; c?: string }>();
  key = key.replace(THOUSANDS, '$1$2');
  for (const m of key.matchAll(SIZE_TOKEN)) {
    const n = Number(m[1].replace(',', '.'));
    const unit = m[2] ? UNIT_BASE[m[2]] : undefined;
    const v = unit ? String(+(n * unit[1]).toFixed(3)) : numKey(m[1]);
    const prev = out.get(v);
    out.set(v, { v, c: prev?.c ?? unit?.[0] });
  }
  return [...out.values()].sort((a, b) => (a.v < b.v ? -1 : 1));
}
/** A decimal written with no unit after it ("0,5", "1.5"), not a fat or juice percentage. */
const BARE_DECIMAL = new RegExp(`(?<!\\d|\\d[.,])(\\d+[.,]\\d+)(?!\\d|[.,]\\d)(?!\\s*%)(?!\\s*(?:${UNIT_NAMES})(?![a-z]))`, 'g');
/** Milk drinks sold in bottles by the litre (only together with the dairy section). */
const MILK_DRINK = /(?<![a-z])(kefir|sut|suti|moloko|ayran|ayron|katik|katigi|tan|bifidok)(?![a-z])/;

/**
 * A drink: water, soda, juice, energy drink, or a bottled milk drink (kefir,
 * sut, ayran). `section` is the product's own section when known (the card's
 * category, the row's section); otherwise the name's words decide.
 */
export function isDrinkName(key: string, section?: string | null): boolean {
  const sec = section && section !== 'ANIQLANMAGAN' ? section : classifyProduct(key)?.section;
  if (sec === 'ICHIMLIK') return true;
  return sec === 'SUT_TUXUM' && MILK_DRINK.test(key);
}

/**
 * Drinks written with no unit in the till file: "Coca-Cola 0,5", "0.5 ж/б",
 * "Pepsi 1,5", "Fanta 0.33". On a drink a lone decimal from 0.2 to 3.0 is
 * litres, so it is read as millilitres ("0,5" → 500 ml) and `bare` is true: a
 * match made through it is only a lead (see AutoMatcher / MatchIndex).
 * Nothing changes when the name already gives a weight or volume, has no such
 * number or has two, or is not a drink ("Non 3500", "Uzum 66-068", tea "95").
 */
export function drinkSizes(
  key: string,
  sizes: Array<{ v: string; c?: string }>,
  section?: string | null,
): { sizes: Array<{ v: string; c?: string }>; bare: boolean } {
  if (sizes.some((x) => x.c === 'v' || x.c === 'm')) return { sizes, bare: false };
  const hits = [...key.matchAll(BARE_DECIMAL)].map((m) => m[1]).filter((n) => {
    const v = Number(n.replace(',', '.'));
    return v >= 0.2 && v <= 3;
  });
  if (hits.length !== 1 || !isDrinkName(key, section)) return { sizes, bare: false };
  const from = numKey(hits[0]);
  const ml = String(+(Number(from) * 1000).toFixed(3));
  if (sizes.some((x) => x.v === ml)) return { sizes, bare: false };
  const out = sizes.map((x) => (x.v === from && !x.c ? { v: ml, c: 'v' } : x)).sort((a, b) => (a.v < b.v ? -1 : 1));
  return { sizes: out, bare: true };
}
/**
 * Pack size and every other number in the name (fat %, count): all must
 * agree — "0,5 l" = "500 ml" = "500"; but "5 l" ≠ "5 kg".
 */
export function nameNumbers(key: string): string {
  return nameSizes(key).map((x) => x.v).join('|');
}
/**
 * How two pack sizes compare: "same" (every number agrees: "0,5 l" = "500 ml"),
 * "unit" (the numbers agree but one is weight and the other volume) or null.
 * Below 1000 grams / millilitres stores write either for the same pack
 * ("Sting 449 g" = "0,449 L"); a big pack in kg against one in litres
 * ("Vim gel 5 kg" / "Vim 5 L") is left for a person to decide.
 */
function sizesCompare(a: Array<{ v: string; c?: string }>, b: Array<{ v: string; c?: string }>): 'same' | 'unit' | null {
  if (a.length !== b.length) return null;
  let unit = false;
  for (let i = 0; i < a.length; i++) {
    const x = a[i];
    const y = b[i];
    if (x.v !== y.v) return null;
    if (!x.c || !y.c || x.c === y.c) continue;
    if (x.c === 'c' || y.c === 'c') return null;
    if (Number(x.v) >= 1000) unit = true;
  }
  return unit ? 'unit' : 'same';
}

/**
 * A word as it sounds, so one brand written two ways meets itself: "Koka" =
 * "Coca", "Chokokrem" ≈ "Chococream", "Femili" ≈ "Family", "Dizzi" = "Dizzy",
 * "Xopster" = "Hopster". Used only to find candidates and to pair a misspelt
 * word with its twin, never to decide on its own.
 */
export function soundKey(w: string): string {
  let k = soundCache.get(w);
  if (k === undefined) {
    if (soundCache.size > 200_000) soundCache.clear();
    soundCache.set(w, (k = soundOf(w)));
  }
  return k;
}
const soundCache = new Map<string, string>();
function soundOf(w: string): string {
  return w
    .replace(/sh/g, '1')
    .replace(/ch/g, '2')
    .replace(/ph/g, 'f')
    .replace(/c(?=[eiy])/g, 's')
    .replace(/[cq]/g, 'k')
    .replace(/x/g, 'h')
    .replace(/w/g, 'v')
    .replace(/y/g, 'i')
    .replace(/ea/g, 'e')
    .replace(/(.)\1+/g, '$1');
}
const GLUED_SIZE = new RegExp(`^[\\d.,]+(${UNIT_NAMES})$`);
export function nameWords(key: string): string[] {
  return key.split(/[^a-z0-9%.]+/).filter((w) => w && !FILLER.has(w) && !/^[\d.,%]+$/.test(w) && !GLUED_SIZE.test(w));
}

export interface CatalogueItem {
  id: string;
  name: string;
  /**
   * The product's other names (the store's own text, the Uzbek Latin and the
   * Russian form): a Russian name like "Кофе Черная карта" only meets the Uzbek
   * "Qahva qora karta" through the translated form.
   */
  names?: Array<string | null | undefined>;
  /** Prices other stores ask for it (so a match can be checked by price). */
  prices: number[];
  /** Sold by the kilo (Product.unit "kg"); left out when unknown. */
  byWeight?: boolean;
  /** The product's section (Product.category, e.g. "MEVA_SABZAVOT"), when known. */
  category?: string | null;
}

/**
 * same — one product, join the prices; unsure — very likely one product but
 * something a rule can't settle (price gap, only one name says the size, kg
 * against litres): a person decides, no new card is opened meanwhile;
 * different — another product.
 */
export type MatchVerdict = 'same' | 'unsure' | 'different';

export interface MatchResult {
  productId: string;
  verdict: MatchVerdict;
  /**
   * Why "same": names equal after folding, only packaging/description words
   * differ, one name adds detail, the main part agrees, or (size) the names
   * agree but only one says the pack size and the price is within 10%.
   */
  reason?: 'equal' | 'description' | 'detail' | 'main' | 'size';
  /** Why "unsure": the price is too far apart, only one name gives the size, or weight against volume. */
  unsure?: 'price' | 'size' | 'unit' | 'words';
  /** Words only one of the two names has. */
  diff: string[];
  score: number;
}

/** Price gap (share of the higher price) up to which two prices may still be one product. */
const priceGap = (price: number | null | undefined, prices: number[]): number | null => {
  if (!price || !prices.length) return null;
  return Math.min(...prices.map((p) => Math.abs(price - p) / Math.max(price, p)));
};

/** A name's words folded by sound, for comparing two whole names ("koka cola" ≈ "coca cola"). */
const soundSet = (s: Set<string>) => new Set([...s].map((w) => (w.length >= 4 ? soundKey(w) : w)));

/**
 * Finds the same product in the catalogue. A brand, flavour, colour, purpose,
 * package or pack size that differs keeps two products apart; a name written
 * another way (script, spelling, brand as it sounds, word order, extra words)
 * doesn't. Every name form of a catalogue product is tried (store text, Latin,
 * Cyrillic, Russian). Then:
 *  - names equal after folding → same (price within 40%);
 *  - only packaging / description words differ → same (price within 20%);
 *  - one name adds detail and shares 2+ real words → same (price within 15%);
 *  - one name only adds words to the main part → same (price within 10%);
 *  - only one name gives the pack size → same when the words agree and the price is within 10%;
 *  - grams against millilitres under 1000 count as one size ("Sting 449 g" = "0,449 L");
 * and when the words agree but the price (up to 50% apart), a one-sided size
 * or kg-against-litres leaves a doubt → unsure (a person decides, see plan.ts).
 * A clearly different price (more than 50% apart) keeps them apart.
 */
export class MatchIndex {
  private items: Array<{ id: string; words: Set<string>; sound: Set<string>; wordList: string[]; soundList: string[]; pack: string | null; packs: string | null; nums: string; sizes: Array<{ v: string; c?: string }>; bare: boolean; prices: number[] }> = [];
  private byWord = new Map<string, number[]>();

  constructor(catalogue: CatalogueItem[]) {
    for (const c of catalogue) this.add(c);
  }

  /** Adds one product (e.g. a new one from the file being read, so repeats in the file join it). */
  add(c: CatalogueItem): void {
    const seen = new Set<string>();
    for (const name of [c.name, ...(c.names ?? [])]) {
      if (!name) continue;
      const key = importKey(name);
      if (!key || seen.has(key)) continue;
      seen.add(key);
      this.addForm(c.id, key, c.prices, c.category);
    }
  }

  private addForm(id: string, key: string, prices: number[], category?: string | null): void {
    const parts = matchParts(key);
    const words = new Set(parts.words);
    if (!words.size) return;
    const { sizes, bare } = drinkSizes(key, nameSizes(key), category);
    const sound = soundSet(words);
    const i = this.items.push({ id, words, sound, wordList: sorted(words), soundList: sorted(sound), pack: parts.pack, packs: parts.packs, nums: sizes.map((x) => x.v).join('|'), sizes, bare, prices }) - 1;
    for (const w of words) {
      if (DESCRIPTION.has(w) && words.size > 1) continue;
      // whole word, its first three letters (a misspelt word still finds it) and how it sounds (Koka = Coca)
      for (const k of lookupKeys(w)) {
        const list = this.byWord.get(k);
        if (list) list.push(i);
        else this.byWord.set(k, [i]);
      }
    }
  }

  /**
   * `names`: the cleaned name and the store's original text; both are tried.
   * `section`: the row's section when known (a drink's bare "0,5" is litres, see drinkSizes).
   */
  find(names: string[], price?: number | null, skip?: (productId: string) => boolean, section?: string | null): MatchResult | null {
    let best: { rank: [number, number]; res: MatchResult } | null = null;
    const RANK: Record<MatchVerdict, number> = { same: 2, unsure: 1, different: 0 };
    for (const name of names) {
      const key = importKey(name);
      const parts = matchParts(key);
      const words = parts.words;
      const set = new Set(words);
      if (!set.size) continue;
      const sound = soundSet(set);
      const setList = sorted(set);
      const soundList = sorted(sound);
      const { sizes, bare } = drinkSizes(key, nameSizes(key), section);
      const nums = sizes.map((x) => x.v).join('|');
      // candidate → how the sizes compare ('same' | 'unit' | 'one' = only one name gives a size)
      const cand = new Map<number, 'same' | 'unit' | 'one'>();
      for (const w of set) {
        for (const k of lookupKeys(w)) {
          for (const i of this.byWord.get(k) ?? []) {
            const it = this.items[i];
            if (cand.has(i) || skip?.(it.id)) continue;
            const sc = it.nums === nums ? sizesCompare(sizes, it.sizes) : null;
            if (sc) cand.set(i, sc);
            else if (!nums !== !it.nums) cand.set(i, 'one');
          }
        }
      }
      const scored = [...cand.keys()]
        .map((i) => {
          const it = this.items[i];
          const sr = Math.max(setRatio(setList, set, it.wordList, it.words), setRatio(soundList, sound, it.soundList, it.sound));
          if (sr >= 70) return { i, set: sr };
          const folded = foldTo(set, it.words);
          return { i, set: folded ? setRatio(sorted(folded), folded, it.wordList, it.words) : sr };
        })
        .filter((c) => c.set >= 70)
        // many names score 100 on the shared words alone; the closest whole name goes first
        .map((c) => ({ ...c, whole: sortRatio(words, [...this.items[c.i].words]) + (cand.get(c.i) === 'same' ? 5 : 0) }))
        .sort((a, b) => b.set - a.set || b.whole - a.whole)
        .slice(0, 20);
      for (const { i, set: sr } of scored) {
        const item = this.items[i];
        const sizeKind = cand.get(i)!;
        const mine = new Set(set);
        const theirs = new Set(item.words);
        dropDefaultFlavor(mine, theirs);
        const onlyA = new Set([...mine].filter((w) => !theirs.has(w)));
        const onlyB = new Set([...theirs].filter((w) => !mine.has(w)));
        // plastic bottle, glass and can, or "butilka" against "PET": both names say the package and
        // say different things — never joined, at most asked (a package on one name only is no difference)
        const packClash = packsCompare(parts.packs, item.packs) === 'differ';
        // a misspelt word, or a brand written as it sounds, cancels its pair on the other side
        const misspelt: string[] = [];
        for (const w of [...onlyA]) {
          // two different flavours or colours are never a misspelling of each other ("ok" white, "kok" green)
          const pair = [...onlyB].find(
            (v) =>
              (alike(w, v, 80) || (w.length >= 4 && v.length >= 4 && alike(soundKey(w), soundKey(v), 80))) &&
              !(FLAVOR_OF.has(w) && FLAVOR_OF.has(v)),
          );
          if (pair) {
            onlyA.delete(w);
            onlyB.delete(pair);
            misspelt.push(w);
          }
        }
        // one name glues two words that the other writes apart ("FrutoNyanya" / "fruto nyanya")
        for (const [one, two] of [[onlyA, onlyB], [onlyB, onlyA]] as const) {
          for (const w of [...one]) {
            const parts2 = [...two];
            const hit = parts2.flatMap((x) => parts2.filter((y) => y !== x).map((y) => [x, y])).find(([x, y]) => x + y === w);
            if (hit) {
              one.delete(w);
              two.delete(hit[0]);
              two.delete(hit[1]);
              misspelt.push(w);
            }
          }
        }
        const diff = [...onlyA, ...onlyB];
        // Zero or Light on one side only: maybe the same drink written short, maybe not — a person decides
        const sugarWords = diff.filter((d) => !DESCRIPTION.has(d));
        const sugarOnly = sugarWords.length > 0 && sugarWords.every((d) => d === 'zero' || d === 'light');
        const risky = diff.some(isPurposeWord);
        const common = [...set].filter((w) => item.words.has(w) && !DESCRIPTION.has(w));
        // a flavour alone doesn't tie two names: "Malinali pechenye" is not "Malina"
        const anchored = [...common, ...misspelt].some((w) => !FLAVOR_OF.has(w) && !DESCRIPTION.has(w));
        const shared = common.length + misspelt.length;
        // words that name the product itself: not a flavour, not a description
        const real = [...common, ...misspelt].filter((w) => !FLAVOR_OF.has(w) && !DESCRIPTION.has(w)).length;
        const sr2 = sortRatio(words, [...item.words]);
        const gap = priceGap(price, item.prices);
        const within = (tol: number) => (gap == null ? null : gap <= tol);
        const onlyDescription = diff.every((d) => DESCRIPTION.has(d));
        const sideDescription = (s: Set<string>) => [...s].every((d) => DESCRIPTION.has(d));
        const extra = diff.filter((d) => !DESCRIPTION.has(d));
        // tea and juice of one brand: each name says what it is, and they differ
        const typeClash = [...onlyA].some((w) => KIND.has(w)) && [...onlyB].some((w) => KIND.has(w));

        // how well the words agree, and the price gap each level allows
        let level: 'equal' | 'description' | 'detail' | 'main' | null = null;
        if (risky || packClash || typeClash || (!anchored && diff.length)) level = null;
        else if (!diff.length) level = 'equal';
        else if (onlyDescription) level = 'description';
        else if (onlyA.size && onlyB.size && !(sideDescription(onlyA) || sideDescription(onlyB))) level = null;
        else if (shared >= 2 && extra.length < shared) level = 'detail';
        else if (!(onlyA.size && onlyB.size) && shared >= 1 && anchored && extra.length <= 2) level = 'main';
        // one name only says more ("Pringles Paprika chipsi 165 g" / "Pringles 165 g"): never joined, but worth asking
        const wide = !level && !risky && !packClash && !typeClash && anchored && !(onlyA.size && onlyB.size) && !!nums;
        const TOL = { equal: 0.4, description: 0.2, detail: 0.15, main: 0.1 } as const;

        let verdict: MatchVerdict = 'different';
        let reason: MatchResult['reason'];
        let unsure: MatchResult['unsure'];
        // a word paired only by a loose spelling ("limonat" / "limon"), not by how it sounds
        const loosePair = misspelt.some((w) => {
          const v = [...item.words].find((x) => !mine.has(x) && x !== w && (similarity(w, x) >= 80 || similarity(soundKey(w), soundKey(x)) >= 80));
          return !v || (soundKey(v) !== soundKey(w) && similarity(w, v) < 90);
        });
        const agree = level === 'equal' || level === 'description';
        if (level && sizeKind === 'same') {
          const ok = within(TOL[level]);
          // without a price, only names that agree outright are joined
          // one shared word alone ("Kolbasa Lazzat" / "Lazzat") is only a lead, never proof
          if (level === 'main' && shared < 2 && !(nums && extra.length <= 1)) {
            if (ok === true) [verdict, reason, unsure] = ['unsure', level, 'words'];
          } else if (level === 'description' && real < 2 && !nums) {
            // "Orex" / "Yongoq pechenye": one word and a description say too little
            if (ok !== false) [verdict, reason, unsure] = ['unsure', level, 'words'];
          } else if (ok === true || (ok === null && agree)) [verdict, reason] = ['same', level];
          // worth asking only while the price is not clearly different
          else if (gap == null || gap <= (level === 'main' ? 0.25 : 0.5)) [verdict, reason, unsure] = ['unsure', level, 'price'];
        } else if (level && sizeKind === 'one') {
          // only one name gives the size: the words must agree; the price says whether it is that pack
          // one word ("Qulupnay", "Bonduelle") names a flavour or a whole brand, not one pack
          const enough = real >= 2 || (real === 1 && level === 'equal');
          if (agree && enough && !loosePair && within(0.1) === true) [verdict, reason] = ['same', 'size'];
          // a short name ("Magnat") and the full one ("Quddus Magnat 100 g") at the very same price
          else if (level === 'main' && !onlyA.size && !nums && extra.length <= 1 && !loosePair && within(0.05) === true) [verdict, reason] = ['same', 'size'];
          else if ((agree && (gap == null || gap <= 0.35)) || (level === 'detail' && extra.length <= 1 && within(0.2) === true))
            [verdict, reason, unsure] = ['unsure', level, 'size'];
        } else if (sugarOnly && !packClash && !typeClash && anchored && sizeKind !== 'unit' && (gap == null || gap <= 0.25)) {
          [verdict, reason, unsure] = ['unsure', 'main', 'words'];
        } else if (wide && sizeKind === 'same' && within(0.1) === true) {
          [verdict, reason, unsure] = ['unsure', 'main', 'words'];
        } else if (level && sizeKind === 'unit') {
          if (level !== 'main' && (gap == null || gap <= 0.2)) [verdict, reason, unsure] = ['unsure', level, 'unit'];
        }
        // the words agree and only the packages differ: a person decides
        if (packClash && verdict === 'different' && sizeKind === 'same' && !risky && !typeClash && anchored && (gap == null || gap <= 0.2)) {
          const plain = diff.every((d) => DESCRIPTION.has(d)) || (shared >= 2 && extra.length < shared);
          if (plain) [verdict, reason, unsure] = ['unsure', diff.length ? 'description' : 'equal', 'words'];
        }
        if (packClash && verdict === 'unsure') diff.push(packLabel(parts.packs!), packLabel(item.packs!));
        // a drink's size written with no unit ("Pepsi 1,5") against one with litres: joined straight
        // away only when every word agrees and the price is within 30%; otherwise a person looks
        if (verdict === 'same' && bare !== item.bare) {
          const close = price != null && item.prices.length > 0 && Math.min(...item.prices.map((p) => Math.max(price / p, p / price))) <= 1.3;
          if (!(level === 'equal' && !diff.length && real >= 1 && close)) [verdict, unsure] = ['unsure', 'size'];
        }
        const rank: [number, number] = [RANK[verdict], sr2 + sr + (sizeKind === 'same' ? 5 : 0) + (parts.packs === item.packs ? 3 : 0)];
        if (!best || rank[0] > best.rank[0] || (rank[0] === best.rank[0] && rank[1] > best.rank[1])) {
          best = { rank, res: { productId: item.id, verdict, reason, unsure, diff, score: Math.round(Math.max(sr, sr2)) } };
        }
      }
    }
    return best?.res ?? null;
  }
}

/** A purpose or flavour word, or one misspelt ("bolalr"). */
const purposeCache = new Map<string, boolean>();
function isPurposeWord(d: string): boolean {
  let r = purposeCache.get(d);
  if (r === undefined) {
    if (purposeCache.size > 200_000) purposeCache.clear();
    r = PURPOSE.has(d) || [...PURPOSE].some((u) => u.length > 3 && similarity(d, u) >= 88);
    purposeCache.set(d, r);
  }
  return r;
}

/** `a` with each word the other name spells another way ("femili" / "family") in that spelling; null when none is. */
function foldTo(a: Set<string>, b: Set<string>): Set<string> | null {
  let changed = false;
  const out = new Set<string>();
  for (const w of a) {
    let v: string | undefined;
    if (w.length >= 4 && !b.has(w)) {
      for (const x of b) {
        if (x.length >= 4 && !a.has(x) && (alike(w, x, 80) || alike(soundKey(w), soundKey(x), 80))) {
          v = x;
          changed = true;
          break;
        }
      }
    }
    out.add(v ?? w);
  }
  return changed ? out : null;
}

export function lookupKeys(w: string): string[] {
  if (w.length < 4) return [w];
  const sound = soundKey(w);
  // the consonants alone, so a vowel written another way still finds it ("Femili" / "Family")
  const skeleton = sound[0] + sound.slice(1).replace(/[aeiou]/g, '');
  return [w, `~${w.slice(0, 3)}`, `^${sound}`, `#${skeleton}`];
}

export { VARIANT };
