/**
 * Uzbek Latin ↔ Uzbek Cyrillic conversion for product names.
 *
 * Every product keeps the store's original name untouched (`nameOriginal`)
 * and gets two extra forms built from it: `nameLatin` and `nameCyrillic`.
 * This file is the single place that knows how to make them, so the admin
 * panel, the store import and the API all produce exactly the same result.
 *
 * Uzbek-specific rules handled here:
 *   o'/ў, g'/ғ, sh/ш, ch/ч, q/қ, h/ҳ, x/х, ye/е, yo/ё, yu/ю, ya/я,
 *   ц (s at the start of a word / after a consonant, ts after a vowel),
 *   э at the start of a word or after a vowel, tutuq belgisi (ъ ↔ '),
 *   s'h (Is'hoq → Исҳоқ, not Ишоқ), yo' (yo'q → йўқ, not ёқ),
 *   and every apostrophe look-alike (' ʻ ʼ ‘ ’ ` ´).
 * Words that can't be decided by rules (sement → цемент, pechenye → печенье)
 * come from an exceptions dictionary: a built-in list below plus words the
 * owner adds in the admin panel.
 */

import { FOREIGN_WORDS, readForeignWord } from './foreignWords.js';

// Raise when the rules or the built-in dictionary change: every product is rebuilt automatically.
export const NAMES_VERSION = 7;

const APOSTROPHES = /[‘’ʻʼ`´′‛]/g;

/** o‘ / oʻ / o` / o’ → o' (one apostrophe everywhere). */
export function normalizeApostrophes(text: string): string {
  return text.replace(APOSTROPHES, "'");
}

const CYR = /[Ѐ-ӿ]/;
const LAT = /[A-Za-z]/;

// Latin letters that look exactly like Cyrillic ones, and back. Store files
// often mix them inside one word ("cыр" with a Latin c).
const LAT_LOOKALIKE_TO_CYR: Record<string, string> = {
  a: 'а', c: 'с', e: 'е', o: 'о', p: 'р', x: 'х', y: 'у', A: 'А', B: 'В', C: 'С', E: 'Е',
  H: 'Н', K: 'К', M: 'М', O: 'О', P: 'Р', T: 'Т', X: 'Х',
};
const CYR_LOOKALIKE_TO_LAT: Record<string, string> = Object.fromEntries(
  Object.entries(LAT_LOOKALIKE_TO_CYR).map(([l, c]) => [c, l]),
);

/** Fixes words written with a mix of Latin and Cyrillic look-alike letters. */
function fixLookalikes(word: string): string {
  const cyr = [...word].filter((ch) => CYR.test(ch)).length;
  const lat = [...word].filter((ch) => LAT.test(ch)).length;
  if (!cyr || !lat) return word;
  if (cyr >= lat) {
    const fixed = [...word].map((ch) => LAT_LOOKALIKE_TO_CYR[ch] ?? ch).join('');
    return LAT.test(fixed) ? word : fixed;
  }
  const fixed = [...word].map((ch) => CYR_LOOKALIKE_TO_LAT[ch] ?? ch).join('');
  return CYR.test(fixed) ? word : fixed;
}

// ── Exceptions ──────────────────────────────────────────────────────────────

/**
 * Words the rules get wrong, as Latin → Cyrillic (lowercase). Used in both
 * directions. Entries of 5+ letters also cover words that start with them
 * ("pitsa" → "pitsali", "pitsalar").
 */
export const BUILTIN_EXCEPTIONS: ReadonlyArray<readonly [string, string]> = [
  // ц is written "s" in Uzbek Latin — rules can't know these are ц
  ['sement', 'цемент'], ['sirk', 'цирк'], ['sitrus', 'цитрус'], ['sitrat', 'цитрат'],
  ['sitron', 'цитрон'], ['sentr', 'центр'], ['sex', 'цех'], ['sink', 'цинк'],
  ['selofan', 'целлофан'], ['sellofan', 'целлофан'], ['sellyuloza', 'целлюлоза'],
  ['sikoriy', 'цикорий'], ['sukat', 'цукат'], ['sukkini', 'цукини'], ['sukini', 'цукини'],
  ['sellyuloz', 'целлюлоз'], ['silindr', 'цилиндр'], ['sifer', 'цифер'],
  ['konsert', 'концерт'], ['konsentrat', 'концентрат'], ['kalsiy', 'кальций'],
  ['pitssa', 'пицца'], ['pitsa', 'пицца'], ['mosarella', 'моцарелла'], ['motsarella', 'моцарелла'],
  ['marganets', 'марганец'], ['perets', 'перец'], ['sitsiliya', 'сицилия'],
  ['formatsiya', 'формация'], ['dezinfeksiya', 'дезинфекция'], ['kolleksiya', 'коллекция'],
  ['funksiya', 'функция'], ['aksiya', 'акция'], ['porsiya', 'порция'], ['stansiya', 'станция'],
  ['ratsion', 'рацион'], ['spetsiya', 'специя'], ['spetsiy', 'специй'], ['litsenziya', 'лицензия'],
  ['vitsin', 'вицин'], ['ofitsiant', 'официант'], ['ofitsial', 'официал'],
  // Russian loanwords with ь before е/ю/ё
  ['pechenye', 'печенье'], ['varenye', 'варенье'], ['kompyuter', 'компьютер'],
  // Russian -ое endings the rules would write «-оэ»
  ['pirojnoye', 'пирожное'], ['pirojnoe', 'пирожное'],
  ['aloe', 'алоэ'], ['pekoe', 'пекоэ'], ['jubileynoe', 'юбилейное'],
  // Russian -ие / -ье endings the rules would write «-иэ»
  ['sobranie', 'собрание'], ['olivie', 'оливье'], ['olivye', 'оливье'],
  ['marinovannie', 'маринованные'], ['marinovannye', 'маринованные'],
  ['yogurt', 'йогурт'], ['yod', 'йод'], ['bulyon', 'бульон'], ['kalyan', 'кальян'], ['medalyon', 'медальон'], ['konyak', 'коньяк'],
  // ъ before е
  ['obyekt', 'объект'], ['subyekt', 'субъект'], ['podyezd', 'подъезд'], ['syezd', 'съезд'],
  // s + h without the apostrophe
  ['ishoq', 'исҳоқ'], ['is\'hoq', 'исҳоқ'], ['ashob', 'асҳоб'], ['as\'hob', 'асҳоб'],
];

export type ExceptionList = ReadonlyArray<readonly [string, string]>;

interface ExceptionIndex {
  latToCyr: Map<string, string>;
  cyrToLat: Map<string, string>;
  latPrefixes: string[];
  cyrPrefixes: string[];
}

function buildIndex(extra: ExceptionList): ExceptionIndex {
  const latToCyr = new Map<string, string>();
  const cyrToLat = new Map<string, string>();
  for (const [lat, cyr] of [...BUILTIN_EXCEPTIONS, ...extra]) {
    const l = normalizeApostrophes(lat.trim().toLowerCase());
    const c = cyr.trim().toLowerCase();
    if (!l || !c) continue;
    latToCyr.set(l, c);
    cyrToLat.set(c, l);
  }
  const byLength = (a: string, b: string) => b.length - a.length;
  return {
    latToCyr,
    cyrToLat,
    // Only longer entries extend to longer words: "sirk" must not turn "sirka" (vinegar) into "цирка".
    latPrefixes: [...latToCyr.keys()].filter((k) => k.length >= 5).sort(byLength),
    cyrPrefixes: [...cyrToLat.keys()].filter((k) => k.length >= 5).sort(byLength),
  };
}

let defaultIndex: ExceptionIndex | null = null;
const indexCache = new WeakMap<ExceptionList, ExceptionIndex>();
function getIndex(extra?: ExceptionList): ExceptionIndex {
  if (!extra || extra.length === 0) return (defaultIndex ??= buildIndex([]));
  let idx = indexCache.get(extra);
  if (!idx) {
    idx = buildIndex(extra);
    indexCache.set(extra, idx);
  }
  return idx;
}

// ── Case handling ───────────────────────────────────────────────────────────

function applyCase(source: string, out: string): string {
  const letters = [...source].filter((ch) => ch.toLowerCase() !== ch.toUpperCase());
  if (letters.length === 0) return out;
  const allUpper = letters.length > 1 && letters.every((ch) => ch === ch.toUpperCase());
  if (allUpper) return out.toUpperCase();
  if (letters[0] === letters[0].toUpperCase()) return out.charAt(0).toUpperCase() + out.slice(1);
  return out;
}

// ── Latin → Cyrillic ────────────────────────────────────────────────────────

const LAT_VOWELS = 'aeiouAEIOU';
const LAT_SINGLE: Record<string, string> = {
  a: 'а', b: 'б', d: 'д', e: 'е', f: 'ф', g: 'г', h: 'ҳ', i: 'и', j: 'ж', k: 'к', l: 'л',
  m: 'м', n: 'н', o: 'о', p: 'п', q: 'қ', r: 'р', s: 'с', t: 'т', u: 'у', v: 'в', x: 'х',
  y: 'й', z: 'з',
};

/** True for Latin words that are not Uzbek and should stay in Latin letters (brands, acronyms). */
export function isForeignLatinWord(word: string): boolean {
  const letters = word.replace(/'/g, '');
  if (/[cw]/i.test(letters.replace(/ch/gi, ''))) return true; // Uzbek Latin has no c (outside "ch") and no w
  if (/^[A-Z]{2,4}$/.test(letters)) return true; // TBA, PET, PP, LED
  if (/[^A-Za-z']/.test(word)) return true; // ş, ü, é …
  return false;
}

function latinWordToCyrillicLower(w: string): string {
  let out = '';
  for (let i = 0; i < w.length; i++) {
    // "-tsiya" / "-tsion" after a vowel is always ц (geolokatsiya → геолокация, ratsion → рацион)
    if (w[i] === 't' && w[i + 1] === 's' && /^i(?:ya|on|y)/.test(w.slice(i + 2)) && i > 0 && LAT_VOWELS.includes(w[i - 1])) {
      out += 'ц';
      i++;
      continue;
    }
    const ch = w[i];
    const next = w[i + 1];
    const prev = i > 0 ? w[i - 1] : '';
    const prevIsVowel = prev !== '' && LAT_VOWELS.includes(prev);
    const prevIsLetter = prev !== '' && /[a-z]/.test(prev);
    if (ch === "'") {
      // s'h / c'h: the apostrophe only separates s and h → сҳ
      if (next === 'h' && (prev === 's' || prev === 'c')) continue;
      // tutuq belgisi between letters: ma'lumot → маълумот, san'at → санъат
      if (prevIsLetter && next && /[a-z]/.test(next)) out += 'ъ';
      continue;
    }
    if ((ch === 'o' || ch === 'g') && next === "'") {
      out += ch === 'o' ? 'ў' : 'ғ';
      i++;
      continue;
    }
    if (ch === 's' && next === 'h') { out += 'ш'; i++; continue; }
    if (ch === 'c' && next === 'h') { out += 'ч'; i++; continue; }
    if (ch === 'd' && next === 'j') { out += 'дж'; i++; continue; } // Russian-style "dj": djem → джем
    // y between consonants or after a consonant at the end is Russian ы written in Latin (Djazzy, rytsar)
    if (ch === 'y' && prevIsLetter && !prevIsVowel && prev !== "'" && (!next || !/[aeiou']/.test(next))) { out += 'и'; continue; }
    if (ch === 'y' && next && 'eoua'.includes(next)) {
      // yo' → йў (yo'q → йўқ, yo'l → йўл), not ё + '
      if (next === 'o' && w[i + 2] === "'") { out += 'й'; continue; }
      const map: Record<string, string> = { e: 'е', o: 'ё', u: 'ю', a: 'я' };
      out += map[next];
      i++;
      continue;
    }
    // Russian neuter endings written in Latin: -noe/-noye, -roe … → -ное, -рое (pirojnoe, yubileynoe, chernoe, dobroe)
    if (ch === 'o' && i >= 3 && /^y?e$/.test(w.slice(i + 1)) && /[bvgdjzklmnprstfxcq]/.test(prev)) {
      out += 'ое';
      break;
    }
    if (ch === 'e') {
      // э at the start of a word or after a vowel (elektr → электр, shoir… poeziya → поэзия)
      out += i === 0 || prevIsVowel || prev === "'" ? 'э' : 'е';
      continue;
    }
    out += LAT_SINGLE[ch] ?? ch;
  }
  return out;
}

// Suffixes written after an apostrophe on names: Telegram'dagi, ArzonBor'ga.
const NAME_SUFFIX = /^(?:ga|ka|qa|da|ta|dan|tan|ning|ni|dagi|tagi|day|dek|cha|lar|larga|lardan|ni|dir|siz|li|lik)$/;

function latinWordToCyrillic(word: string, idx: ExceptionIndex): string {
  // A capitalised name + apostrophe + suffix: the apostrophe only separates
  // the suffix (Telegram'dagi → Телеграмдаги), it is not a tutuq belgisi.
  const sep = normalizeApostrophes(word).match(/^([A-Z][A-Za-z]*[^aeiouAEIOUoOgG'])'([a-z]+)$/);
  if (sep && NAME_SUFFIX.test(sep[2])) return latinWordToCyrillic(sep[1], idx) + latinWordToCyrillic(sep[2], idx);
  const lower = normalizeApostrophes(word).toLowerCase();
  const exact = idx.latToCyr.get(lower);
  if (exact) return applyCase(word, exact);
  for (const prefix of idx.latPrefixes) {
    if (lower.startsWith(prefix)) {
      return applyCase(word, idx.latToCyr.get(prefix)! + latinWordToCyrillicLower(lower.slice(prefix.length)));
    }
  }
  return applyCase(word, latinWordToCyrillicLower(lower));
}

/**
 * A Latin word inside a Latin name: the owner's exceptions first, then foreign
 * words as they are read, then the Uzbek letter rules. Acronyms and model
 * names (LED, XQM, letters next to digits are separate tokens) stay in Latin.
 */
function foreignWordToCyrillic(word: string, idx: ExceptionIndex): string {
  const lower = normalizeApostrophes(word).toLowerCase();
  if (idx.latToCyr.has(lower)) return latinWordToCyrillic(word, idx);
  const read = FOREIGN_WORDS.get(lower);
  if (read && !/^[A-Z]{2,3}$/.test(word)) return applyCase(word, read);
  if (!isForeignLatinWord(word)) return latinWordToCyrillic(word, idx);
  if (/^[A-Z]{2,4}$/.test(word) || /[^A-Za-z']/.test(word) || word.length < 3) return word;
  return applyCase(word, readForeignWord(word));
}

// ── Cyrillic → Latin ────────────────────────────────────────────────────────

const CYR_VOWELS = 'аеёиоуэюяўыi';
const CYR_SINGLE: Record<string, string> = {
  а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', ж: 'j', з: 'z', и: 'i', й: 'y', к: 'k', л: 'l',
  м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't', у: 'u', ф: 'f', х: 'x', ч: 'ch',
  ш: 'sh', щ: 'sh', ы: 'i', э: 'e', ё: 'yo', ю: 'yu', я: 'ya', ў: "o'", қ: 'q', ғ: "g'", ҳ: 'h',
  // Kazakh/Tajik/Ukrainian letters that sometimes slip into names
  і: 'i', ї: 'yi', є: 'ye', ң: 'ng', ү: 'u', ө: 'o', ә: 'a', ұ: 'u', һ: 'h', ҷ: 'j', ӣ: 'i', ӯ: 'u',
};

function cyrillicWordToLatinLower(w: string): string {
  let out = '';
  for (let i = 0; i < w.length; i++) {
    const ch = w[i];
    const prev = i > 0 ? w[i - 1] : '';
    const next = w[i + 1];
    const atStart = i === 0;
    if (ch === 'е') {
      out += atStart || CYR_VOWELS.includes(prev) || prev === 'ъ' || prev === 'ь' ? 'ye' : 'e';
      continue;
    }
    if (ch === 'ц') {
      if (prev === 'ц') continue; // пицца → pitsa
      out += atStart || !CYR_VOWELS.includes(prev) ? 's' : 'ts';
      continue;
    }
    if (ch === 'ъ') {
      // before е/ё/ю/я the y-sound is already written (подъезд → podyezd)
      if (next && 'еёюя'.includes(next)) continue;
      if (!atStart && next) out += "'";
      continue;
    }
    if (ch === 'ь') {
      if (next === 'о') out += 'y'; // бульон → bulyon
      continue;
    }
    if (ch === 'с' && next === 'ҳ') { out += "s'"; continue; } // Исҳоқ → Is'hoq
    if (ch === 'д' && next === 'ж') { out += 'j'; i++; continue; } // джем → jem, Джинн → Jinn
    out += CYR_SINGLE[ch] ?? ch;
  }
  return out;
}

function cyrillicWordToLatin(word: string, idx: ExceptionIndex): string {
  const lower = word.toLowerCase();
  const exact = idx.cyrToLat.get(lower);
  if (exact) return applyCase(word, exact);
  for (const prefix of idx.cyrPrefixes) {
    if (lower.startsWith(prefix)) {
      return applyCase(word, idx.cyrToLat.get(prefix)! + cyrillicWordToLatinLower(lower.slice(prefix.length)));
    }
  }
  return applyCase(word, cyrillicWordToLatinLower(lower));
}

// ── Tokenizing and sizes ────────────────────────────────────────────────────

const WORD = /[A-Za-zЀ-ӿÀ-ɏ']+/;
const TOKEN = /[A-Za-zЀ-ӿÀ-ɏ']+|\d+(?:[.,]\d+)?|[^A-Za-zЀ-ӿÀ-ɏ'\d]+/g;

/** Canonical units: the Latin spelling and its Cyrillic twin. */
export const UNIT_FORMS: Record<string, { lat: string; cyr: string; base: 'g' | 'ml' | 'dona'; factor: number }> = {
  g: { lat: 'g', cyr: 'г', base: 'g', factor: 1 },
  kg: { lat: 'kg', cyr: 'кг', base: 'g', factor: 1000 },
  ml: { lat: 'ml', cyr: 'мл', base: 'ml', factor: 1 },
  l: { lat: 'L', cyr: 'л', base: 'ml', factor: 1000 },
  dona: { lat: 'dona', cyr: 'дона', base: 'dona', factor: 1 },
};

const UNIT_ALIASES: Record<string, keyof typeof UNIT_FORMS> = {
  g: 'g', gr: 'g', gramm: 'g', gram: 'g', 'г': 'g', 'гр': 'g', 'грамм': 'g', 'гм': 'g',
  kg: 'kg', 'кг': 'kg', kilo: 'kg',
  ml: 'ml', 'мл': 'ml',
  l: 'l', lt: 'l', ltr: 'l', litr: 'l', 'л': 'l', 'литр': 'l',
  dona: 'dona', 'дона': 'dona', sht: 'dona', 'шт': 'dona',
  // Uzbek "-li" forms after a number: "1 kgli", "10 donali"
  tali: 'dona', 'тали': 'dona', talik: 'dona', 'талик': 'dona',
  kgli: 'kg', 'кгли': 'kg', grli: 'g', 'грли': 'g', litrli: 'l', 'литрли': 'l', donali: 'dona', 'донали': 'dona',
};

/** A word written straight after a number that is a unit ("200гр", "1 L", "10 шт"). */
function unitOf(word: string): keyof typeof UNIT_FORMS | null {
  return UNIT_ALIASES[word.toLowerCase().replace(/\.$/, '')] ?? null;
}

export interface ProductSize {
  /** In base units: grams, millilitres or pieces. */
  value: number;
  unit: 'g' | 'ml' | 'dona';
}

/**
 * The pack size in a name ("Guruch 1 kg" → 1000 g). Multi-packs and names
 * with two different sizes return null — those are left for a person.
 */
export function parseProductSize(name: string): ProductSize | null {
  const text = name.replace(/(\d)\s*[xх×]\s*(\d)/gi, '$1×$2');
  if (/\d×\d/.test(text)) return null;
  const found: ProductSize[] = [];
  const re = /(\d+(?:[.,]\d+)?)\s*([A-Za-zЀ-ӿ]+\.?)/g;
  for (let m = re.exec(text); m; m = re.exec(text)) {
    const unit = unitOf(m[2]);
    if (!unit) continue;
    const form = UNIT_FORMS[unit];
    found.push({ value: Math.round(Number(m[1].replace(',', '.')) * form.factor * 1000) / 1000, unit: form.base });
  }
  if (found.length === 0) return null;
  const first = found[0];
  return found.every((f) => f.value === first.value && f.unit === first.unit) ? first : null;
}

export type Token = { kind: 'word' | 'number' | 'other'; text: string };

function tokenize(text: string): Token[] {
  const out: Token[] = [];
  for (const raw of text.match(TOKEN) ?? []) {
    if (/^\d/.test(raw)) out.push({ kind: 'number', text: raw });
    else if (WORD.test(raw) && raw.match(WORD)![0] === raw) out.push({ kind: 'word', text: raw });
    else out.push({ kind: 'other', text: raw });
  }
  return out;
}

/** Pulls quotes that stuck to a word ("'Quyoshli'") off it, so they aren't read as o'/tutuq. */
function splitEdgeApostrophes(tokens: Token[]): Token[] {
  const out: Token[] = [];
  for (const t of tokens) {
    if (t.kind !== 'word') { out.push(t); continue; }
    let text = t.text;
    let lead = '';
    let trail = '';
    while (text.startsWith("'")) { lead += "'"; text = text.slice(1); }
    while (text.endsWith("'") && !/[oOgG]'$/.test(text)) { trail = "'" + trail; text = text.slice(0, -1); }
    if (lead) out.push({ kind: 'other', text: lead });
    if (text) out.push({ kind: 'word', text });
    if (trail) out.push({ kind: 'other', text: trail });
  }
  return out;
}

export function prepare(text: string): Token[] {
  const normalized = normalizeApostrophes(text.normalize('NFC')).replace(/\s+/g, ' ').trim();
  const tokens = splitEdgeApostrophes(tokenize(normalized)).map((t) =>
    t.kind === 'word' ? { ...t, text: fixLookalikes(t.text) } : t,
  );
  return tokens;
}

/** Index of the word right after a number (optionally one space between), if it is a unit. */
export function isUnitAfterNumber(tokens: Token[], i: number): keyof typeof UNIT_FORMS | null {
  if (tokens[i].kind !== 'word') return null;
  const prev = tokens[i - 1];
  const prev2 = tokens[i - 2];
  const afterNumber = prev?.kind === 'number' || (prev?.kind === 'other' && prev.text === ' ' && prev2?.kind === 'number');
  if (!afterNumber) return null;
  // "1 L" is a unit, but a lone "l" or "g" mid-sentence after a number is too; a following letter-word is fine.
  return unitOf(tokens[i].text);
}

// English packaging words that turn up lowercase next to Cyrillic text
// ("big size eco towels"); in such names they stay in Latin.
export const ENGLISH_WORDS = new Set(
  ('big size eco layer layers pro extra classic fresh milk milky light soft ultra max mini plus gold premium natural original ' +
    'family pack sport active kids baby men women care clean power double super hot chicken seafood cheese strawberry cherry ' +
    'lemon orange apple mint cool ice cream chocolate coffee tea black green white red blue sweet spicy towels towel paper ' +
    'roll rolls tissue wet wipes hair shampoo shower gel body face hand and with for the of in on by new day night zero sugar free')
    .split(' '),
);

function render(tokens: Token[], target: 'lat' | 'cyr', idx: ExceptionIndex): string {
  // In a name that already has Cyrillic words, capitalised Latin words are
  // almost always brands (Snickers, President, Alpro): keep them as written
  // rather than guess their Cyrillic form. Lowercase Latin words are Uzbek
  // words typed in Latin ("dumaloq", "tuzli") and are converted.
  const hasCyrillicWords = tokens.some((t) => t.kind === 'word' && CYR.test(t.text));
  const parts: string[] = [];
  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    if (t.kind !== 'word') { parts.push(t.text); continue; }
    const unit = isUnitAfterNumber(tokens, i);
    if (unit) {
      // always "200 g" / "200 г": one space between number and unit
      parts.push((tokens[i - 1].kind === 'number' ? ' ' : '') + UNIT_FORMS[unit][target]);
      continue;
    }
    const isCyr = CYR.test(t.text);
    if (target === 'lat') parts.push(isCyr ? cyrillicWordToLatin(t.text, idx) : t.text);
    else if (isCyr || isForeignLatinWord(t.text) || (hasCyrillicWords && (/^[A-Z]/.test(t.text) || ENGLISH_WORDS.has(t.text.toLowerCase())))) {
      const mixed = isCyr || hasCyrillicWords;
      parts.push(mixed ? t.text : foreignWordToCyrillic(t.text, idx));
    }
    else parts.push(foreignWordToCyrillic(t.text, idx));
  }
  if (target === 'cyr') keepCompoundsInOneScript(tokens, parts);
  return parts.join('').replace(/\s+/g, ' ').trim();
}

/**
 * One compound joined by - & . + / must not mix scripts: "Type-C" stays
 * "Type-C" (not «Тайп-C»), "Coca-Cola", "R.O.C.S", "YL201307/Y", "27-G".
 * A Latin word next to a part that stayed in Latin keeps its Latin form when
 * it is a brand-like capitalised word or a single letter. Uzbek words
 * (o', g', sh, ch, q, x) are still converted: "Quvvatlagich-KDK".
 */
function keepCompoundsInOneScript(tokens: Token[], parts: string[]): void {
  const JOIN = /^[-&.+/]$/;
  const SEP_SOFT = /^[-&.+]$/;
  const staysLatin = (k: number) => k >= 0 && k < tokens.length && (
    (tokens[k].kind === 'word' && !CYR.test(tokens[k].text) && parts[k] === tokens[k].text) ||
    tokens[k].kind === 'number');
  let changed = true;
  while (changed) {
    changed = false;
    for (let i = 0; i < tokens.length; i++) {
      const t = tokens[i];
      if (t.kind !== 'word' || CYR.test(t.text) || parts[i] === t.text) continue;
      const single = /^[A-Za-z]$/.test(t.text);
      const brandLike = /[A-Z]/.test(t.text) && !/(o'|g'|sh|ch|q|x|')/i.test(t.text);
      if (!single && !brandLike) continue;
      const near = (k: number, sep: number) => tokens[sep]?.kind === 'other' &&
        (single ? JOIN.test(tokens[sep].text) : SEP_SOFT.test(tokens[sep].text)) &&
        staysLatin(k) && (single || tokens[k].kind === 'word');
      if (near(i - 2, i - 1) || near(i + 2, i + 1)) { parts[i] = t.text; changed = true; }
    }
  }
}

/** Any text → Uzbek Latin (Latin words are kept, apostrophes unified). */
export function toUzbekLatin(text: string, exceptions?: ExceptionList): string {
  return render(prepare(text), 'lat', getIndex(exceptions));
}

/** Any text → Uzbek Cyrillic (foreign words as they are read; acronyms stay in Latin). */
export function toUzbekCyrillic(text: string, exceptions?: ExceptionList): string {
  return render(prepare(text), 'cyr', getIndex(exceptions));
}

// ── Language detection (for the review list) ────────────────────────────────

const UZ_CYR_LETTERS = /[ўқғҳ]/i;
const UZ_WORDS = new Set([
  'билан', 'учун', 'ва', 'сут', 'нон', 'ёғ', 'ёғи', 'гўшт', 'шакар', 'туз', 'тузи', 'ун', 'гуруч', 'чой',
  'шарбат', 'шарбати', 'шиша', 'бутилка', 'қути', 'дона', 'таъмли', 'ёғлилиги', 'катта', 'кичик', 'оқ',
  'қора', 'қизил', 'яшил', 'сариқ', 'ширин', 'нав', 'олий', 'фоиз', 'юмшоқ', 'асосидаги', 'маҳсулот',
  'кукуни', 'болалар', 'аёллар', 'эркаклар', 'янги', 'тоза', 'мева', 'мевали', 'сутли', 'шоколадли',
]);
const RU_WORDS = new Set([
  'с', 'со', 'для', 'в', 'и', 'без', 'на', 'из', 'по', 'сыр', 'масло', 'молоко', 'сок', 'вода', 'хлеб',
  'мука', 'рис', 'сахар', 'соль', 'конфеты', 'печенье', 'мороженое', 'сметана', 'колбаса', 'вкусом',
  'начинкой', 'чай', 'кофе', 'яйцо', 'яйца', 'мясо', 'курица', 'говядина', 'пельмени', 'макароны',
]);
const RU_SHAPE = /[ыщ]|ь|(?:ый|ая|ое|ые|ий|ой|ого|ную|ной|ных|ями|ами|ие)$/;
const UZ_SUFFIX = /(?:ли|лик|сиз|лари|ларни|даги|ланган|тирилган|ган)$/;
const RU_LATIN_SHAPE = /(?:iy|yy|aya|oye|ye|ogo|nyy|niy)$/;
const RU_LATIN_WORDS = new Set(['s', 'so', 'dlya', 'bez', 'maslo', 'moloko', 'syr', 'smetana', 'kolbasa', 'vkusom', 'sok', 'xleb', 'hleb', 'muka']);

export type NameLanguage = 'uz' | 'ru' | 'mixed' | 'unknown';

/** Rough language of a name. Brands and sizes are ignored; "unknown" means no real hint either way. */
export function detectNameLanguage(name: string): NameLanguage {
  let uz = 0;
  let ru = 0;
  for (const t of prepare(name)) {
    if (t.kind !== 'word') continue;
    const w = t.text.toLowerCase();
    if (w.length < 1 || unitOf(w)) continue;
    if (CYR.test(w)) {
      if (UZ_CYR_LETTERS.test(w) || UZ_WORDS.has(w)) uz++;
      else if (RU_WORDS.has(w) || RU_SHAPE.test(w)) ru++;
      else if (w.length > 4 && UZ_SUFFIX.test(w)) uz++;
    } else {
      if (/[og]'/.test(w)) uz++;
      else if (RU_LATIN_WORDS.has(w) || (w.length > 4 && RU_LATIN_SHAPE.test(w) && !/(?:li|lik|siz)$/.test(w))) ru++;
    }
  }
  if (uz && ru) return 'mixed';
  if (ru) return 'ru';
  if (uz) return 'uz';
  return 'unknown';
}

// ── Putting it together ─────────────────────────────────────────────────────

export type ReviewReason =
  /** Russian name — will need a translation (stage 2). Script forms are still made. */
  | 'russian'
  /** Uzbek and Russian words mixed in one name. */
  | 'mixed_language'
  /** "ts" in a Latin word: ц or тс? (motsarella → моцарелла, but ketsa → кетса) */
  | 'ts_ambiguous'
  /** Letters outside Uzbek/Russian alphabets (ş, ü, ң …). */
  | 'unknown_letters'
  /** Converting there and back changes the word — the rules disagree with themselves. */
  | 'roundtrip'
  /** Russian words the dictionary doesn't know yet — the Uzbek name can't be made. */
  | 'translation_missing'
  /** A Russian word with several meanings ("масло": yog' or sariyog'). */
  | 'ambiguous_term';

export interface ProductNameForms {
  nameLatin: string;
  nameCyrillic: string;
  language: NameLanguage;
  size: ProductSize | null;
  reviewReasons: ReviewReason[];
}

/** Fold used to compare spellings (only for the round-trip check). */
function foldForCheck(s: string): string {
  return normalizeApostrophes(s).toLowerCase().replace(/dj/g, 'j').replace(/([^aeiou'])y(?![aeiou])/g, '$1i').replace(/[^a-z0-9]/g, '');
}

/**
 * Everything the pipeline makes from one store name. Pure and deterministic:
 * the same name and exceptions always give the same result.
 */
export function buildProductNameForms(original: string, exceptions?: ExceptionList): ProductNameForms {
  const idx = getIndex(exceptions);
  const tokens = prepare(original);
  const nameLatin = render(tokens, 'lat', idx);
  const nameCyrillic = render(tokens, 'cyr', idx);
  const language = detectNameLanguage(original);
  const reasons = new Set<ReviewReason>();
  if (language === 'ru') reasons.add('russian');
  if (language === 'mixed') reasons.add('mixed_language');

  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    if (t.kind !== 'word' || isUnitAfterNumber(tokens, i)) continue;
    if (/[À-ɏ]/.test(t.text) || /[іїєңүөәұһҷӣӯ]/i.test(t.text)) reasons.add('unknown_letters');
    if (CYR.test(t.text) || isForeignLatinWord(t.text)) continue;
    const lower = t.text.toLowerCase();
    const known = idx.latToCyr.has(lower) || idx.latPrefixes.some((p) => lower.startsWith(p));
    if (!known && /ts/.test(lower)) reasons.add('ts_ambiguous');
    const back = cyrillicWordToLatin(latinWordToCyrillic(t.text, idx), idx);
    if (!known && foldForCheck(back) !== foldForCheck(t.text)) reasons.add('roundtrip');
  }

  return { nameLatin, nameCyrillic, language, size: parseProductSize(original), reviewReasons: [...reasons] };
}

export const REVIEW_REASON_LABELS: Record<ReviewReason, string> = {
  russian: 'Ruscha nom (2-bosqichda tarjima qilinadi)',
  mixed_language: "O'zbekcha va ruscha aralash",
  ts_ambiguous: '"ts" — ц yoki тс?',
  unknown_letters: "Begona harflar (ş, ü, ң …)",
  roundtrip: "Lotin ↔ kirill o'girishda farq chiqdi",
  translation_missing: "Tarjima uchun lug'atda so'z yetishmaydi",
  ambiguous_term: "Ko'p ma'noli so'z (masalan \"масло\")",
};

/** One word in Uzbek Cyrillic (no name context: brands are not kept in Latin). */
export function wordToCyrillic(word: string, exceptions?: ExceptionList): string {
  const idx = getIndex(exceptions);
  return CYR.test(word) ? word : word.split(/(\s+)/).map((w) => (/[A-Za-z]/.test(w) ? foreignWordToCyrillic(w, idx) : w)).join('');
}

/** One word in Uzbek Latin. */
export function wordToLatin(word: string, exceptions?: ExceptionList): string {
  return CYR.test(word) ? cyrillicWordToLatin(word, getIndex(exceptions)) : normalizeApostrophes(word);
}
