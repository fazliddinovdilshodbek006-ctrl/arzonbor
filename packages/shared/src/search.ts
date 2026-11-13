/**
 * Product search that ignores script and spelling differences.
 *
 * Every name (Uzbek Latin, Uzbek Cyrillic, Russian, English) is turned into
 * one lowercase Latin "search key", and the user's query goes through the
 * same function. So "yog'", "yogʻ", "ёғ" and "YOG`" all become "yog", and
 * "хлеб" / "xleb" / "hleb" all become "hleb".
 */

const CYRILLIC_TO_LATIN: Record<string, string> = {
  а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'yo', ж: 'j', з: 'z', и: 'i',
  й: 'y', к: 'k', л: 'l', м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't',
  у: 'u', ф: 'f', х: 'x', ц: 'ts', ч: 'ch', ш: 'sh', щ: 'sh', ъ: '', ы: 'i', ь: '',
  э: 'e', ю: 'yu', я: 'ya',
  // Uzbek-specific letters
  ў: 'o', қ: 'q', ғ: 'g', ҳ: 'h',
};

export function normalizeSearchText(text: string): string {
  let s = text.toLowerCase();
  s = [...s].map((ch) => CYRILLIC_TO_LATIN[ch] ?? ch).join('');
  s = s
    .replace(/['‘’ʻʼ`´]/g, '') // o' / g' and every apostrophe variant
    .replace(/q/g, 'k') // qatiq / катик
    .replace(/c(?!h)/g, 'k') // cola / кола (but keep "ch")
    .replace(/x/g, 'h') // xleb / хлеб / hleb
    .replace(/[^a-z0-9]+/g, ' ')
    .replace(/(\d)\s+(?=[a-z])/g, '$1') // "500 g" → "500g", "1 l" → "1l"
    .trim();
  return s;
}

/** Words of the query; every one must appear in the product's search key. */
export function searchTokens(query: string): string[] {
  return normalizeSearchText(query).split(' ').filter(Boolean);
}

export function buildSearchKey(names: Array<string | null | undefined>): string {
  return names
    .filter((n): n is string => !!n)
    .map((n) => [...new Set(normalizeSearchText(n).split(' '))].join(' '))
    .filter(Boolean)
    .join(' | ');
}

/**
 * How well a product's search key matches the typed words.
 *  3 — every word is a whole word in the name ("un" → "un 1-nav")
 *  2 — every word is a whole word or the word plus a short ending
 *      ("sut" → "sutli", "olma" → "olmali"; up to 3 extra letters, and
 *      only for words of 3+ letters — "un" must not match "uni")
 *  1 — every word only starts a longer word ("un" → "unitaz");
 *      that's what someone still typing ("shok" → "shokolad") needs
 *  null — some word doesn't start any word at all
 * `inName` is true when all words were found in the product's own Uzbek name
 * (the first part of the key), not only in translations/extra keywords.
 */
export function scoreSearchMatch(searchKey: string, tokens: string[]): { tier: 1 | 2 | 3; inName: boolean } | null {
  if (tokens.length === 0) return null;
  const [own = '', ...rest] = searchKey.split(' | ');
  const ownWords = own.split(' ').filter(Boolean);
  const otherWords = rest.join(' ').split(' ').filter(Boolean);

  const levelIn = (token: string, words: string[]): number => {
    let best = 0;
    for (const w of words) {
      if (w === token) return 3;
      // Numbers stick to units ("1 sort" → "1sort", "5 kg" → "5kg"), so a number counts as whole.
      // Two-letter words ("un") only count as whole: "uni", "univ" are other words.
      const shortEnding = token.length >= 3 && w.length - token.length <= 3;
      if (w.startsWith(token)) best = Math.max(best, shortEnding || /^\d+$/.test(token) ? 2 : 1);
    }
    return best;
  };

  let tier = 3;
  let inName = true;
  for (const t of tokens) {
    const own = levelIn(t, ownWords);
    const level = Math.max(own, levelIn(t, otherWords));
    if (level === 0) return null;
    if (own < level) inName = false;
    tier = Math.min(tier, level);
  }
  return { tier: tier as 1 | 2 | 3, inName };
}

/**
 * Short words ("un", "sut", "non", "tuz") start lots of unrelated words
 * ("unitaz", "universal"), so for them only whole-word matches are kept when
 * there are any. Longer words ("shok", "kart") are usually still being typed,
 * so words that merely start with them stay in the results.
 */
export function shouldHidePrefixOnlyMatches(tokens: string[]): boolean {
  return tokens.some((t) => t.length <= 3 && !/^\d+$/.test(t));
}
