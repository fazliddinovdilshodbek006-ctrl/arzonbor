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
