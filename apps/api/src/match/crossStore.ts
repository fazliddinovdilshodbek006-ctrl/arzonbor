/**
 * Finds the same product listed by different stores when the names are written
 * very differently: "Lays 105 g" in one store and "Lay's Chips Smetana-zelen 105 г"
 * in another, "Ermak oq 100 g" against "Ермак белый шоколад 100 г".
 *
 * The owner's rule: one product is one card. Brand, flavour, size and price that
 * agree make two names one product, however they are written; a different brand,
 * flavour or size, or a price that is far apart, keeps them separate.
 *
 * Every name form of a product (store text, Uzbek Latin, Cyrillic, Russian) is
 * read into brand, flavour/variant words, pack size, package kind, product kind
 * and the remaining "content" words. Candidates come from shared content words
 * and from the same brand + size, and only from stores the source doesn't sell
 * in (a store never lists one product twice on purpose).
 *
 * Each candidate gets a tier:
 *  - auto:   everything agrees (or one side just says less while nothing else in
 *            the other store could be meant) and the price is close;
 *  - review: likely, but a person should look (a flavour or size written on one
 *            card only while the other store sells several, the price near the
 *            owner's limit, unmatched words);
 * and anything with a clash (brand, flavour, size, package, kind, price 70%+
 * apart) is dropped. Nothing is merged from here: the script writes the list,
 * a person checks it, and the accepted pairs go into a migration.
 */
import {
  BUILTIN_BRANDS,
  DESCRIPTION_WORDS,
  FILLER_WORDS,
  FLAVOR_SYNONYMS,
  IMPORT_BRANDS,
  MatchIndex,
  PRODUCT_KIND_WORDS,
  VARIANT_WORDS,
  importKey,
  matchParts,
  nameSizes,
  similarity,
  soundKey,
} from '@arzonbor/shared';

export interface StoreProduct {
  id: string;
  /** Every name form: store text, Latin, Cyrillic, Russian. */
  names: Array<string | null | undefined>;
  brand?: string | null;
  prices: Array<{ storeId: string; amount: number }>;
  hasImage?: boolean;
}

export type Agreement = 'eq' | 'one' | 'none';

export interface CrossCandidate {
  fromId: string;
  intoId: string;
  tier: 'auto' | 'review';
  score: number;
  /** Highest price ÷ lowest price between the two cards (1.25 = 25% dearer). */
  ratio: number | null;
  brand: Agreement;
  size: Agreement;
  flavor: Agreement;
  /** Content words only one side has (after spelling and script are folded). */
  onlyFrom: string[];
  onlyInto: string[];
  /** Other cards in the target's stores with the same brand and size: the one-sided name could mean any of them. */
  siblings: number;
  /** What the import matcher (MatchIndex) says about this pair, when it picked the same card. */
  importVerdict?: 'same' | 'unsure';
  notes: string[];
}

/** The owner's price limit: one card 70% dearer than the other is another product; from 60% a person looks. */
export const PRICE_APART = 1.7;
export const PRICE_LOOK = 1.6;

const FILLER = new Set(FILLER_WORDS);
const DESCRIPTION = new Set(DESCRIPTION_WORDS);
const KIND = new Set(Object.keys(PRODUCT_KIND_WORDS).map(importKey));
const FLAVOR = new Set(Object.keys(FLAVOR_SYNONYMS).map(importKey));
const VARIANT = new Set(VARIANT_WORDS.filter((w) => !/^\d+$/.test(w) && !DESCRIPTION.has(w)));
const isVariant = (w: string) => FLAVOR.has(w) || VARIANT.has(w);

const sk = (w: string) => (w.length >= 4 ? soundKey(w) : w);
const near = (a: string, b: string) =>
  a === b || (a.length >= 4 && b.length >= 4 && (sk(a) === sk(b) || (similarity(a, b) >= 85 && !(isVariant(a) && isVariant(b)))));

interface Form {
  words: string[]; // content words
  variants: Set<string>;
  kinds: Set<string>;
  pack: string | null;
  size: string;
}

interface Item {
  p: StoreProduct;
  stores: Set<string>;
  amounts: number[];
  forms: Form[];
  brands: Set<string>;
  sizes: Set<string>;
  variants: Set<string>;
  kinds: Set<string>;
  packs: Set<string>;
}

/** Brand forms (importKey) → one canonical brand, from the built-in lists and the brands the catalogue already carries. */
function brandIndex(products: StoreProduct[]): { exact: Map<string, string>; sound: Map<string, string>; maxLen: number } {
  const exact = new Map<string, string>();
  const add = (form: string | undefined, canon: string) => {
    const k = form ? importKey(form) : '';
    if (k.length >= 3 && !DESCRIPTION.has(k) && !FILLER.has(k) && !isVariant(k) && !KIND.has(k) && !exact.has(k)) exact.set(k, canon);
  };
  for (const b of BUILTIN_BRANDS) {
    const canon = importKey(b.latin);
    for (const f of [b.latin, b.cyrillic, ...(b.aliases ?? [])]) add(f, canon);
  }
  for (const [latin, forms] of IMPORT_BRANDS) {
    const canon = exact.get(importKey(latin)) ?? importKey(latin);
    for (const f of [latin, ...forms]) add(f, canon);
  }
  // brands the name pipeline already found on two or more cards
  const seen = new Map<string, number>();
  for (const p of products) if (p.brand) seen.set(importKey(p.brand), (seen.get(importKey(p.brand)) ?? 0) + 1);
  for (const [k, n] of seen) if (n >= 2) add(k, exact.get(k) ?? k);
  const sound = new Map<string, string>();
  for (const [k, canon] of exact) if (!k.includes(' ') && k.length >= 5) sound.set(soundKey(k), canon);
  const maxLen = Math.max(...[...exact.keys()].map((k) => k.split(' ').length));
  return { exact, sound, maxLen };
}

function readForm(key: string, brandWords: Set<string>): Form {
  const parts = matchParts(key);
  const variants = new Set<string>();
  const kinds = new Set<string>();
  const words: string[] = [];
  for (const w of parts.words) {
    if (/^[\d.,%]+$/.test(w) || FILLER.has(w)) continue;
    if (isVariant(w)) variants.add(w);
    else if (KIND.has(w)) kinds.add(w);
    else if (!DESCRIPTION.has(w) && !brandWords.has(w)) words.push(w);
  }
  return { words, variants, kinds, pack: parts.pack, size: nameSizes(key).map((x) => x.v).join('|') };
}

function readProduct(p: StoreProduct, brands: ReturnType<typeof brandIndex>): Item {
  const keys = [...new Set(p.names.filter((n): n is string => !!n).map(importKey).filter(Boolean))];
  const found = new Set<string>();
  const brandWords = new Set<string>();
  if (p.brand) {
    const k = importKey(p.brand);
    found.add(brands.exact.get(k) ?? k);
    for (const w of k.split(' ')) brandWords.add(w);
  }
  for (const key of keys) {
    const toks = key.split(' ');
    for (let i = 0; i < toks.length; i++) {
      for (let n = Math.min(brands.maxLen, toks.length - i); n >= 1; n--) {
        const g = toks.slice(i, i + n).join(' ');
        const canon = brands.exact.get(g) ?? (n === 1 && g.length >= 5 ? brands.sound.get(soundKey(g)) : undefined);
        if (canon) {
          found.add(canon);
          for (const w of toks.slice(i, i + n)) brandWords.add(w);
          break;
        }
      }
    }
  }
  const forms = keys.map((k) => readForm(k, brandWords)).filter((f) => f.words.length || f.variants.size || found.size);
  const union = <T>(pick: (f: Form) => Iterable<T>) => new Set(forms.flatMap((f) => [...pick(f)]));
  return {
    p,
    stores: new Set(p.prices.map((x) => x.storeId)),
    amounts: p.prices.map((x) => x.amount).filter((a) => a > 0),
    forms,
    brands: found,
    sizes: new Set(forms.map((f) => f.size).filter(Boolean)),
    variants: union((f) => f.variants),
    kinds: union((f) => f.kinds),
    packs: new Set(forms.map((f) => f.pack).filter((x): x is string => !!x)),
  };
}

const agree = <T>(a: Set<T>, b: Set<T>): Agreement | 'clash' => {
  if (!a.size && !b.size) return 'none';
  if (!a.size || !b.size) return 'one';
  return [...a].some((x) => b.has(x)) ? 'eq' : 'clash';
};

/** Flavours / variants: the same set, one side silent, or a clash (a different flavour on each side). */
function variantAgreement(a: Set<string>, b: Set<string>): Agreement | 'clash' {
  if (!a.size && !b.size) return 'none';
  if (!a.size || !b.size) return 'one';
  const onlyA = [...a].filter((x) => ![...b].some((y) => near(x, y)));
  const onlyB = [...b].filter((x) => ![...a].some((y) => near(x, y)));
  if (!onlyA.length && !onlyB.length) return 'eq';
  return 'clash';
}

function priceRatio(a: number[], b: number[]): number | null {
  if (!a.length || !b.length) return null;
  return Math.min(...a.flatMap((x) => b.map((y) => Math.max(x, y) / Math.min(x, y))));
}

export interface FindOptions {
  /** Which products to find a twin for (e.g. cards sold only in one store). */
  isSource: (p: StoreProduct) => boolean;
  /** Candidates kept per source, best first. */
  perSource?: number;
  /** Words on more products than this are too common to find candidates by. */
  maxDf?: number;
  minScore?: number;
}

export function findCrossStoreMatches(products: StoreProduct[], opts: FindOptions): CrossCandidate[] {
  const { isSource, perSource = 2, maxDf = 400, minScore = 0.2 } = opts;
  const brands = brandIndex(products);
  const items = products.filter((p) => p.prices.length).map((p) => readProduct(p, brands));

  // how common each word is (by sound), for weighting and for the candidate index
  const df = new Map<string, number>();
  for (const it of items) for (const w of new Set(it.forms.flatMap((f) => f.words.map(sk)))) df.set(w, (df.get(w) ?? 0) + 1);
  const weight = (w: string) => 1 / Math.log2(2 + (df.get(sk(w)) ?? 0));

  const byWord = new Map<string, number[]>();
  const byBrand = new Map<string, number[]>();
  items.forEach((it, i) => {
    for (const w of new Set(it.forms.flatMap((f) => f.words.map(sk)))) {
      if ((df.get(w) ?? 0) > maxDf) continue;
      (byWord.get(w) ?? byWord.set(w, []).get(w)!).push(i);
    }
    for (const b of it.brands) for (const s of it.sizes.size ? it.sizes : ['']) {
      const k = `${b}#${s}`;
      (byBrand.get(k) ?? byBrand.set(k, []).get(k)!).push(i);
    }
  });

  const matcher = new MatchIndex(
    products.filter((p) => p.prices.length).map((p) => ({ id: p.id, name: p.names.find(Boolean) ?? '', names: p.names, prices: p.prices.map((x) => x.amount) })),
  );

  const out: CrossCandidate[] = [];
  for (const a of items) {
    if (!isSource(a.p)) continue;
    const cand = new Set<number>();
    for (const w of new Set(a.forms.flatMap((f) => f.words.map(sk)))) for (const j of byWord.get(w) ?? []) cand.add(j);
    for (const b of a.brands) {
      for (const s of a.sizes.size ? a.sizes : ['']) for (const j of byBrand.get(`${b}#${s}`) ?? []) cand.add(j);
      // the source gives no size: any size of the brand (checked below by price and siblings)
      if (!a.sizes.size) for (const [k, list] of byBrand) if (k.startsWith(`${b}#`)) for (const j of list) cand.add(j);
    }

    const mine: CrossCandidate[] = [];
    for (const j of cand) {
      const b = items[j];
      if (b.p.id === a.p.id || [...a.stores].some((s) => b.stores.has(s))) continue;
      const brand = agree(a.brands, b.brands);
      const size = agree(a.sizes, b.sizes);
      const flavor = variantAgreement(a.variants, b.variants);
      if (brand === 'clash' || size === 'clash' || flavor === 'clash') continue;
      if (agree(a.packs, b.packs) === 'clash' || agree(a.kinds, b.kinds) === 'clash') continue;
      const ratio = priceRatio(a.amounts, b.amounts);
      if (ratio != null && ratio >= PRICE_APART) continue;

      // best pair of name forms by shared content words (folded by sound and spelling)
      let best = { s: -1, onlyA: [] as string[], onlyB: [] as string[], shared: [] as string[] };
      for (const x of a.forms) for (const y of b.forms) {
        const usedB = new Set<number>();
        let shared = 0;
        const onlyA: string[] = [];
        const both: string[] = [];
        for (const w of x.words) {
          const k = y.words.findIndex((v, i) => !usedB.has(i) && near(w, v));
          if (k >= 0) {
            usedB.add(k);
            shared += weight(w);
            both.push(w);
          } else onlyA.push(w);
        }
        const onlyB = y.words.filter((_, i) => !usedB.has(i));
        const total = Math.sqrt(x.words.reduce((t, w) => t + weight(w), 0) * y.words.reduce((t, w) => t + weight(w), 0)) || 1;
        const s = shared / total;
        if (s > best.s || (s === best.s && onlyA.length + onlyB.length < best.onlyA.length + best.onlyB.length)) best = { s, onlyA, onlyB, shared: both };
      }
      const brandBonus = brand === 'eq' ? 0.5 : 0;
      const score = best.s + brandBonus;
      if (score < minScore || (best.s <= 0 && brand !== 'eq')) continue;

      // other cards in the target's stores with this brand (and this size, when the source gives one):
      // a name that says less could mean any of them
      let siblings = 0;
      if (brand === 'eq' && (flavor === 'one' || size === 'one')) {
        const seen = new Set<number>();
        for (const br of b.brands) {
          const keys = a.sizes.size ? [...a.sizes].map((x) => `${br}#${x}`) : [...byBrand.keys()].filter((k) => k.startsWith(`${br}#`));
          for (const key of keys) for (const k of byBrand.get(key) ?? []) {
            if (k === j || seen.has(k)) continue;
            seen.add(k);
            const c = items[k];
            if (c.p.id !== a.p.id && [...b.stores].some((st) => c.stores.has(st))) siblings++;
          }
        }
      }

      // the words that tie the two names: rare enough to name one product, not a whole shelf
      const rare = (w: string) => (df.get(sk(w)) ?? 0) <= 30 && w.length >= 3;
      const sharedRare = best.shared.filter(rare).length;
      const rareA = best.onlyA.filter(rare).length;
      const rareB = best.onlyB.filter(rare).length;
      if (brand !== 'eq') {
        // without a common brand, only a rare shared word ties them, and neither side may name something the other lacks
        if (!sharedRare || (rareA && rareB)) continue;
      } else if (rareA && rareB && size !== 'eq') continue;

      const notes: string[] = [];
      const words = best.onlyA.length + best.onlyB.length;
      let tier: 'auto' | 'review' = 'review';
      const priceOk = ratio == null ? false : ratio < PRICE_LOOK;
      if (ratio != null && ratio >= PRICE_LOOK) notes.push('narx chegarada');
      if (brand !== 'eq' && best.s < 0.5) notes.push("brend yo'q, so'zlar kam");
      if (siblings) notes.push(`do'konda yana ${siblings} ta shu brend/hajm`);
      if (size === 'eq' && (flavor === 'eq' || flavor === 'none') && priceOk && !words && brand === 'eq') tier = 'auto';
      else if (size === 'eq' && flavor === 'one' && brand === 'eq' && !siblings && priceOk && !words) tier = 'auto';
      else if (size === 'one' && (flavor === 'eq' || flavor === 'none') && brand === 'eq' && !siblings && ratio != null && ratio <= 1.15 && !words) tier = 'auto';
      mine.push({
        fromId: a.p.id,
        intoId: b.p.id,
        tier,
        score: +score.toFixed(3),
        ratio: ratio == null ? null : +ratio.toFixed(2),
        brand,
        size,
        flavor,
        onlyFrom: best.onlyA,
        onlyInto: best.onlyB,
        siblings,
        notes,
      });
    }
    mine.sort((x, y) => (x.tier === y.tier ? 0 : x.tier === 'auto' ? -1 : 1) || y.score - x.score || (x.ratio ?? 9) - (y.ratio ?? 9));
    const kept = mine.slice(0, perSource).filter((c, i, l) => i === 0 || c.score >= l[0].score - 0.15);
    if (kept.length) {
      const m = matcher.find(
        a.p.names.filter((n): n is string => !!n),
        a.amounts[0] ?? null,
        (id) => !kept.some((k) => k.intoId === id),
      );
      const hit = m && m.verdict !== 'different' ? kept.find((k) => k.intoId === m.productId) : undefined;
      if (hit && m) hit.importVerdict = m.verdict as 'same' | 'unsure';
      // two good candidates in one store: the name doesn't say which
      if (kept.length > 1 && kept[0].tier === 'auto' && kept[1].score >= kept[0].score - 0.05) {
        kept[0].tier = 'review';
        kept[0].notes.push('ikkinchi nomzod ham yaqin');
      }
    }
    out.push(...kept);
  }
  return out;
}
