/**
 * "Is this product the thing that was searched for, or only something that
 * mentions it?"
 *
 * Searching "sut" should list milk first, and only then biscuits, ice cream
 * and smetana whose names happen to contain "sut". Searching "go'sht" should
 * list meat first, then chuchvara and kolbasa.
 *
 * Every imported product carries its type in `searchExtra` (Uzbek, Russian,
 * English: "sut молоко milk", "pechenye печенье cookies"), mixed with other
 * spellings of its own name. Removing the name's own words leaves what the
 * product IS. A product whose type contains the searched word (or its
 * Russian/Uzbek translation) is a main match.
 */
import { BUILTIN_GLOSSARY } from './glossary.js';
import { normalizeSearchText } from './search.js';

export interface RankSource {
  name: string;
  nameOriginal?: string | null;
  nameLatin?: string | null;
  nameCyrillic?: string | null;
  nameRu?: string | null;
  nameEn?: string | null;
  /** The brand ('Coca-Cola'): a search for a word in it ('cola') finds that brand's products as main matches. */
  brand?: string | null;
  searchExtra: string;
}

const wordsOf = (text: string | null | undefined) =>
  normalizeSearchText(text ?? '')
    .split(' ')
    .filter((w) => w.length >= 2 && !/\d/.test(w));

/** Words that say what the product is (empty when nothing is known). */
export function productTypeWords(p: RankSource): Set<string> {
  const own = new Set([p.name, p.nameOriginal, p.nameLatin, p.nameCyrillic, p.nameRu, p.nameEn].flatMap(wordsOf));
  return new Set(wordsOf(p.searchExtra).filter((w) => w.length >= 3 && !own.has(w)));
}

/** "goshti" counts for "gosht", "sutlar" for "sut"; "sutli" does not change meaning much either. */
export function sameWord(token: string, word: string): boolean {
  return word === token || (word.startsWith(token) && word.length - token.length <= 2);
}

// Uzbek ↔ Russian single words from the built-in dictionary: "sut" ↔ "moloko", "gosht" ↔ "myaso".
let translations: Map<string, Set<string>> | null = null;
export function getTranslations(): Map<string, Set<string>> {
  if (translations) return translations;
  translations = new Map();
  const link = (a: string, b: string) => {
    if (!a || !b || a.includes(' ') || b.includes(' ')) return;
    if (!translations!.has(a)) translations!.set(a, new Set());
    translations!.get(a)!.add(b);
  };
  for (const e of BUILTIN_GLOSSARY) {
    if (e.adj) continue;
    const ru = normalizeSearchText(e.ru);
    const uzForms = [...e.uz.split('|'), ...(e.uzAlt ?? [])].map(normalizeSearchText);
    for (const uz of uzForms) {
      link(uz, ru);
      link(ru, uz);
    }
  }
  return translations;
}

/** The typed words plus their dictionary translations. */
export function queryTypeWords(tokens: string[]): Set<string> {
  const dict = getTranslations();
  const out = new Set<string>();
  for (const t of tokens) {
    out.add(t);
    for (const w of dict.get(t) ?? []) out.add(w);
  }
  return out;
}

export function isMainMatch(typeWords: Set<string>, wanted: Set<string>): boolean {
  for (const w of typeWords) for (const q of wanted) if (sameWord(q, w)) return true;
  return false;
}

/**
 * The dictionary has no English, and some products list their type only in
 * a language the dictionary doesn't link. Among the clear main matches, words
 * that most of them share ("milk" next to "sut"/"moloko") are added too.
 */
export function learnTypeWords(mainTypeSets: Set<string>[], wanted: Set<string>): Set<string> {
  const out = new Set(wanted);
  if (mainTypeSets.length < 3) return out;
  const count = new Map<string, number>();
  for (const s of mainTypeSets) for (const w of s) count.set(w, (count.get(w) ?? 0) + 1);
  for (const [w, n] of count) if (n / mainTypeSets.length >= 0.6) out.add(w);
  return out;
}

/**
 * Share of the product's type words that mean the searched thing:
 * milk {sut, moloko, milk} → 1; condensed milk {quyultirilgan, sut,
 * sgushyonka, milk, …} → low; biscuits {pechenye, cookies} → 0.
 */
export function typeShare(typeWords: Set<string>, wanted: Set<string>): number {
  if (typeWords.size === 0) return 0;
  let hit = 0;
  for (const w of typeWords) if ([...wanted].some((q) => sameWord(q, w))) hit++;
  return hit / typeWords.size;
}

/**
 * 2 — the product is the searched thing (milk for "sut"): among the
 *     closest types found for this search
 * 1 — a kind of it, or nothing is known about its type
 *     (condensed milk, milkshake; products added by hand without type words)
 * 0 — it only mentions the word (biscuits "sut ta'mli" for "sut")
 */
export function rankByType<T extends RankSource>(products: T[], tokens: string[]): Map<T, 0 | 1 | 2> {
  const types = new Map(products.map((p) => [p, productTypeWords(p)] as const));
  // "Main" is relative: oils list many type words ("kungaboqar yog'i, масло
  // подсолнечное, sunflower oil"), so a share that is low for milk can be
  // the best there is for "yog'".
  const mains = (wanted: Set<string>) => {
    const shares = new Map([...types].map(([p, s]) => [p, typeShare(s, wanted)] as const));
    const best = Math.max(0, ...shares.values());
    return { shares, isMain: (share: number) => share > 0 && share >= best * 0.5 };
  };
  const direct = queryTypeWords(tokens);
  const first = mains(direct);
  const mainSets = [...types].filter(([p]) => first.isMain(first.shares.get(p)!)).map(([, s]) => s);
  const { shares, isMain } = mains(learnTypeWords(mainSets, direct));
  const out = new Map<T, 0 | 1 | 2>();
  for (const [p, s] of types) {
    const share = shares.get(p)!;
    // "cola" is in the brand "Coca-Cola" itself, so it is not among the product's type words
    // (own-name words are removed from them) — yet a Coca-Cola is exactly what was searched for.
    const brandWords = wordsOf(p.brand);
    const brandHit = brandWords.some((w) => [...direct].some((q) => w === q));
    out.set(p, brandHit ? 2 : s.size === 0 ? 1 : isMain(share) ? 2 : share > 0 ? 1 : 0);
  }
  return out;
}
