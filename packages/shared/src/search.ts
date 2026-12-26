/**
 * Product search that ignores script and spelling differences.
 *
 * Every name (Uzbek Latin, Uzbek Cyrillic, Russian, English) is turned into
 * one lowercase Latin "search key", and the user's query goes through the
 * same function. So "yog'", "yogʻ", "ёғ" and "YOG`" all become "yog", and
 * "хлеб" / "xleb" / "hleb" all become "hleb". The key is deliberately loose
 * (q=k, x=h, ts=s, ye=e, double letters = one): it only decides what
 * matches, it is never shown to anyone.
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
  // Accents off (after the Cyrillic map, so й/ў are already letters): the
  // dot in Turkish "Çi̇kolata" used to split the word and let "cola" match a
  // chocolate; "Ülker", "Turşu" lost their first or middle letter.
  s = s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/ı/g, 'i');
  s = s
    .replace(/['‘’ʻʼ`´]/g, '') // o' / g' and every apostrophe variant
    .replace(/q/g, 'k') // qatiq / катик
    .replace(/c(?!h)/g, 'k') // cola / кола (but keep "ch")
    .replace(/x/g, 'h') // xleb / хлеб / hleb
    .replace(/dj/g, 'j') // djem / джем / jem
    .replace(/ts/g, 's') // sement / цемент (ц → ts), motsarella / mosarella
    .replace(/ye/g, 'e') // yelim / елим, pechenye / печенье
    .replace(/([b-df-hj-np-tv-z])y(?![aeiouy])/g, '$1i') // syr / сыр / sir
    .replace(/([a-z])\1+/g, '$1') // raffaello / rafaello, kassa / kasa
    .replace(/[^a-z0-9]+/g, ' ')
    .replace(/(\d)\s+(?=[a-z])/g, '$1') // "500 g" → "500g", "1 l" → "1l"
    .replace(/(\d)(?:gramm|gram|gr)\b/g, '$1g') // 200 gr / 200 гр / 200g are the same
    .replace(/(\d)(?:litr|ltr|lt)\b/g, '$1l')
    .replace(/(\d)(?:sht|ta)\b/g, '$1dona')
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

/**
 * Edit distance between two words (insert, delete, change, swap two
 * neighbours), giving up once it exceeds `max`. Used to forgive small typos.
 */
export function editDistance(a: string, b: string, max = 2): number {
  if (Math.abs(a.length - b.length) > max) return max + 1;
  const prev2 = new Array<number>(b.length + 1).fill(0);
  let prev = Array.from({ length: b.length + 1 }, (_, j) => j);
  for (let i = 1; i <= a.length; i++) {
    const cur = [i];
    let rowMin = i;
    for (let j = 1; j <= b.length; j++) {
      let v = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
      if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) v = Math.min(v, prev2[j - 2] + 1);
      cur.push(v);
      rowMin = Math.min(rowMin, v);
    }
    if (rowMin > max) return max + 1;
    prev2.splice(0, prev2.length, ...prev);
    prev = cur;
  }
  return prev[b.length];
}

/** How many typos a word of this length may have: none under 4 letters, 1 up to 7, then 2. */
export function allowedTypos(token: string): number {
  if (/^\d+$/.test(token) || token.length < 4) return 0;
  return token.length < 8 ? 1 : 2;
}

/**
 * The closest known word for a mistyped one ("guruh" → "guruch",
 * "shokalad" → "shokolad"). `vocabulary` maps each word in the catalogue to
 * how many products use it; the most common of the closest words wins.
 * A word may also be the start of a longer word ("shokalad" → "shokoladli").
 * Returns null when nothing is close enough.
 */
export function correctToken(token: string, vocabulary: ReadonlyMap<string, number>): string | null {
  const max = allowedTypos(token);
  if (max === 0) return null;
  let best: { word: string; dist: number; count: number } | null = null;
  for (const [word, count] of vocabulary) {
    if (Math.abs(word.length - token.length) > max + 3) continue;
    // compare with the whole word and with its start (still typing / suffixes)
    const whole = editDistance(token, word, max);
    const start = word.length > token.length ? editDistance(token, word.slice(0, token.length), max) : max + 1;
    const dist = Math.min(whole, start + 0.5);
    if (dist > max) continue;
    if (!best || dist < best.dist || (dist === best.dist && count > best.count)) best = { word, dist, count };
  }
  return best && best.dist > 0 ? best.word : null;
}
