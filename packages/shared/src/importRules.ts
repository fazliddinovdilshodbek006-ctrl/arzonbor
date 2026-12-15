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
  PACKAGE_WORDS,
  BRAND_DEFAULT_FLAVOR,
  PRODUCT_KIND_WORDS,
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

  const withUnits = s.replace(UNIT_RX, (_m, n: string, u: string) => `${fmtNum(n)} ${UNIT_CANON.get(u.toLowerCase()) ?? u}`);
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
const KIND = new Set<string>();
for (const [name, forms] of Object.entries(PRODUCT_KIND_WORDS)) {
  const canon = importKey(name);
  KIND.add(canon);
  KIND_OF.set(canon, canon);
  for (const f of forms) for (const w of importKey(f).split(' ')) if (w) KIND_OF.set(w, canon);
}
const DEFAULT_FLAVOR = new Map(Object.entries(BRAND_DEFAULT_FLAVOR).map(([b, f]) => [importKey(b), importKey(f)]));

/**
 * Words of a name as matching sees them: flavour words in any language fold to
 * one form ("orange" = "apelsin" = "апельсиновый"), the Uzbek "-da" ending on
 * packaging words is dropped ("bankada" = "banka"), and the package kind is
 * taken out as its own field — plastic bottle, glass, can, carton, bag or cup.
 * Two different kinds make two products; a name that doesn't say the kind
 * fits either (price decides). A name that names two kinds says nothing sure.
 */
export function matchParts(key: string): { words: string[]; pack: string | null } {
  const kinds = new Set<string>();
  if (/(^| )(j b|jb|z b|zb)( |$)/.test(key)) kinds.add('can');
  const words: string[] = [];
  // "0,5 л.zero": a word glued to the unit with a dot is still a word
  for (const raw of nameWords(key.replace(/([a-z])\.(?=[a-z])/g, '$1 '))) {
    let w = raw.replace(/\.+$/, '');
    if (!w) continue;
    if (w.length > 5 && w.endsWith('da') && (PACKAGE_OF.has(w.slice(0, -2)) || DESCRIPTION.has(w.slice(0, -2)))) w = w.slice(0, -2);
    const kind = PACKAGE_OF.get(w);
    if (kind) {
      kinds.add(kind);
      continue;
    }
    if (w === 'j' || w === 'z') continue;
    words.push(FLAVOR_OF.get(w) ?? KIND_OF.get(w) ?? w);
  }
  return { words: [...new Set(words)], pack: kinds.size === 1 ? [...kinds][0] : null };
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

function lcs(a: string, b: string): number {
  if (!a.length || !b.length) return 0;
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
function setRatio(a: Set<string>, b: Set<string>): number {
  const inter = [...a].filter((x) => b.has(x)).sort();
  const da = [...a].filter((x) => !b.has(x)).sort();
  const db = [...b].filter((x) => !a.has(x)).sort();
  if (inter.length && (!da.length || !db.length)) return 100;
  const t0 = inter.join(' ');
  const t1 = [t0, da.join(' ')].filter(Boolean).join(' ');
  const t2 = [t0, db.join(' ')].filter(Boolean).join(' ');
  return Math.max(similarity(t0, t1), similarity(t0, t2), similarity(t1, t2));
}

const numKey = (x: string) => {
  const s = x.replace(',', '.');
  return s.includes('.') ? s.replace(/0+$/, '').replace(/\.$/, '') : s;
};
const UNIT_BASE: Record<string, [string, number]> = {
  g: ['m', 1], gr: ['m', 1], gram: ['m', 1], kg: ['m', 1000], mg: ['m', 0.001],
  ml: ['v', 1], l: ['v', 1000], lt: ['v', 1000], litr: ['v', 1000],
  dona: ['c', 1], sht: ['c', 1], ta: ['c', 1], tali: ['c', 1], li: ['c', 1],
};
const SIZE_TOKEN = /(\d+(?:[.,]\d+)?)\s*(kg|mg|gram|gr|g|ml|litr|lt|l|dona|sht|tali|ta|li)?(?![a-z])/g;

/** Numbers in the name with their kind (m = weight, v = volume, c = count), in base units. */
export function nameSizes(key: string): Array<{ v: string; c?: string }> {
  const out = new Map<string, { v: string; c?: string }>();
  for (const m of key.matchAll(SIZE_TOKEN)) {
    const n = Number(m[1].replace(',', '.'));
    const unit = m[2] ? UNIT_BASE[m[2]] : undefined;
    const v = unit ? String(+(n * unit[1]).toFixed(3)) : numKey(m[1]);
    const prev = out.get(v);
    out.set(v, { v, c: prev?.c ?? unit?.[0] });
  }
  return [...out.values()].sort((a, b) => (a.v < b.v ? -1 : 1));
}
/**
 * Pack size and every other number in the name (fat %, count): all must
 * agree — "0,5 l" = "500 ml" = "500"; but "5 l" ≠ "5 kg".
 */
export function nameNumbers(key: string): string {
  return nameSizes(key).map((x) => x.v).join('|');
}
function sizesAgree(a: Array<{ v: string; c?: string }>, b: Array<{ v: string; c?: string }>): boolean {
  return a.length === b.length && a.every((x, i) => x.v === b[i].v && (!x.c || !b[i].c || x.c === b[i].c));
}
const GLUED_SIZE = /^[\d.,]+(kg|mg|gram|gr|g|ml|litr|lt|l|dona|sht|tali|ta|li)$/;
export function nameWords(key: string): string[] {
  return key.split(/[^a-z0-9%.]+/).filter((w) => w && !FILLER.has(w) && !/^[\d.,%]+$/.test(w) && !GLUED_SIZE.test(w));
}

export interface CatalogueItem {
  id: string;
  name: string;
  /** Prices other stores ask for it (so a match can be checked by price). */
  prices: number[];
}

export type MatchVerdict = 'same' | 'different' | 'price_differs';

export interface MatchResult {
  productId: string;
  verdict: MatchVerdict;
  /** Why "same": names equal after folding, only packaging/description words differ, or one name adds detail. */
  reason?: 'equal' | 'description' | 'detail' | 'main';
  /** Words only one of the two names has. */
  diff: string[];
  score: number;
}

const closePrice = (price: number | null | undefined, prices: number[], tol: number): boolean | null => {
  if (!price || !prices.length) return null;
  return prices.some((p) => Math.abs(price - p) / Math.max(price, p) <= tol);
};

/**
 * Finds the same product in the catalogue. The pack size (every number in the
 * name) must be identical; then
 *  - names that differ only in script/spelling/word order → same (price within 40%);
 *  - extra packaging / description words on either side → same (price within 20%);
 *  - one name adds detail to the other and shares 2+ real words → same (price within 20%);
 *  - a flavour, colour, gender or purpose word differs → different
 *    ("Gubka" vs "Gubka dush", "Huggies qiz" vs "Huggies o'g'il").
 */
export class MatchIndex {
  private items: Array<{ id: string; words: Set<string>; pack: string | null; nums: string; sizes: Array<{ v: string; c?: string }>; prices: number[] }> = [];
  private byWord = new Map<string, number[]>();

  constructor(catalogue: CatalogueItem[]) {
    for (const c of catalogue) this.add(c);
  }

  /** Adds one product (e.g. a new one from the file being read, so repeats in the file join it). */
  add(c: CatalogueItem): void {
    const key = importKey(c.name);
    const parts = matchParts(key);
    const words = new Set(parts.words);
    if (!words.size) return;
    const sizes = nameSizes(key);
    const i = this.items.push({ id: c.id, words, pack: parts.pack, nums: sizes.map((x) => x.v).join('|'), sizes, prices: c.prices }) - 1;
    for (const w of words) {
      if (DESCRIPTION.has(w) && words.size > 1) continue;
      // whole word, plus its first three letters so a misspelt word still finds it
      for (const k of w.length >= 4 ? [w, `~${w.slice(0, 3)}`] : [w]) {
        const list = this.byWord.get(k);
        if (list) list.push(i);
        else this.byWord.set(k, [i]);
      }
    }
  }

  /** `names`: the cleaned name and the store's original text; both are tried. */
  find(names: string[], price?: number | null, skip?: (productId: string) => boolean): MatchResult | null {
    let best: { rank: [number, number]; res: MatchResult } | null = null;
    for (const name of names) {
      const key = importKey(name);
      const parts = matchParts(key);
      const words = parts.words;
      const set = new Set(words);
      if (!set.size) continue;
      const sizes = nameSizes(key);
      const nums = sizes.map((x) => x.v).join('|');
      const cand = new Set<number>();
      for (const w of set) {
        for (const k of w.length >= 4 ? [w, `~${w.slice(0, 3)}`] : [w]) {
          for (const i of this.byWord.get(k) ?? []) if (this.items[i].nums === nums && sizesAgree(sizes, this.items[i].sizes) && !skip?.(this.items[i].id)) cand.add(i);
        }
      }
      const scored = [...cand]
        .map((i) => ({ i, set: setRatio(set, this.items[i].words) }))
        .filter((c) => c.set >= 70)
        .sort((a, b) => b.set - a.set)
        .slice(0, 6);
      for (const { i, set: sr } of scored) {
        const item = this.items[i];
        const mine = new Set(set);
        const theirs = new Set(item.words);
        dropDefaultFlavor(mine, theirs);
        const onlyA = new Set([...mine].filter((w) => !theirs.has(w)));
        const onlyB = new Set([...theirs].filter((w) => !mine.has(w)));
        // plastic bottle, glass and can are different products even with one name
        const packClash = !!parts.pack && !!item.pack && parts.pack !== item.pack;
        // a misspelt word on one side cancels its pair on the other
        const misspelt: string[] = [];
        for (const w of [...onlyA]) {
          // two different flavours or colours are never a misspelling of each other ("ok" white, "kok" green)
          const pair = [...onlyB].find((v) => similarity(w, v) >= 80 && !(FLAVOR_OF.has(w) && FLAVOR_OF.has(v)));
          if (pair) {
            onlyA.delete(w);
            onlyB.delete(pair);
            misspelt.push(w);
          }
        }
        const diff = [...onlyA, ...onlyB];
        const risky = diff.some((d) => PURPOSE.has(d) || [...PURPOSE].some((u) => u.length > 3 && similarity(d, u) >= 88));
        const common = [...set].filter((w) => item.words.has(w) && !DESCRIPTION.has(w));
        // a flavour alone doesn't tie two names: "Malinali pechenye" is not "Malina"
        const anchored = [...common, ...misspelt].some((w) => !FLAVOR_OF.has(w) && !DESCRIPTION.has(w));
        const sr2 = sortRatio(words, [...item.words]);
        const pc20 = closePrice(price, item.prices, 0.2);
        const pc40 = closePrice(price, item.prices, 0.4);
        const onlyDescription = diff.every((d) => DESCRIPTION.has(d));
        const sideDescription = (s: Set<string>) => [...s].every((d) => DESCRIPTION.has(d));
        let verdict: MatchVerdict;
        let reason: MatchResult['reason'];
        const extra = [...onlyA, ...onlyB].filter((d) => !DESCRIPTION.has(d));
        // tea and juice of one brand: each name says what it is, and they differ
        const typeClash = [...onlyA].some((w) => KIND.has(w)) && [...onlyB].some((w) => KIND.has(w));
        if (risky || packClash || typeClash || (!anchored && diff.length)) verdict = 'different';
        else if (!diff.length) [verdict, reason] = pc40 === false ? ['price_differs', undefined] : ['same', 'equal'];
        else if (onlyDescription) [verdict, reason] = pc20 === false ? ['price_differs', undefined] : ['same', 'description'];
        else if (onlyA.size && onlyB.size && !(sideDescription(onlyA) || sideDescription(onlyB))) verdict = 'different';
        // one name only adds detail: the extra words must be fewer than the shared ones, and the price close
        else if (common.length >= 2 && extra.length < common.length && closePrice(price, item.prices, 0.15)) [verdict, reason] = ['same', 'detail'];
        // main part agrees, nothing but extra words on one side, no flavour/purpose clash, price within 10%
        else if (!(onlyA.size && onlyB.size) && common.length >= 1 && anchored && closePrice(price, item.prices, 0.1) === true) [verdict, reason] = ['same', 'main'];
        else verdict = 'different';
        const rank: [number, number] = [verdict === 'same' ? 1 : 0, sr2 + sr];
        if (!best || rank[0] > best.rank[0] || (rank[0] === best.rank[0] && rank[1] > best.rank[1])) {
          best = { rank, res: { productId: item.id, verdict, reason, diff, score: Math.round(Math.max(sr, sr2)) } };
        }
      }
    }
    return best?.res ?? null;
  }
}

export { VARIANT };
