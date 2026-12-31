/**
 * A store's own product name → a clean Uzbek Latin name.
 *
 * The main dictionary (translate.ts) refuses a name with even one unknown
 * word. A raw store file is full of such words, so its new products used to
 * come out half Russian. Here every word is written: known ones translated,
 * brands and unknown ones only put into Latin letters.
 *
 *   "мороженое Чистая линия пломбир 80г" → "Muzqaymoq Chistaya liniya plombir 80 g"
 */
import { cleanProductName } from './importRules.js';
import { kindRegex } from './kindData.js';
import { LEADING_KINDS, SHOP_BRAND_WORDS, SHOP_SHORT, SHOP_SPELLING, SHOP_STEMS, SHOP_WORDS } from './storeWords.js';
import { fixGreenWord, greenReading, translateProductName, type CompiledDictionary } from './translate.js';

const CYR = /[А-Яа-яЁёЎўҚқҒғҲҳ]/;
const LETTERS: Record<string, string> = {
  а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'yo', ж: 'j', з: 'z', и: 'i', й: 'y', к: 'k', л: 'l', м: 'm', н: 'n', о: 'o', п: 'p',
  р: 'r', с: 's', т: 't', у: 'u', ф: 'f', х: 'x', ц: 'ts', ч: 'ch', ш: 'sh', щ: 'sh', ъ: '', ы: 'i', ь: '', э: 'e', ю: 'yu', я: 'ya',
  ў: "o'", қ: 'q', ғ: "g'", ҳ: 'h',
};
const latin = (w: string) => {
  let r = [...w.toLowerCase()].map((c) => LETTERS[c] ?? c).join('');
  if (/^е/i.test(w)) r = `y${r}`;
  r = r.replace(/(?<=[aeiou])e/g, 'ye');
  return /^\p{Lu}/u.test(w) ? r[0].toUpperCase() + r.slice(1) : r;
};

const STEMS = [...SHOP_STEMS.keys()].sort((a, b) => b.length - a.length);
const byStem = (w: string): string | null => {
  if (SHOP_SHORT.has(w) && !SHOP_BRAND_WORDS.has(w)) return SHOP_SHORT.get(w)!;
  if (SHOP_BRAND_WORDS.has(w)) return null;
  for (const k of STEMS) if (w.startsWith(k) && (k.length >= 5 || w.length - k.length <= 3)) return SHOP_STEMS.get(k)!;
  return null;
};
const ENDINGS: Array<[string, string]> = [
  ['ами', 'li'], ['ями', 'li'], ['ом', 'li'], ['ем', 'li'], ['ой', 'li'], ['ью', 'li'], ['ы', ''], ['и', ''], ['у', ''], ['е', ''], ['а', ''], ['я', ''],
];
/** The Uzbek word, '' for a word to leave out, null when it isn't known. */
function word(raw: string): string | null {
  const w = raw.toLowerCase();
  if (SHOP_BRAND_WORDS.has(w) && w !== 'без' && w !== 'сладкая') return null;
  if (SHOP_WORDS.has(w)) return SHOP_WORDS.get(w)!;
  for (const [end, suffix] of ENDINGS) {
    if (!w.endsWith(end) || w.length - end.length < 3) continue;
    const base = w.slice(0, -end.length);
    for (const v of [base, `${base}а`, `${base}я`, `${base}ь`, `${base}о`, `${base}е`]) {
      const z = SHOP_WORDS.get(v);
      if (z && !z.includes(' ')) return suffix && !z.endsWith('li') ? z + suffix : z;
    }
  }
  return byStem(w);
}

const KINDS = LEADING_KINDS.map(([p, uz]) => [new RegExp(`^(?:${kindRegex(p).source})(?=[\\s,.]|$)`, 'iu'), uz] as const);
const WITHOUT: Record<string, string> = { газа: 'gazsiz', газ: 'gazsiz', сахара: 'shakarsiz', сахар: 'shakarsiz', запаха: 'hidsiz', косточек: 'danaksiz', косточки: 'danaksiz' };
const RU = '[а-яё]';
const tight = (s: string) => s.replace(/\s+/g, ' ').trim();
/** "Flint1" → "Flint" (a till's mark), "0,5 l" → "0,5 L", "48к" → "48k". */
const finish = (s: string) =>
  tight(s)
    .replace(/(?<=\p{L}{4})1(?=[\s,.]|$)/gu, '')
    .replace(/(\d) l(?![\p{L}'])/gu, '$1 L')
    .replace(/(\d)к(?!\p{L})/gu, '$1k');

/** Fixes the shop's misspellings in place, keeping capitals. */
export function fixShopSpelling(name: string): string {
  return name.replace(/(?<!\p{L})[сc][оo][сc][аa][\s-]?[сc][оo]л[аa](?!\p{L})/giu, 'Coca-Cola').replace(/[A-Za-zА-Яа-яЁё]+/g, (w) => {
    const r = SHOP_SPELLING.get(w.toLowerCase());
    return !r ? w : /^\p{Lu}/u.test(w) ? r[0].toUpperCase() + r.slice(1) : r;
  });
}

function wordByWord(name: string): string {
  let s = tight(name);
  // "зелень / зелёный": greens only among produce ("ОВ. ЗЕЛЕН"), otherwise the colour
  const reading = greenReading(name);
  const greensWord = (w: string) => reading === 'greens' || (reading === 'unknown' && /^зелень$/i.test(w));
  let kind = '';
  for (const [rx, uz] of KINDS) {
    const m = rx.exec(s);
    if (!m) continue;
    if (m[0].length < s.length) {
      s = s.slice(m[0].length).replace(/^[ ,.]+|[ ,.]+$/g, '');
      kind = uz;
    }
    break;
  }
  s = s
    .replace(new RegExp(`без (${RU}+)`, 'gi'), (all, w: string) => WITHOUT[w.toLowerCase()] ?? all)
    .replace(new RegExp(`(?<!\\p{L})не\\s*сол[её]?н+${RU}+`, 'giu'), 'tuzsiz')
    .replace(/(?<!\p{L})с\/б(?!\p{L})/giu, 'shisha')
    .replace(/(?<!\p{L})ж\/б(?!\p{L})/giu, 'temir banka')
    .replace(/(?<!\p{L})б\/с(?!\p{L})/giu, 'tuzsiz')
    .replace(new RegExp(`(?<!\\p{L})без (${RU}+)`, 'giu'), (_a, w: string) => `${word(w) || latin(w)}siz`)
    .replace(/(\d)в(\d)/g, '$1v$2')
    .replace(/(?<!\d)[A-Za-zА-Яа-яЁёЎўҚқҒғҲҳ']+|(?<=\d)[а-яё]{2,}/g, (w) =>
      !CYR.test(w) ? w : /^зел[её]н/i.test(w) ? (greensWord(w) ? "ko'kat" : 'yashil') : word(w) ?? latin(w),
    );
  s = tight(s).replace(/^[ ,.-]+|[ ,.-]+$/g, '');
  s = tight(kind ? `${kind} ${s}` : s);
  return s ? s[0].toUpperCase() + s.slice(1) : s;
}

/** Names the main dictionary is known to turn into something wrong. */
const DICTIONARY_WRONG = /туалетн\p{L}+ вода|парфюм\p{L}+ вода|для белья|^масла /iu;

export function storeNameToUzbek(raw: string, brands: Array<{ latin: string; cyrillic?: string; aliases?: string[] }> = [], dict?: CompiledDictionary): string {
  const clean = cleanProductName(fixShopSpelling(raw), brands);
  if (!DICTIONARY_WRONG.test(clean)) {
    const uz = translateProductName(clean, dict).uzLatin;
    if (uz && !CYR.test(uz)) return finish(fixGreenWord(uz));
  }
  return finish(fixGreenWord(wordByWord(clean) || clean));
}
