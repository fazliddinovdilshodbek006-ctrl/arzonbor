/**
 * "Alternatives" for a product: things that could replace it in the cart,
 * not just anything from the same department. Kartoshka → other kartoshka
 * (Russian, Pskent…), never lemons or apples; Lactel milk → other milk,
 * not Lactel yogurt.
 *
 * Works only from the product names and the extra search words
 * (`searchExtra`, which holds the product type in uz/ru/en).
 */
import { normalizeSearchText } from './search.js';

export interface AlternativeSource {
  id: string;
  name: string;
  nameRu: string | null;
  nameEn: string | null;
  searchExtra: string;
  isApproximate: boolean;
}

// Words that say nothing about what the product is.
const FILLER = new Set([
  'kg', 'kgli', 'kilo', 'gr', 'gramm', 'ml', 'litr', 'dona', 'donali', 'sht', 'tali', 'pachka', 'paket', 'paketah',
  'upakovka', 'katta', 'kichik', 'mayda', 'mini', 'maksi', 'yangi', 'new', 'klassik', 'classic', 'original', 'arzon',
  'patnus', 'butilka', 'shisha', 'pet', 'karton', 'kuti', 'banka', 'va', 'bilan', 'dlya', 'so', 'vkusom',
]);

const words = (text: string | null | undefined) =>
  new Set(
    normalizeSearchText(text ?? '')
      .split(' ')
      .filter((w) => w.length >= 3 && !/\d/.test(w) && !FILLER.has(w)),
  );

interface Profile {
  head: string | undefined;
  name: Set<string>;
  identity: Set<string>;
}

function profile(p: AlternativeSource, noise: Set<string>, series: Set<string>): Profile {
  const name = new Set([...words(p.name), ...words(p.nameRu), ...words(p.nameEn)].filter((w) => !noise.has(w)));
  const extra = [...words(p.searchExtra)].filter((w) => !noise.has(w));
  const head = [...words(p.name)].find((w) => !noise.has(w));
  const identity = new Set([...name, ...extra]);
  // A first word shared by many packaged products is usually the brand
  // ("Lactel …", "Snickers …"). Matching on it would offer Lactel yogurt for
  // Lactel milk, so packaged goods are compared on what they are, not who makes them.
  if (!p.isApproximate && head && series.has(head)) identity.delete(head);
  return { head, name, identity };
}

function jaccard(a: Set<string>, b: Set<string>) {
  let shared = 0;
  for (const w of a) if (b.has(w)) shared++;
  return shared === 0 ? 0 : shared / (a.size + b.size - shared);
}

/**
 * Picks replacements for `target` from `pool` (normally its own category),
 * best match first. Returns an empty list rather than unrelated products.
 *
 * - Loose goods (fruit, vegetables, meat — `isApproximate`): the same thing
 *   from another place or variety, i.e. the same first word of the name
 *   ("Kartoshka Rossiya" for "Kartoshka").
 * - Packaged goods: same product type. Compares all name + type words, so
 *   "Lactel молоко" matches "Musaffo sut" (both are milk) but not
 *   "Lactel yogurt" (same brand, different thing).
 */
export function pickAlternatives<T extends AlternativeSource>(target: T, pool: T[], limit = 20): T[] {
  // Words found in most of the department ("mevalar", "konfet", "sabzavot")
  // describe the department, not the product.
  const df = new Map<string, number>();
  for (const p of pool) for (const w of new Set([...words(p.name), ...words(p.searchExtra)])) df.set(w, (df.get(w) ?? 0) + 1);
  const noise = new Set([...df].filter(([, n]) => pool.length >= 20 && n / pool.length > 0.3).map(([w]) => w));

  const firstWords = new Map<string, number>();
  for (const p of pool) {
    const w = [...words(p.name)][0];
    if (w) firstWords.set(w, (firstWords.get(w) ?? 0) + 1);
  }
  const series = new Set([...firstWords].filter(([, n]) => n >= 3).map(([w]) => w));

  const t = profile(target, noise, series);
  if (!t.head) return [];

  const scored: Array<{ p: T; score: number }> = [];
  for (const p of pool) {
    if (p.id === target.id) continue;
    const c = profile(p, noise, series);
    if (target.isApproximate) {
      if (c.name.has(t.head)) scored.push({ p, score: 1 + jaccard(t.identity, c.identity) });
    } else {
      const score = jaccard(t.identity, c.identity);
      if (score >= 0.3) scored.push({ p, score });
    }
  }
  return scored.sort((a, b) => b.score - a.score).slice(0, limit).map((x) => x.p);
}
