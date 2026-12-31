/**
 * Translating product names between Russian and Uzbek with a dictionary
 * (glossary.ts + the owner's additions), keeping brands untranslated.
 *
 *   "Масло сливочное 7 Утра 82,5% 200 г"
 *     → uz: "Sariyog' 7 Utra 82,5% 200 g" / "Сариёғ 7 Утра 82,5% 200 г"
 *   "Yashkino qulupnay ta'mli yogurt 200 g"
 *     → ru: "Яшкино йогурт со вкусом клубники"… (word order kept, see below)
 *
 * Rules:
 *  - a brand is never translated, only written in the needed script
 *    (Latin form for Uzbek Latin, Cyrillic form for Uzbek Cyrillic and Russian);
 *  - words are translated only from the dictionary — nothing is guessed. A
 *    word that isn't in the dictionary is reported as missing and the name is
 *    marked incomplete, so it is not shown until a person adds the word;
 *  - word order is kept, except that Russian adjectives after a noun move in
 *    front of it in Uzbek ("сыр плавленый" → "eritilgan pishloq"), and Uzbek
 *    postpositions become Russian prepositions ("qulupnay ta'mli" → "со
 *    вкусом клубники", "shakar bilan" → "с сахаром").
 */
import { BUILTIN_BRANDS, BUILTIN_GLOSSARY, NEUTRAL_WORDS, type BrandEntry, type GlossaryEntry } from './glossary.js';
import {
  ENGLISH_WORDS,
  UNIT_FORMS,
  detectNameLanguage,
  isForeignLatinWord,
  isUnitAfterNumber,
  prepare,
  wordToCyrillic,
  wordToLatin,
  type ExceptionList,
  type Token,
} from './script.js';
import { normalizeSearchText } from './search.js';
import { HERB_WORDS, PRODUCE_SYNONYMS } from './importData.js';
import { classifyProduct } from './importRules.js';

// ── Dictionary ──────────────────────────────────────────────────────────────

/** One folded word: script, apostrophes and case don't matter ("масло" = "maslo"). */
const fold = (w: string) => normalizeSearchText(w).replace(/\s+/g, '');

const RU_ENDINGS = [
  'iyami', 'yami', 'ami', 'ogo', 'ego', 'omu', 'emu', 'uyu', 'yuyu', 'aya', 'yaya', 'iye', 'oye', 'ie', 'oe', 'ee', 'iy',
  'oy', 'ey', 'ih', 'im', 'om', 'em', 'ah', 'yah', 'ov', 'ev', 'ya', 'yu', 'a', 'i', 'u', 'e', 'o', 'y',
];

/** Russian word without its ending, so "сливочное / сливочный / сливочным" all match. */
export function ruStem(folded: string): string {
  // ё is often written е: "зелёный" = "зеленый"
  folded = folded.replace(/([^aeiou])yo/g, '$1e');
  for (const end of RU_ENDINGS) {
    if (folded.endsWith(end) && folded.length - end.length >= 3) return folded.slice(0, -end.length);
  }
  return folded;
}

export interface CompiledDictionary {
  /** stem key → entry (the first one; see ruByStem for all) */
  ru: Map<string, GlossaryEntry>;
  /** stem key → every entry with that stem ("варёная" and "варенье" share "varen") */
  ruByStem: Map<string, GlossaryEntry[]>;
  /** exact folded phrase → entry */
  ruExact: Map<string, GlossaryEntry>;
  uz: Map<string, GlossaryEntry>;
  brands: Map<string, BrandEntry>;
  maxRuWords: number;
  maxUzWords: number;
  maxBrandWords: number;
  neutral: Set<string>;
  exceptions?: ExceptionList;
}

const ruKey = (phrase: string) => phrase.split(/\s+/).map((w) => ruStem(fold(w))).join(' ');
const uzKey = (phrase: string) => phrase.split(/\s+/).map(fold).join(' ');
const brandKey = (name: string) =>
  name
    .split(/[\s\-–&]+/)
    .map(fold)
    .filter(Boolean)
    .join(' ');

/**
 * Builds the lookup tables. `terms` / `brands` from the database are added
 * after the built-in lists, so they win; `disabledRu` / `disabledBrands`
 * switch built-in entries off.
 */
export function compileDictionary(opts: {
  terms?: GlossaryEntry[];
  brands?: BrandEntry[];
  disabledRu?: string[];
  disabledBrands?: string[];
  exceptions?: ExceptionList;
} = {}): CompiledDictionary {
  const offRu = new Set((opts.disabledRu ?? []).map(ruKey));
  const offBrand = new Set((opts.disabledBrands ?? []).map(brandKey));
  const byRu = new Map<string, GlossaryEntry>();
  for (const e of [...BUILTIN_GLOSSARY, ...(opts.terms ?? [])]) {
    if (offRu.has(ruKey(e.ru))) continue;
    byRu.set(e.ru, e); // owner entries replace built-in ones with the same Russian text
  }
  const ru = new Map<string, GlossaryEntry>();
  const ruByStem = new Map<string, GlossaryEntry[]>();
  const ruExact = new Map<string, GlossaryEntry>();
  for (const e of byRu.values()) {
    const k = ruKey(e.ru);
    if (!ru.has(k)) ru.set(k, e);
    ruByStem.set(k, [...(ruByStem.get(k) ?? []), e]);
    ruExact.set(uzKey(e.ru), e);
  }
  const uz = new Map<string, GlossaryEntry>();
  // Uzbek → Russian: the first unambiguous entry for an Uzbek word wins
  // (built-in order puts the main meaning first); owner entries override.
  const owner = new Set((opts.terms ?? []).map((t) => t.ru));
  for (const e of byRu.values()) {
    if (FLAVOR.has(e.ru)) continue;
    for (const form of [...(e.uz.includes('|') ? [] : [e.uz]), ...(e.uzAlt ?? [])]) {
      const k = uzKey(form);
      if (!uz.has(k) || owner.has(e.ru)) uz.set(k, e);
    }
  }
  const brands = new Map<string, BrandEntry>();
  for (const b of [...BUILTIN_BRANDS, ...(opts.brands ?? [])]) {
    if (offBrand.has(brandKey(b.latin))) continue;
    for (const form of [b.latin, b.cyrillic, ...(b.aliases ?? [])]) {
      const k = brandKey(form);
      if (k) brands.set(k, b);
    }
  }
  const words = (keys: Iterable<string>) => Math.max(1, ...[...keys].map((k) => k.split(' ').length));
  return {
    ru,
    ruByStem,
    ruExact,
    uz,
    brands,
    maxRuWords: words(ru.keys()),
    maxUzWords: words(uz.keys()),
    maxBrandWords: words(brands.keys()),
    neutral: new Set([...NEUTRAL_WORDS].map(fold)),
    exceptions: opts.exceptions,
  };
}

const RU_ADJ_ENDING = /(?:ый|ий|ой|ая|яя|ое|ее|ые|ие|ого|его|ому|ему|ую|юю|ым|им|ых|их|ыми|ими)$/i;
const FLAVOR = new Set(['со вкусом', 'с вкусом']);

// Latin words that only look like Russian ones: "LED lampa" is not ice (лёд), MAC is not poppy (мак),
// and Zolotoy / Sladkiy / Mishka written in Latin are parts of brand names.
const NOT_RUSSIAN = new Set(['led', 'mac', 'mak', 'mack', 'zolotoy', 'sladkiy', 'mishka']);
const isLatinName = (words: string[]) => words.length === 1 && /^[A-Z]/.test(words[0]) && NOT_RUSSIAN.has(words[0].toLowerCase());
// "jilet" (a waistcoat) folds to the same key as Gillette.
const NOT_BRAND = new Set(['jilet']);

/**
 * A Russian word typed in Latin the way tills spell it: "-yy" for "-ый"
 * ("zelyonyy" = "зелёный"), "yo" for "ё" after a consonant ("zelyonaya" = "зеленая").
 */
const latinRuForm = (f: string) => f.replace(/([^aeiou])yo/g, '$1e').replace(/y[iy]$/, 'iy');

/** The dictionary entry for Russian words: exact form first, then by stem (adjective vs noun by the ending). */
function lookupRu(dict: CompiledDictionary, words: string[], folds: string[]): GlossaryEntry | undefined {
  if (isLatinName(words)) return undefined;
  const latinOnly = !words.some((w) => /[\u0400-\u04FF]/.test(w));
  // only for "green" for now: other Latin-typed Russian words keep their earlier reading
  const green = latinOnly && folds.some((f) => /^zel[eiy]?[aeiouy]?n/.test(f));
  const exact = dict.ruExact.get(folds.join(' ')) ?? (green ? dict.ruExact.get(folds.map(latinRuForm).join(' ')) : undefined);
  if (exact) return exact;
  // Latin words: exact forms only — by stem, names like "Salom" would match "салями"
  if (!words.some((w) => /[\u0400-\u04FF]/.test(w))) return undefined;
  const list = dict.ruByStem.get(folds.map(ruStem).join(' '));
  if (!list || list.length === 0) return undefined;
  if (list.length === 1 || words.length > 1) return list[0];
  const looksAdj = RU_ADJ_ENDING.test(words[0]) || /(?:iy|yy|aya|oye|oe|ie|ye|ogo|uyu|oy)$/i.test(words[0]);
  return list.find((e) => !!e.adj === looksAdj) ?? list[0];
}

// ── "Green": greens, green tea or the colour ────────────────────────────────

const TEA_WORDS = new Set(['chay', 'choy', 'choyi', 'chai', 'tea', 'teas', 'chaj', 'чай', 'чой'].map(fold));
const TEA_BRANDS = new Set(['lipton', 'ahmad', 'akbar', 'greenfield', 'richard', 'tess', 'curtis', 'alokozay', 'impra', 'maitre', 'hilltop', 'beta'].map(fold));
/** The till's produce mark ("OV."), herbs, vegetables and "a bunch": "zelen" next to these is greens. */
const GREENS_WORDS = new Set(
  [
    'ov', 'ов', 'ovoshi', 'sabzavot', 'meva', 'мева', 'bazilik', 'shpinat', 'kinza', 'yalpiz', 'myata', 'puchok', 'пучок', 'bog', 'boglam', 'salat',
    'tarxun', 'tarhun', 'тархун', 'jag', 'jagjag', 'otquloq', 'shavel', 'щавель', 'sholgom', 'шолгом', 'lavlagi', 'turp', 'rediska', 'sabzi',
    'olma', 'nok', 'limon', 'apelsin', 'mandarin', 'banan', 'uzum', 'anor', 'gilos', 'olcha', 'shaftoli', "o'rik", 'qovun', 'tarvuz', 'kivi', 'xurmo', 'behi', 'anjir',
    ...HERB_WORDS,
    ...Object.entries(PRODUCE_SYNONYMS).flatMap(([k, v]) => [k, ...v]),
  ]
    .filter((w) => !w.includes(' '))
    .map(fold),
);
// "pushti" (pink) and tuxum / guruch / non and the like are not greens
for (const w of ['pushti', 'rozoviy', 'roziviy', 'tuxum', 'tuhum', 'guruch', 'ris', 'non', 'xleb', 'gosht', 'myaso', 'tovuq']) GREENS_WORDS.delete(fold(w));
const GREEN_WORD = /^(?:zel[eyio]n|зел[её]н|ko['‘’ʻʼ`]?kat|кўкат)/i;
const FILLER = /^(?:kg|кг|sht|шт|dona|дона|fr|фр|ov|ов|g|г|gr|гр)$/i;

/** Words that make "green" a label or a colour, never greens ("Zelyonaya marka"). */
const COLOUR_HINTS = new Set(['marka', 'марка', 'rang', 'rangli', 'cvet', 'tsvet', 'цвет'].map(fold));

/**
 * How "зелень / зелёный / zelen / ko'kat" reads in this name.
 *  - 'tea': with tea it is green tea ("yashil choy", "Asad zelen tea");
 *  - 'greens': produce greens — the till's "OV." mark, a herb or vegetable, a
 *    name that is only "zelen", or a name the section rules put among produce;
 *  - 'colour': a name the rules put elsewhere (a pen, a lamp) or a label
 *    ("Beryozovaya rosha zelenaya marka");
 *  - 'unknown': nothing in the name says which.
 */
export function greenReading(name: string): 'greens' | 'tea' | 'colour' | 'unknown' {
  const words = name.split(/[^\p{L}\d'‘’ʻʼ`]+/u).filter(Boolean);
  const folded = words.map((w) => fold(w));
  if (folded.some((w) => TEA_WORDS.has(w) || TEA_BRANDS.has(w))) return 'tea';
  if (folded.some((w) => GREENS_WORDS.has(w))) return 'greens';
  if (folded.some((w) => COLOUR_HINTS.has(w))) return 'colour';
  // nothing but "zelen" (and the till's marks / units): a bunch of greens
  const rest = words.filter((w) => !GREEN_WORD.test(w) && !FILLER.test(w) && !/^\d/.test(w));
  if (!rest.length) return words.some((w) => GREEN_WORD.test(w)) ? 'greens' : 'unknown';
  const cls = classifyProduct(rest.join(' '));
  if (!cls) return 'unknown';
  return cls.section === 'MEVA_SABZAVOT' ? 'greens' : 'colour';
}

/**
 * A name that already says "ko'kat" (greens) where it can only mean green —
 * with tea or as a colour ("Asad ko'kat Tea", "Beryozovaya rosha ko'kat
 * marka") — gets "yashil" instead. Produce names keep it.
 */
export function fixGreenWord(name: string): string {
  if (!/k[oо]['‘’ʻʼ`]?kat|кўкат/i.test(name)) return name;
  const reading = greenReading(name);
  // a name that doesn't say what it is keeps the store's word
  if (reading === 'greens' || reading === 'unknown') return name;
  return name
    .replace(/(?<!\p{L})(k)o['‘’ʻʼ`]?kat(?!\p{L})/giu, (_m, k: string) => (k === 'K' ? 'Yashil' : 'yashil'))
    .replace(/(?<!\p{L})(к)ўкат(?!\p{L})/giu, (_m, k: string) => (k === 'К' ? 'Яшил' : 'яшил'));
}

let defaultDictionary: CompiledDictionary | null = null;
export function getDefaultDictionary(): CompiledDictionary {
  return (defaultDictionary ??= compileDictionary());
}

// ── Russian adjective agreement ─────────────────────────────────────────────

/** "молочный" + feminine noun → "молочная" etc. */
export function agreeAdjective(adj: string, g: GlossaryEntry['g']): string {
  if (!g || g === 'm') return adj;
  const m = adj.match(/^(.*?)(ый|ий|ой)$/);
  if (!m) return adj;
  const [, stem, end] = m;
  const last = stem.slice(-1);
  const velar = 'кгх'.includes(last);
  const hush = 'жшчщц'.includes(last);
  if (g === 'f') return stem + (end === 'ий' && !velar && !hush ? 'яя' : 'ая');
  if (g === 'n') return stem + (end === 'ий' && !velar && !hush ? 'ее' : hush && end === 'ий' ? 'ее' : 'ое');
  return stem + (end === 'ий' || velar || hush ? 'ие' : 'ые');
}

// ── Translation ─────────────────────────────────────────────────────────────

type Piece =
  | { kind: 'raw'; text: string } // spaces, punctuation, numbers
  | { kind: 'unit'; unit: keyof typeof UNIT_FORMS }
  | { kind: 'brand'; brand: BrandEntry; source: string }
  | { kind: 'term'; entry: GlossaryEntry; side: 'ru' | 'uz'; source: string }
  | { kind: 'prep'; op: 'with' | 'for' | 'without' | 'in' | 'from' | 'and' | 'flavor' | 'added' | 'against'; source: string }
  | { kind: 'post'; op: 'with' | 'for' | 'flavor' | 'and'; source: string } // Uzbek bilan / uchun / ta'mli / va
  | { kind: 'neutral'; source: string }
  | { kind: 'unknown'; source: string; lang: 'ru' | 'uz' | 'brand' | 'neutral' };

const RU_PREPS: Record<string, Extract<Piece, { kind: 'prep' }>['op']> = Object.fromEntries(
  (
    [
      ['с', 'with'], ['со', 'with'], ['для', 'for'], ['без', 'without'], ['в', 'in'], ['во', 'in'], ['из', 'from'],
      ['от', 'against'], ['против', 'against'], ['и', 'and'],
    ] as const
  ).map(([w, op]) => [normalizeSearchText(w), op]),
);
const UZ_POSTS: Record<string, Extract<Piece, { kind: 'post' }>['op']> = {
  bilan: 'with', uchun: 'for', tamli: 'flavor', va: 'and',
};

// unit words that also stand alone ("Kartoshka kg" = sold by the kilo)
const UNIT_WORDS: Record<string, keyof typeof UNIT_FORMS> = { kg: 'kg', ml: 'ml', dona: 'dona', gr: 'g', litr: 'l', sht: 'dona' };

const UZ_LETTERS = /[ўқғҳ]/i;
const RU_SHAPE = /[ыщэъ]|ь|(?:ый|ая|ое|ые|ий|ой|ого|ную|ной|ных|ями|ами|ие|ует|ться)$/i;
const UZ_SUFFIX = /(?:ли|лик|сиз|лари|ларни|даги|ланган|тирилган|ган|ланмаган|ланиш|иш|li|lik|siz|lari|larni|dagi|langan|tirilgan|gan|lanmagan|lanish|ish)$/i;
const RU_LATIN_SHAPE = /(?:iy|yy|aya|oye|ogo|nyy|niy|skiy|naya|noye)$/i;

export type TranslationIssue = { word: string; reason: 'missing_ru' | 'missing_uz' | 'ambiguous' | 'no_case_form' };

export interface NameTranslation {
  /** Uzbek name (translated where needed). null when a Russian word has no translation yet. */
  uzLatin: string | null;
  uzCyrillic: string | null;
  /** Russian name, brand in Cyrillic. null when an Uzbek word has no Russian translation yet. */
  ru: string | null;
  /** Did the name contain Russian words that were translated into Uzbek? */
  translatedToUz: boolean;
  brand: BrandEntry | null;
  issues: TranslationIssue[];
  /** Every dictionary word and brand form found — added to the search key so either language finds it. */
  searchWords: string[];
}

function classifyUnknown(word: string, nameLanguage: string, hasCyrillicWords: boolean, isFirst: boolean): Extract<Piece, { kind: 'unknown' }>['lang'] {
  const isCyr = /[\u0400-\u04FF]/.test(word);
  if (isCyr) {
    // a capitalised word inside the name is a name or brand ("Рис Лазер", "Печенье Бонфетти")
    if (!isFirst && /^[А-ЯЁЎҚҒҲ]/.test(word) && !UZ_LETTERS.test(word.slice(1))) return 'brand';
    if (UZ_LETTERS.test(word) || (word.length > 4 && UZ_SUFFIX.test(word) && !RU_SHAPE.test(word))) return 'uz';
    if (RU_SHAPE.test(word)) return 'ru';
    return nameLanguage === 'ru' ? 'ru' : nameLanguage === 'uz' || nameLanguage === 'mixed' ? 'uz' : 'neutral';
  }
  if (word.length > 4 && RU_LATIN_SHAPE.test(word) && !isForeignLatinWord(word)) return 'ru';
  if (/^[A-Z0-9]/.test(word) || isForeignLatinWord(word) || ENGLISH_WORDS.has(word.toLowerCase())) return 'brand';
  return hasCyrillicWords && nameLanguage === 'ru' ? 'brand' : 'uz';
}

export function translateProductName(name: string, dict: CompiledDictionary = getDefaultDictionary()): NameTranslation {
  const tokens: Token[] = prepare(name);
  const language = detectNameLanguage(name);
  const green = greenReading(name);
  const hasCyrillicWords = tokens.some((t) => t.kind === 'word' && /[\u0400-\u04FF]/.test(t.text));
  const pieces: Piece[] = [];
  const searchWords = new Set<string>();
  let brand: BrandEntry | null = null;

  // word positions that may be joined into phrases: only spaces between them
  const joinable = (i: number, j: number) => {
    for (let k = i + 1; k < j; k++) if (!(tokens[k].kind === 'other' && /^[\s-]+$/.test(tokens[k].text))) return false;
    return true;
  };
  // brand words may include numbers ("7 Утра")
  const brandFrom = (i: number, count: number): { idx: number[]; end: number } | null => {
    const idx: number[] = [];
    let k = i;
    while (k < tokens.length && idx.length < count) {
      if (tokens[k].kind === 'word' || tokens[k].kind === 'number') {
        if (idx.length && !joinable(idx[idx.length - 1], k)) return null;
        idx.push(k);
      }
      k++;
    }
    return idx.length === count ? { idx, end: idx[idx.length - 1] } : null;
  };
  let brandEnd = -1;
  const tryBrand = (i: number): boolean => {
    for (let len = dict.maxBrandWords; len >= 1; len--) {
      const w = brandFrom(i, len);
      if (!w) continue;
      const key = w.idx.map((k) => fold(tokens[k].text)).join(' ');
      const b = dict.brands.get(key);
      const first = tokens[i].text;
      // a lowercase dictionary word is not a brand ("pobeda" the word vs "Pobeda" the brand)
      if (!b || (len === 1 && NOT_BRAND.has(first)) || (len === 1 && /^[a-zа-яё]/.test(first) && (dict.ru.has(ruStem(key)) || dict.uz.has(key)))) continue;
      pieces.push({ kind: 'brand', brand: b, source: tokens.slice(i, w.end + 1).map((x) => x.text).join('') });
      brand ??= b;
      for (const f of [b.latin, b.cyrillic, ...(b.aliases ?? [])]) searchWords.add(f);
      brandEnd = w.end;
      return true;
    }
    return false;
  };
  const wordsFrom = (i: number, count: number): { idx: number[]; end: number } | null => {
    const idx: number[] = [];
    let k = i;
    while (k < tokens.length && idx.length < count) {
      if (tokens[k].kind === 'word') {
        if (idx.length && !joinable(idx[idx.length - 1], k)) return null;
        if (isUnitAfterNumber(tokens, k)) return null;
        idx.push(k);
      } else if (tokens[k].kind === 'number') return null;
      k++;
    }
    return idx.length === count ? { idx, end: idx[idx.length - 1] } : null;
  };

  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    if (t.kind === 'number' && tryBrand(i)) {
      i = brandEnd;
      continue;
    }
    if (t.kind !== 'word') {
      pieces.push({ kind: 'raw', text: t.text });
      continue;
    }
    const unit = isUnitAfterNumber(tokens, i) ?? (/^(?:ta|та)$/i.test(t.text) && tokens[i - 1] && (tokens[i - 1].kind === 'number' || tokens[i - 2]?.kind === 'number') ? 'dona' : null);
    if (unit) {
      if (tokens[i - 1].kind === 'number') pieces.push({ kind: 'raw', text: ' ' });
      pieces.push({ kind: 'unit', unit });
      continue;
    }

    // 1. brand (longest first)
    if (tryBrand(i)) {
      i = brandEnd;
      continue;
    }
    let matched = false;

    // 2. dictionary phrase or word (longest first; Russian, then Uzbek)
    const maxLen = Math.max(dict.maxRuWords, dict.maxUzWords);
    for (let len = maxLen; len >= 1 && !matched; len--) {
      const w = wordsFrom(i, len);
      if (!w) continue;
      const folds = w.idx.map((k) => fold(tokens[k].text));
      const source = tokens.slice(i, w.end + 1).map((x) => x.text).join('');
      const isCyr = /[\u0400-\u04FF]/.test(source);
      // two-word phrases match in either order: "масло сливочное" = "сливочное масло", "чай зеленый" = "зеленый чай"
      const words = w.idx.map((k) => tokens[k].text);
      // A capitalised single word inside the name is often a name ("Леди" is not "лед"): exact forms only.
      const isName = len === 1 && i > 0 && pieces.some((q) => q.kind !== 'raw') && /^[А-ЯЁ][а-яё]/.test(words[0]);
      if (isName && !dict.ruExact.has(folds[0]) && !dict.uz.has(folds[0])) continue;
      const ruEntry =
        lookupRu(dict, words, folds) ?? (len === 2 ? lookupRu(dict, [...words].reverse(), [...folds].reverse()) : undefined);
      let uzEntry = dict.uz.get(folds.join(' '));
      // Uzbek possessive / plural endings on the last word: go'shti, sutni, olmalar
      if (!uzEntry && len >= 1) {
        const last = folds[folds.length - 1];
        const m = last.match(/^(.{3,}?)(?:lari|lar|si|i|ni|ning)$/);
        if (m) uzEntry = dict.uz.get([...folds.slice(0, -1), m[1]].join(' '));
      }
      // Prefer the Russian reading for Cyrillic words with Russian shape or in Russian names,
      // the Uzbek reading otherwise.
      let pick: { entry: GlossaryEntry; side: 'ru' | 'uz' } | null = null;
      if (ruEntry && uzEntry) {
        // A Cyrillic word is Russian unless it is spelled exactly like the Uzbek word
        // ("сутли" is Uzbek; "ванили" is Russian although its loose form matches "vanilli").
        const uzSpelling = [uzEntry.uz, ...(uzEntry.uzAlt ?? [])].map((x) => wordToCyrillicPhrase(x, dict.exceptions).toLowerCase());
        const ruLike = isCyr
          ? !UZ_LETTERS.test(source) && !uzSpelling.includes(source.toLowerCase())
          : language === 'ru' && RU_LATIN_SHAPE.test(source);
        // the same loanword in both languages ("йогурт"): Russian in a Russian name
        const sameWord = ruEntry === uzEntry && isCyr && language !== 'uz';
        pick = ruLike || sameWord ? { entry: ruEntry, side: 'ru' } : { entry: uzEntry, side: 'uz' };
      } else if (ruEntry) {
        // A Latin word that only matches the Russian side is a Russian word typed in Latin.
        pick = { entry: ruEntry, side: 'ru' };
      } else if (uzEntry) pick = { entry: uzEntry, side: 'uz' };
      if (!pick) continue;
      // "зелень" / "ko'kat" is greens only among produce; with tea or as a colour it is green (yashil),
      // also where an earlier name already wrote ko'kat ("Asad ko'kat tea")
      // Where the name doesn't say what it is, the Russian noun "зелень" and a word already
      // written in Uzbek stay greens; the till's short "zelen" / "зелен" is the colour.
      const plainGreens = pick.side === 'uz' || /зелень/i.test(source);
      if (pick.entry.ru === 'зелень' && green !== 'greens' && !(green === 'unknown' && plainGreens)) {
        const colour = dict.ruExact.get(fold('зеленый'));
        if (colour) pick = { entry: colour, side: 'ru' };
      }
      if (FLAVOR.has(pick.entry.ru) && pick.side === 'ru') {
        pieces.push({ kind: 'prep', op: 'flavor', source });
      } else {
        pieces.push({ kind: 'term', ...pick, source });
      }
      for (const v of [pick.entry.ru, ...pick.entry.uz.split('|')]) searchWords.add(v);
      i = w.end;
      matched = true;
    }
    if (matched) continue;

    // 3. function words, neutral words, unknown words
    const f = fold(t.text);
    const lower = t.text.toLowerCase();
    const nextWord = tokens.slice(i + 1).find((x) => x.kind === 'word');
    if (/[\u0400-\u04FF]/.test(t.text) && (f === 's' || f === 'so') && nextWord && /^добавлени/i.test(nextWord.text)) {
      // "с добавлением X" → "X qo'shilgan"
      pieces.push({ kind: 'prep', op: 'added', source: t.text + ' ' + nextWord.text });
      i = tokens.indexOf(nextWord);
    } else if (/[\u0400-\u04FF]/.test(t.text) && RU_PREPS[f] && lower.length <= 6 && !(tokens[i + 1]?.text ?? '').startsWith('/') && !/[/-]$/.test(tokens[i - 1]?.text ?? '')) {
      pieces.push({ kind: 'prep', op: RU_PREPS[f], source: t.text });
    } else if (UZ_POSTS[f] && !/[A-Z]/.test(t.text[0] ?? '')) {
      pieces.push({ kind: 'post', op: UZ_POSTS[f], source: t.text });
    } else if (UNIT_WORDS[f]) {
      pieces.push({ kind: 'unit', unit: UNIT_WORDS[f] });
    } else if (dict.neutral.has(f) || t.text.length === 1) {
      pieces.push({ kind: 'neutral', source: t.text });
    } else {
      const isFirst = !pieces.some((q) => q.kind !== 'raw');
      pieces.push({ kind: 'unknown', source: t.text, lang: classifyUnknown(t.text, language, hasCyrillicWords, isFirst) });
    }
  }

  // Unknown Cyrillic words without Uzbek letters or endings follow the rest of the name:
  // in a mostly Russian name they are Russian words still missing from the dictionary.
  const ruTerms = pieces.filter((q) => q.kind === 'term' && q.side === 'ru').length;
  const uzTerms = pieces.filter((q) => q.kind === 'term' && q.side === 'uz').length;
  if (ruTerms > uzTerms) {
    for (const q of pieces) {
      if (q.kind === 'unknown' && (q.lang === 'neutral' || q.lang === 'uz') && /[\u0400-\u04FF]/.test(q.source) && !UZ_LETTERS.test(q.source) && !UZ_SUFFIX.test(q.source)) {
        q.lang = 'ru';
      }
    }
  }

  const issues: TranslationIssue[] = [];
  const translatedToUz = pieces.some((p) => p.kind === 'term' && p.side === 'ru') || pieces.some((p) => p.kind === 'prep');

  // ── Uzbek output ──
  // Russian puts modifiers after the noun ("сыр плавленый", "йогурт со вкусом
  // клубники", "шампунь для волос"); Uzbek puts them before it. So a modifier
  // that follows a noun is inserted in front of that noun's group.
  let uzOk = true;
  type Out = { lat: string; cyr: string; role: 'noun' | 'mod' | 'word' | 'space' | 'sep'; ru?: string };
  const out: Out[] = [];
  const ex = dict.exceptions;
  const uzWord = (w: string) => ({ lat: wordToLatin(w, ex), cyr: wordToCyrillic(w, ex) });
  const uzTerm = (e: GlossaryEntry, source: string) => {
    if (e.uz.includes('|')) {
      issues.push({ word: source, reason: 'ambiguous' });
      uzOk = false;
    }
    const v = e.uz.split('|')[0];
    return { lat: v, cyr: wordToCyrillicPhrase(v, ex) };
  };
  const isModifier = (e: GlossaryEntry) => !!e.adj || /^(?:для|с|со|без|в|во|из) /.test(e.ru);
  let groupStart = -1; // where the last Russian noun group starts in `out`
  const insertMod = (item: Out) => {
    if (groupStart >= 0) {
      // always at the very start of the group: "шоколад молочный с орехами" → "yong'oq bilan sutli shokolad"
      out.splice(groupStart, 0, item, { lat: ' ', cyr: ' ', role: 'space' });
    } else out.push(item);
  };
  // a Russian preposition with its object, waiting to become "<object> bilan" etc.
  let prep: { op: Extract<Piece, { kind: 'prep' }>['op']; items: Out[]; space?: boolean } | null = null;
  const closePrep = () => {
    if (!prep) return;
    let words = prep.items.filter((x) => x.role !== 'space');
    // "с шоколадным вкусом" → "shokoladli ta'mli", not "shokoladli ta'm bilan"
    if (prep.op === 'with' && words.length > 1 && words[words.length - 1].ru === 'вкус') {
      words = words.slice(0, -1);
      prep.op = 'flavor';
    }
    const join = (k: 'lat' | 'cyr') =>
      words.reduce((acc, x, i) => (i === 0 ? x[k] : x[k] === '-' || words[i - 1][k] === '-' ? acc + x[k] : acc + ' ' + x[k]), '');
    const posts = { with: ' bilan', for: ' uchun', flavor: " ta'mli", from: 'dan', in: 'da', without: 'siz', and: ' va', added: " qo'shilgan", against: 'ga qarshi' } as const;
    const post = posts[prep.op];
    const item: Out = words.length
      ? { lat: join('lat') + post, cyr: join('cyr') + wordToCyrillicPhrase(post, ex), role: 'mod' }
      : { lat: post.trim(), cyr: wordToCyrillicPhrase(post.trim(), ex), role: 'word' };
    const hadSpace = !!prep.space;
    prep = null;
    if (item.role === 'mod') insertMod(item);
    else out.push(item);
    // keep the space that followed the phrase ("tuzsiz 150 g", not "tuzsiz150 g")
    if (hadSpace) out.push({ lat: ' ', cyr: ' ', role: 'space' });
  };
  const addToPrep = (item: Out) => {
    if (!prep) return;
    prep.items.push(item);
    if (item.role !== 'space') prep.space = false;
  };
  const push = (item: Out) => {
    if (prep && (item.role === 'noun' || item.role === 'mod' || item.role === 'word' || item.role === 'space')) {
      addToPrep(item);
      return;
    }
    out.push(item);
  };
  for (const p of pieces) {
    if (p.kind === 'raw') {
      if (p.text === '-' && prep && prep.items.length) {
        addToPrep({ lat: '-', cyr: '-', role: 'word' });
        continue;
      }
      if (/^\s+$/.test(p.text)) {
        if (!prep) out.push({ lat: p.text, cyr: p.text, role: 'space' });
        else if (prep.items.some((x) => x.role !== 'space')) prep.space = true;
        continue;
      }
      closePrep();
      groupStart = -1;
      out.push({ lat: p.text, cyr: p.text, role: 'sep' });
      continue;
    }
    if (p.kind === 'unit' || p.kind === 'brand') {
      closePrep();
      const prevRole = out[out.length - 1]?.role;
      if (p.kind === 'brand' && (prevRole === 'word' || prevRole === 'noun' || prevRole === 'mod')) out.push({ lat: ' ', cyr: ' ', role: 'space' });
      out.push(p.kind === 'unit' ? { lat: UNIT_FORMS[p.unit].lat, cyr: UNIT_FORMS[p.unit].cyr, role: 'sep' } : { lat: p.brand.latin, cyr: p.brand.cyrillic, role: 'word' });
      groupStart = -1;
      continue;
    }
    if (p.kind === 'prep') {
      closePrep();
      if (p.op === 'and') out.push({ lat: 'va', cyr: 'ва', role: 'word' });
      else prep = { op: p.op, items: [] };
      continue;
    }
    if (p.kind === 'term') {
      if (p.side === 'uz') {
        push({ ...uzWord(p.source), role: 'word' });
        groupStart = -1;
        continue;
      }
      const t = { ...uzTerm(p.entry, p.source), ru: p.entry.ru };
      // a preposition takes one noun group: "для посуды лимон" → "idish uchun limon"
      if (prep && !isModifier(p.entry) && prep.items.some((x) => x.role === 'noun')) closePrep();
      if (isModifier(p.entry)) {
        if (prep) addToPrep({ ...t, role: 'mod' });
        else if (groupStart >= 0) insertMod({ ...t, role: 'mod' });
        else out.push({ ...t, role: 'mod' });
        continue;
      }
      if (prep) {
        addToPrep({ ...t, role: 'noun' });
        continue;
      }
      // the noun group starts at the modifiers written right before it ("молочный шоколад")
      let start = out.length;
      for (let k = out.length - 1; k >= 0; k--) {
        if (out[k].role === 'space') continue;
        if (out[k].role === 'mod') start = k;
        else break;
      }
      groupStart = start;
      out.push({ ...t, role: 'noun' });
      continue;
    }
    if (p.kind === 'post' || p.kind === 'neutral') {
      // "ж/б", "к/у": an abbreviation ends the preposition's phrase
      if (p.kind === 'neutral' && p.source.length === 1) closePrep();
      push({ ...uzWord(p.source), role: 'word' });
      continue;
    }
    // unknown word
    if (p.lang === 'ru') {
      issues.push({ word: p.source, reason: 'missing_ru' });
      uzOk = false;
    }
    const keepLatin = p.lang === 'brand' && !/[\u0400-\u04FF]/.test(p.source) && hasCyrillicWords;
    push({ ...(keepLatin ? { lat: p.source, cyr: p.source } : uzWord(p.source)), role: 'word' });
    groupStart = -1;
  }
  closePrep();
  const clean = (s: string) => s.replace(/\s+/g, ' ').replace(/\s+([,.;:!?)])/g, '$1').trim();
  const capitalize = (s: string) => (s ? s.charAt(0).toUpperCase() + s.slice(1) : s);
  const uzLatin = uzOk ? capitalize(clean(out.map((x) => x.lat).join(''))) : null;
  const uzCyrillic = uzOk ? capitalize(clean(out.map((x) => x.cyr).join(''))) : null;

  // ── Russian output ──
  let ruOk = true;
  const ruParts: string[] = [];
  const nextNounGender = (from: number): GlossaryEntry['g'] => {
    for (let k = from + 1; k < pieces.length; k++) {
      const q = pieces[k];
      if (q.kind === 'raw' && /^\s+$/.test(q.text)) continue;
      if (q.kind === 'term' && !q.entry.adj) return q.entry.g;
      if (q.kind === 'term' && q.entry.adj) continue;
      break;
    }
    // "мол гўшти юмшоқ": an adjective after its noun
    for (let k = from - 1; k >= 0; k--) {
      const q = pieces[k];
      if (q.kind === 'raw' && /^\s+$/.test(q.text)) continue;
      if (q.kind === 'term' && !q.entry.adj) return q.entry.g;
      return undefined;
    }
    return undefined;
  };
  // index in ruParts where the last Uzbek noun phrase began (for postpositions)
  let phraseStart = -1;
  let lastTerm: GlossaryEntry | null = null;
  // "qulupnay ta'mli yogurt" → "йогурт со вкусом клубники": the phrase waits for its noun
  let deferred: string | null = null;
  const flushDeferred = () => {
    if (!deferred) return;
    let at = ruParts.length;
    while (at > 0 && /^\s*$/.test(ruParts[at - 1])) at--;
    ruParts.splice(at, 0, ' ' + deferred);
    deferred = null;
  };
  const partAt: number[] = [];
  const isSpace = (q: Piece | undefined) => q?.kind === 'raw' && /^\s+$/.test(q.text);
  for (let k = 0; k < pieces.length; k++) {
    const p = pieces[k];
    partAt[k] = ruParts.length;
    if (p.kind === 'raw') {
      if (!/^\s+$/.test(p.text)) {
        flushDeferred();
        phraseStart = -1;
        lastTerm = null;
      }
      ruParts.push(p.text);
      continue;
    }
    if (p.kind !== 'term' || p.entry.adj) flushDeferred();
    if (p.kind === 'unit') {
      ruParts.push(p.unit === 'dona' ? 'шт' : UNIT_FORMS[p.unit].cyr);
      phraseStart = -1;
      continue;
    }
    if (p.kind === 'brand') {
      ruParts.push(toRussianLetters(p.brand.cyrillic));
      phraseStart = -1;
      lastTerm = null;
      continue;
    }
    if (p.kind === 'prep' || p.kind === 'neutral') {
      ruParts.push(p.source);
      phraseStart = -1;
      continue;
    }
    if (p.kind === 'term') {
      if (phraseStart < 0) phraseStart = ruParts.length;
      if (p.side === 'ru' && /[\u0400-\u04FF]/.test(p.source)) {
        // same word, Uzbek spelling ("бутилка") → the Russian spelling ("бутылка"); otherwise as written
        const same = fold(p.source) === fold(p.entry.ru) && p.source.toLowerCase() !== p.entry.ru;
        ruParts.push(same ? (/^[А-ЯЁ]/.test(p.source) ? p.entry.ru.charAt(0).toUpperCase() + p.entry.ru.slice(1) : p.entry.ru) : p.source);
      }
      else {
        // A Russian word typed in Latin in another form ("zlakov") can't be written back reliably.
        if (p.side === 'ru' && !p.entry.adj && fold(p.source) !== fold(p.entry.ru)) ruOk = false;
        ruParts.push(p.entry.adj ? agreeAdjective(p.entry.ru, nextNounGender(k)) : p.entry.ru);
      }
      if (!p.entry.adj && deferred) {
        ruParts.push(' ' + deferred);
        deferred = null;
      }
      lastTerm = p.entry;
      continue;
    }
    if (p.kind === 'post') {
      if (p.op === 'and') {
        ruParts.push('и');
        phraseStart = -1;
        continue;
      }
      // "qulupnay ta'mli" → "со вкусом клубники"; "shakar bilan" → "с сахаром"; "X uchun" → "для X";
      // "limon va asal ta'mli" → "со вкусом лимона и меда"
      const formOf = (e: GlossaryEntry) => (p.op === 'with' ? e.ins : e.gen);
      const objects: number[] = [];
      let b = k - 1;
      while (isSpace(pieces[b])) b--;
      if (pieces[b]?.kind === 'term' && !(pieces[b] as { entry: GlossaryEntry }).entry.adj) {
        objects.unshift(b);
        let c = b - 1;
        while (isSpace(pieces[c])) c--;
        if (pieces[c]?.kind === 'post' && (pieces[c] as { op: string }).op === 'and') {
          let d = c - 1;
          while (isSpace(pieces[d])) d--;
          if (pieces[d]?.kind === 'term' && !(pieces[d] as { entry: GlossaryEntry }).entry.adj) {
            objects.unshift(d);
            c = d - 1;
            while (isSpace(pieces[c])) c--;
          }
        }
        b = c;
      }
      const forms = objects.map((o) => formOf((pieces[o] as { entry: GlossaryEntry }).entry));
      // "shokoladli jem bilan": the adjective would need the same case — not done automatically
      const adjBefore = pieces[b]?.kind === 'term' && (pieces[b] as { entry: GlossaryEntry }).entry.adj;
      if (objects.length === 0 || forms.some((f) => !f) || adjBefore) {
        issues.push({ word: p.source, reason: 'no_case_form' });
        ruOk = false;
        ruParts.push(p.source);
        continue;
      }
      const first = forms[0]!;
      const prep = p.op === 'with' ? (/^[сзшж][^аеёиоуыэюя]/i.test(first) ? 'со' : 'с') : p.op === 'for' ? 'для' : 'со вкусом';
      ruParts.splice(partAt[objects[0]]);
      while (ruParts.length && /^\s+$/.test(ruParts[ruParts.length - 1])) ruParts.pop();
      const phrase = `${prep} ${forms.join(' и ')}`;
      // the phrase goes after the product noun that follows ("йогурт со вкусом клубники"),
      // but never onto packaging ("… бутылка со вкусом …")
      let n = k + 1;
      while (isSpace(pieces[n])) n++;
      const nextPiece = pieces[n];
      const nextIsProduct = nextPiece?.kind === 'term' && !nextPiece.entry.adj && !PACKAGING.has(nextPiece.entry.ru);
      if (nextIsProduct) deferred = phrase;
      else ruParts.push(' ' + phrase);
      phraseStart = -1;
      lastTerm = null;
      continue;
    }
    // unknown
    if (p.lang === 'uz') {
      issues.push({ word: p.source, reason: 'missing_uz' });
      ruOk = false;
    }
    // a Russian word typed in Latin letters can't be spelled back in Russian reliably ("bayxoviy")
    if (p.lang === 'ru' && !/[\u0400-\u04FF]/.test(p.source)) ruOk = false;
    // Names that aren't in the brand list stay as written: guessing their Russian spelling
    // gives things like "Эарл грей". Adding the brand in the admin panel gives the Cyrillic form.
    ruParts.push(p.source);
    phraseStart = -1;
    lastTerm = null;
  }
  flushDeferred();
  const ru = ruOk ? capitalize(clean(ruParts.join(''))) : null;

  return { uzLatin, uzCyrillic, ru, translatedToUz, brand, issues, searchWords: [...searchWords] };
}

const PACKAGING = new Set(['бутылка', 'пэт бутылка', 'банка', 'пакет', 'пачка', 'коробка', 'стакан', 'флакон', 'упаковка', 'рулон', 'тара', 'ведро', 'лоток', 'стеклянная бутылка', 'стеклянная банка', 'жестяная банка', 'алюминиевая банка']);

/** Uzbek Cyrillic letters → Russian ones, for Russian names (Ҳаят → Хаят, Рўзметов → Рузметов). */
function toRussianLetters(s: string): string {
  const map: Record<string, string> = { ҳ: 'х', Ҳ: 'Х', қ: 'к', Қ: 'К', ғ: 'г', Ғ: 'Г', ў: 'у', Ў: 'У' };
  return s.replace(/[ҳҲқҚғҒўЎ]/g, (c) => map[c]);
}

/** Uzbek Latin phrase → Uzbek Cyrillic, word by word. */
function wordToCyrillicPhrase(phrase: string, ex?: ExceptionList): string {
  return phrase
    .split(/(\s+|-)/)
    .map((w) => (/^[A-Za-z']+$/.test(w) && !/^[A-Z]{2,}$/.test(w) ? wordToCyrillic(w, ex) : w))
    .join('');
}

// ── Brand suggestions ───────────────────────────────────────────────────────

/**
 * Words that look like brands but aren't in the brand list yet: the part
 * before the first comma, or a capitalised first word, seen in 2+ products,
 * that is not a dictionary word. For the admin "Brendlar" tab.
 */
export function suggestBrands(names: string[], dict: CompiledDictionary = getDefaultDictionary(), minCount = 2): Array<{ name: string; count: number; examples: string[] }> {
  const counts = new Map<string, { name: string; count: number; examples: string[] }>();
  // every single word used anywhere in the dictionary ("зубная" from "зубная паста")
  const known = new Set<string>();
  for (const k of [...dict.ru.keys(), ...dict.uz.keys()]) for (const w of k.split(' ')) known.add(w);
  const isKnown = (w: string) => {
    const f = fold(w);
    return known.has(f) || known.has(ruStem(f)) || dict.neutral.has(f) || ENGLISH_WORDS.has(w.toLowerCase()) || f.length < 3;
  };
  const brandKeys = [...dict.brands.keys()];
  for (const name of names) {
    const head = name.split(',')[0].trim();
    const firstWord = name.trim().split(/\s+/)[0] ?? '';
    const candidates = new Set<string>();
    if (head !== name.trim() && head.split(/\s+/).length <= 3 && !/\d/.test(head)) candidates.add(head);
    if (/^[A-ZА-ЯЁЎҚҒҲ]/.test(firstWord) && firstWord.length >= 3 && !/\d/.test(firstWord)) candidates.add(firstWord.replace(/[,.]$/, ''));
    for (const c of candidates) {
      const key = brandKey(c);
      if (!key || dict.brands.has(key) || brandKeys.some((b) => b.startsWith(key + ' '))) continue;
      if (c.split(/\s+/).every(isKnown)) continue;
      const e = counts.get(key) ?? { name: c, count: 0, examples: [] };
      e.count++;
      if (e.examples.length < 3) e.examples.push(name);
      counts.set(key, e);
    }
  }
  return [...counts.values()].filter((c) => c.count >= minCount).sort((a, b) => b.count - a.count);
}
