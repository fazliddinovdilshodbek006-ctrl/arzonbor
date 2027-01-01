/**
 * "Is the searched word the product, or only its flavour?"
 *
 * Searching "kartoshka" (potato) must list potatoes, not Lay's potato chips;
 * "sarimsoq" (garlic) must list garlic, not garlic croutons, garlic ketchup or
 * Lay's with garlic flavour. But "Lays sarimsoqli" must still find Lay's with
 * garlic: there "lays" names the product and "sarimsoqli" only narrows it.
 *
 * For every product found, its words are split into what the product IS
 * (type noun, brand, the flavour family's own name) and its flavour:
 *  - the family's variantLabel (unless it is the kind: "Sarimsoq Grenki");
 *  - words with the Uzbek "-li"/"-lik" suffix (kartoshkali, sarimsoqli,
 *    smetana-piyozli; "-ли", "-лик" in Cyrillic);
 *  - the word before "ta'mli", "ta'mi", "ta'm", "qo'shilgan", the words
 *    after Russian "со вкусом", "с" (and "va"/"и" chains);
 *  - their dictionary translations (sarimsoq ↔ чеснок).
 * A typed word that matches only flavour words doesn't make the product a
 * match, unless another typed word matched what the product is.
 *
 * Basic foods (fruit and vegetables, milk, meat) have one more rule: for
 * "pomidor" the shopper wants tomatoes, so a product from another section
 * stays only when the word opens its name ("Kartoshka pirojnoe", "Pomidor
 * pastasi"), or it is the dried, canned or spice form, or a children's
 * product. "Tanho pomidor ketchupi", "Bars pomidor sousidagi kilka" go.
 *
 * All of this runs on the products the search already loaded: no extra
 * queries, nothing stored.
 */
import { getTranslations, productTypeWords } from './searchRank.js';
import { normalizeSearchText } from './search.js';

export interface FlavourSource {
  name: string;
  nameOriginal?: string | null;
  nameLatin?: string | null;
  nameCyrillic?: string | null;
  nameRu?: string | null;
  brand?: string | null;
  category?: string | null;
  variantLabel?: string | null;
  /** The flavour family's name: the product without its flavour ("Flint 60 g"). */
  familyName?: string | null;
  /** Other spellings and the product's type ("chips чипсы"), as imported. */
  searchExtra?: string | null;
  searchKey: string;
  /** Number of stores selling it: weighs which section the searched thing lives in. */
  storeCount?: number;
}

/** Sections whose goods are the thing itself (tomatoes, milk, meat), not something flavoured with it. */
const STAPLE_SECTIONS = new Set(['MEVA_SABZAVOT', 'SUT_TUXUM', 'GOSHT_KOLBASA']);

/** "-lik" nouns that are a product kind, never a flavour. */
const LIK_NOUNS = new Set(['ichimlik', 'shirinlik', 'tozalik', 'gozalik', 'kunlik', 'haftalik', 'oylik', 'yilik', 'bolalik']);
// "uchun" / "для" (for kids, for cats) say who it's for: that is what people search, so not a flavour.
const TASTE_BEFORE = new Set(['tam', 'tamli', 'tami', 'tamida', 'tamlari', 'koshilgan']);
const TASTE_AFTER = new Set(['vkus', 'vkusom', 'vkusa', 'vkuse', 's', 'so']);
const AND = new Set(['va', 'i', 'bilan']);
/** Dried, canned or spice forms of a fruit or vegetable: still the thing for "olma", "sarimsoq". */
const FORM_WORD = /^(kuritilgan|kuruk|koki(si)?$|sushen|ziravor|spesi|priprav|kukun|konserv|marin|pasta(si)?$|tuzlang|solen|kvashen|muzlatilgan|zamorojen)/;

const isWord = (w: string | undefined): w is string => !!w && /^[a-z]+$/.test(w) && w.length >= 2;
const UNITS = new Set(['kg', 'gr', 'ml', 'dona', 'sht', 'ta', 'litr', 'mm', 'sm', 'pachka', 'paket', 'up']);
/** A word of the name, not a unit ("kg", "dona"). */
const isNameWord = (w: string | undefined): w is string => isWord(w) && !UNITS.has(w);

/** "kartoshkali" → "kartoshka", "sarimsokli" → "sarimsok"; null when not a "-li"/"-lik" word. */
export function liStem(word: string): string | null {
  if (!/^[a-z]+$/.test(word) || LIK_NOUNS.has(word)) return null;
  const m = /^(.+?)(lik|li)$/.exec(word);
  return m && m[1].length >= 3 ? m[1] : null;
}

/** "smetana-piyozli" → "smetana va piyozli", so both words count as the flavour. */
function splitFlavourCompounds(text: string): string {
  return text.replace(/([\p{L}'ʻ’`]+)-(?=[\p{L}'ʻ’`]+(?:li|lik|ли|лик)(?![\p{L}]))/giu, '$1 va ');
}

/** "ketchup" / "ketchupi", "sut" / "suti": one word with a short Uzbek ending. */
const sameStem = (stem: string, word: string) =>
  word === stem || (stem.length >= 3 && word.startsWith(stem) && word.length - stem.length <= 3);

const wordsOf = (text: string | null | undefined): string[] =>
  text ? normalizeSearchText(splitFlavourCompounds(text)).split(' ').filter(Boolean) : [];

/** Words of one name that only say its flavour. */
function flavourWordsIn(words: string[]): Set<string> {
  const out = new Set<string>();
  const markBack = (from: number) => {
    for (let j = from; j >= 0 && isWord(words[j]); j -= 2) {
      if (AND.has(words[j]) || TASTE_BEFORE.has(words[j])) break;
      out.add(words[j]);
      if (!AND.has(words[j - 1] ?? '')) break;
    }
  };
  const markForward = (from: number) => {
    for (let j = from, n = 0; j < words.length && isWord(words[j]) && n < 3; j++) {
      if (AND.has(words[j])) continue;
      if (TASTE_AFTER.has(words[j])) continue;
      out.add(words[j]);
      n++;
      if (!AND.has(words[j + 1] ?? '')) break;
    }
  };
  words.forEach((w, i) => {
    if (TASTE_BEFORE.has(w)) {
      if (w !== 'koshilgan') out.add(w);
      markBack(i - 1);
    } else if (TASTE_AFTER.has(w)) {
      markForward(i + 1);
    } else if (liStem(w)) {
      out.add(w);
      if (AND.has(words[i - 1] ?? '')) markBack(i - 2);
    }
  });
  return out;
}

interface Analysis {
  keyWords: string[];
  isFlavour: (w: string) => boolean;
  /** The word that opens the name ("Kartoshka pirojnoe", "Pomidor pastasi"): the product's own kind. */
  heads: Set<string>;
  /** Heads, the word after the brand and the last word: used only to find the searched thing's section. */
  voteWords: Set<string>;
  brand: Set<string>;
  hasFormWord: boolean;
}

function analyse(p: FlavourSource): Analysis {
  const primary = wordsOf(p.nameLatin ?? p.name);
  const family = wordsOf(p.familyName);
  const brand = new Set(wordsOf(p.brand).filter(isWord));
  const others = [p.name, p.nameCyrillic, p.nameRu, p.nameOriginal].map(wordsOf);

  const flavour = new Set<string>();
  for (const words of [primary, ...others]) for (const w of flavourWordsIn(words)) flavour.add(w);
  if (p.familyName) {
    // The flavour inside a family card, unless the word is the product's kind
    // (in the family name, or among its type words: "Sarimsoq Grenki" → grenki stays).
    const kinds = [...family, ...productTypeWords({ ...p, searchExtra: p.searchExtra ?? '' })];
    for (const w of wordsOf(p.variantLabel)) if (isWord(w) && !kinds.some((k) => sameStem(k, w) || sameStem(w, k))) flavour.add(w);
  }
  for (const w of [...flavour]) if (AND.has(w) || TASTE_AFTER.has(w)) flavour.delete(w);

  // What the product is, by its own Uzbek name (and family name): a word there outside a flavour stays core.
  const core = new Set([...primary.filter((w) => isWord(w) && !flavour.has(w)), ...family, ...brand]);

  const stems = new Set<string>();
  const dict = getTranslations();
  for (const w of flavour) {
    const s = liStem(w) ?? w;
    if (s.length < 3) continue;
    stems.add(s);
    for (const t of dict.get(s) ?? []) if (t.length >= 4) stems.add(t);
  }
  const coreList = [...core];
  const isFlavour = (w: string) =>
    !coreList.some((c) => sameStem(c, w)) && (flavour.has(w) || [...stems].some((s) => sameStem(s, w)));

  // The word that opens the name ("Kartoshka pirojnoe", "Pomidor pastasi") is the product's own kind.
  const heads = new Set<string>();
  // For finding the searched thing's section, also the word after the brand
  // ("Lactel sut") and the last word, Uzbek-style ("Yangi kartoshka").
  const voteWords = new Set<string>();
  for (const words of [primary, family]) {
    const alpha = words.filter(isNameWord);
    if (alpha[0]) heads.add(alpha[0]);
    const afterBrand = alpha.find((w) => !brand.has(w));
    if (afterBrand) voteWords.add(afterBrand);
  }
  const last = primary.filter(isNameWord).filter((w) => !brand.has(w)).pop();
  if (last) voteWords.add(last);
  for (const h of heads) voteWords.add(h);
  for (const set of [heads, voteWords]) for (const w of [...set]) if (isFlavour(w)) set.delete(w);

  const keyWords = [...new Set(p.searchKey.split(/[ |]+/).filter(Boolean))];
  return { keyWords, isFlavour, heads, voteWords, brand, hasFormWord: keyWords.some((w) => FORM_WORD.test(w)) };
}

/**
 * The typed word, plus its stem when it was typed with "-li": "sarimsoqli"
 * must also find "Lay's sarimsoq". Such a word asks for the flavour on purpose.
 */
export function queryForms(token: string): string[] {
  const s = liStem(token);
  return s && s.length >= 4 ? [token, s] : [token];
}

/**
 * How each product fits the search:
 *  3 — a word typed with "-li" ("sarimsoqli") found the product's flavour
 *  2 — a typed word is what the product is
 *  1 — the same, but for a basic food (tomato, milk) it's from another
 *      section and kept only because the word opens its name, or it's the
 *      dried/canned/spice or children's form ("Kartoshka pirojnoe")
 *  0 — typed words only found its flavour (Lay's for "kartoshka"), or the
 *      word is buried in another section's product ("Tanho pomidor ketchupi")
 * Leave out the 0s whenever anything scored higher.
 */
export function rankByFlavour<T extends FlavourSource>(products: T[], tokens: string[]): Map<T, 0 | 1 | 2 | 3> {
  const info = new Map(products.map((p) => [p, analyse(p)] as const));
  const plainTokens = tokens.filter((t) => queryForms(t).length === 1 && !/^\d/.test(t));

  // Which section the searched thing lives in: products whose name opens
  // (or, Uzbek-style, ends) with the typed word, weighed by how many stores sell them.
  const votes = new Map<string, number>();
  for (const [p, a] of info) {
    if (!p.category) continue;
    const hit = plainTokens.some((t) => [...a.voteWords].some((w) => w === t || (w.startsWith(t) && w.length - t.length <= 3)));
    if (hit) votes.set(p.category, (votes.get(p.category) ?? 0) + 1 + (p.storeCount ?? 0));
  }
  let home: string | null = null;
  let best = 0;
  for (const [c, n] of votes) if (n > best) [home, best] = [c, n];
  // Fruit and vegetables win even as a small share: "banan" means bananas even
  // when many sweets and drinks end with the word.
  if ((votes.get('MEVA_SABZAVOT') ?? 0) >= best * 0.15 && votes.has('MEVA_SABZAVOT')) home = 'MEVA_SABZAVOT';
  const staple = home !== null && STAPLE_SECTIONS.has(home);

  const out = new Map<T, 0 | 1 | 2 | 3>();
  for (const [p, a] of info) {
    let deliberate = false;
    let core = false;
    for (const t of tokens) {
      const forms = queryForms(t);
      const matches = a.keyWords.filter((w) => forms.some((f) => w.startsWith(f)));
      if (matches.length === 0) continue;
      if (forms.length > 1) {
        if (matches.some(a.isFlavour)) deliberate = true;
        else core = true;
        continue;
      }
      // Typing the suffix too ("tufli", "vafli") means that word itself, not its stem.
      const coreMatches = matches.filter((w) => !a.isFlavour(w) || ((liStem(w)?.length ?? Infinity) < t.length));
      if (coreMatches.length === 0) continue;
      const inHome = !staple || p.category === home || p.category === 'BOLALAR';
      if (inHome || a.hasFormWord || coreMatches.some((w) => a.heads.has(w) || a.brand.has(w))) core = true;
    }
    out.set(p, deliberate ? 3 : core ? (staple && p.category !== home ? 1 : 2) : 0);
  }
  return out;
}
