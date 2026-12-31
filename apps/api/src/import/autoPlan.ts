import { createHash, randomUUID } from 'node:crypto';
import {
  AutoMatcher,
  CLEARLY_DIFFERENT,
  SectionLearner,
  classifyProduct,
  cleanProductName,
  fixShopSpelling,
  importKey,
  isJunkPrice,
  junkPriceReason,
  isPlainWord,
  nameSizes,
  productCategoryLabel,
  storeNameToUzbek,
  type BrandEntry,
  type CompiledDictionary,
  type ImportPlanDto,
  type ProductCategoryId,
} from '@arzonbor/shared';

/**
 * The new rows of a raw store file, settled without a person:
 *  - the name is cleaned (script, spelling, units) and written in Uzbek;
 *  - the section comes from the word rules and from what the catalogue already
 *    knows; when neither is sure the product waits in "Aniqlanmagan";
 *  - same brand, size and about the same price → that product's card; only the
 *    flavour differs → its own product on the same card;
 *  - one name but a clearly different price, or likely the same product with
 *    a word apart (produce's grade or origin, an unbranded pair) → held for a person;
 *  - a price or a name that can't be right → not added, listed.
 */

export interface AutoRow {
  code: string | null;
  name: string;
  price: number;
  byWeight: boolean;
}

export interface CatalogueRow {
  id: string;
  name: string;
  nameOriginal: string | null;
  nameLatin: string | null;
  nameCyrillic: string | null;
  nameRu: string | null;
  category: string;
  familyId: string | null;
  variantLabel: string | null;
  prices: Array<{ amount: number; storeId: string }>;
  /** Product.unit: "kg" = sold by the kilo. Left out when not known. */
  unit?: string | null;
}

export interface FamilyPlan {
  id: string;
  name: string;
  /** A product already in the app that gets the card too (it had none). */
  anchor?: { productId: string; label: string | null };
}

export interface AutoNewProduct {
  id: string;
  name: string;
  original: string;
  category: ProductCategoryId;
  byWeight: boolean;
  amount: number;
  code: string | null;
  familyId: string | null;
  label: string | null;
}

export interface AutoResult {
  links: Array<{ productId: string; amount: number; code: string | null }>;
  created: AutoNewProduct[];
  families: FamilyPlan[];
}

/** Prices no till means (placeholders, typos): see isJunkPrice in packages/shared/src/junkPrice.ts. */
const badPrice = isJunkPrice;
/** Nothing to read: digits and signs only, or one or two letters. */
const unreadable = (name: string) => (name.match(/\p{L}/gu) ?? []).length < 3;

const words = (s: string) => s.split(/(?:[\s()"]|,(?!\d))+/).filter(Boolean);
const bare = (w: string) => importKey(w);
const isSize = (w: string) => /^[\d.,%x*+-]+$/i.test(w) || /^(g|kg|l|ml|dona|ta|gr|sm)$/i.test(w);

/** The words of `name` the other name doesn't have: what a shopper picks between. */
export function flavourLabel(name: string, other: string): string | null {
  const have = new Set(words(other).map(bare));
  const out = words(name).filter((w) => !isSize(w) && bare(w).length > 1 && !have.has(bare(w)) && nameSizes(bare(w)).length === 0);
  // "Shokolad malina bilan" → "Malina"
  while (out.length && isPlainWord(out[0])) out.shift();
  while (out.length && isPlainWord(out[out.length - 1])) out.pop();
  if (!out.length) return null;
  const label = out.slice(0, 4).join(' ');
  return label[0].toUpperCase() + label.slice(1);
}
/** The card's title: what both names share. */
export function cardTitle(name: string, other: string): string {
  const have = new Set(words(other).map(bare));
  const all = words(name).filter((w) => isSize(w) || have.has(bare(w)));
  // no "va" or "bilan" left hanging
  const shared = all.filter((w) => !/^(va|bilan)$/i.test(w));
  return shared.filter((w) => !isSize(w)).length >= 2 ? shared.join(' ') : other;
}

const cardId = (productId: string) => `fam_${createHash('md5').update(`auto|${productId}`).digest('hex')}`;

export function planNewRows(
  dto: ImportPlanDto,
  rows: AutoRow[],
  catalogue: CatalogueRow[],
  opts: {
    storeId: string;
    brands: BrandEntry[];
    dict: CompiledDictionary;
    choices: Record<string, 'same' | 'new'>;
    /** Products this store already has a price for. */
    ownProducts: Set<string>;
    joined: Set<string>;
    seenNames: Set<string>;
    barcodeOf: (productId: string) => string | undefined;
  },
): AutoResult {
  const matcher = new AutoMatcher(
    catalogue.map((c) => ({ id: c.id, name: c.name, names: [c.nameOriginal, c.nameLatin, c.nameCyrillic, c.nameRu], prices: c.prices.map((p) => p.amount), byWeight: c.unit === 'kg', category: c.category })),
  );
  const learner = new SectionLearner(
    catalogue.map((c) => ({ names: [c.name, c.nameOriginal, c.nameLatin, c.nameRu], section: c.category as ProductCategoryId })),
  );
  const byId = new Map(catalogue.map((c) => [c.id, c]));
  const newById = new Map<string, AutoNewProduct>();
  const families = new Map<string, FamilyPlan>();
  const cardOf = new Map<string, string>();
  /** A card → its plain product (no flavour label, shown as "Oddiy"). */
  const isPlainLabel = (label: string | null | undefined) => !label || label.split(/\s+/).every(isPlainWord);
  const plainOf = new Map<string, string>();
  for (const c of catalogue) if (c.familyId && isPlainLabel(c.variantLabel) && !plainOf.has(c.familyId)) plainOf.set(c.familyId, c.id);
  const res: AutoResult = { links: [], created: [], families: [] };
  dto.held ??= [];

  const shownName = (id: string) => newById.get(id)?.name ?? byId.get(id)?.nameLatin ?? byId.get(id)?.name ?? '';
  const otherPrice = (id: string) => newById.get(id)?.amount ?? byId.get(id)?.prices.find((p) => p.storeId !== opts.storeId)?.amount;

  /** The card a flavour goes to; opens one when the product had none. */
  const joinCard = (targetId: string, name: string): { familyId: string; label: string | null } => {
    const target = shownName(targetId);
    const label = flavourLabel(name, target);
    const existing = newById.get(targetId)?.familyId ?? byId.get(targetId)?.familyId ?? cardOf.get(targetId);
    if (existing) return { familyId: existing, label };
    const id = cardId(targetId);
    const targetLabel = flavourLabel(target, name);
    const card: FamilyPlan = { id, name: cardTitle(name, target) };
    const own = newById.get(targetId);
    if (own) {
      own.familyId = id;
      own.label = targetLabel;
    } else card.anchor = { productId: targetId, label: targetLabel };
    if (isPlainLabel(targetLabel)) plainOf.set(id, targetId);
    families.set(id, card);
    cardOf.set(targetId, id);
    return { familyId: id, label };
  };

  for (const row of rows) {
    const { code, name, price, byWeight } = row;
    if (badPrice(price) || unreadable(name)) {
      dto.held.push({ code, name, price, label: badPrice(price) ? junkPriceReason(price)! : "nomini o'qib bo'lmaydi" });
      continue;
    }
    const clean = cleanProductName(fixShopSpelling(name), opts.brands);
    const app = storeNameToUzbek(name, opts.brands, opts.dict);
    const nameKey = clean.toLowerCase();
    if (opts.seenNames.has(nameKey)) {
      dto.skipped += 1;
      continue;
    }
    opts.seenNames.add(nameKey);

    const cls = classifyProduct(clean, byWeight);
    const section = learner.decide(name, cls);
    const label = section ? productCategoryLabel(section) : undefined;

    let match = matcher.find([clean, name, app], price, byWeight, undefined, section);
    // a plain name ("Coca-Cola 0,5 L") matched as another flavour of a card that already has its
    // plain product: that product or nothing, never a second plain one on the card — a person decides
    if (match?.kind === 'flavour') {
      const fam = newById.get(match.productId)?.familyId ?? byId.get(match.productId)?.familyId ?? cardOf.get(match.productId);
      const plain = fam ? plainOf.get(fam) : undefined;
      if (plain && plain !== match.productId && !flavourLabel(app, shownName(match.productId))) {
        const theirs = newById.has(plain) ? [newById.get(plain)!.amount] : (byId.get(plain)?.prices ?? []).map((x) => x.amount);
        const gap = theirs.length ? Math.min(...theirs.map((x) => Math.max(x / price, price / x))) : 1;
        match = { productId: plain, kind: gap >= CLEARLY_DIFFERENT ? 'price' : 'review', gap };
      } else if (plain === match.productId && !flavourLabel(app, shownName(plain))) {
        match = { ...match, kind: 'review' };
      }
    }
    // one name but a clearly different price, or likely one product with a word apart: a person decides
    if (match?.kind === 'price' || match?.kind === 'review') {
      const choice = code ? opts.choices[code] : undefined;
      if (choice === 'same') match = { ...match, kind: 'same' };
      else if (choice === 'new') match = null;
      else {
        dto.review.push({
          code,
          name,
          price,
          label,
          productId: byId.has(match.productId) ? match.productId : undefined,
          productName: shownName(match.productId),
          otherPrice: otherPrice(match.productId),
          why: match.kind === 'price' ? 'price' : 'words',
          ...(match.diff?.length ? { diff: match.diff } : {}),
        });
        continue;
      }
    }
    if (match?.kind === 'same') {
      const id = match.productId;
      if (newById.has(id) || opts.ownProducts.has(id) || opts.joined.has(id)) {
        // the store lists one product twice, in other words
        dto.skipped += 1;
        continue;
      }
      opts.joined.add(id);
      dto.linked.push({ code, name, price, label, productId: id, productName: shownName(id), otherPrice: otherPrice(id), via: 'name', barcode: opts.barcodeOf(id) });
      res.links.push({ productId: id, amount: price, code });
      continue;
    }

    const card = match?.kind === 'flavour' ? joinCard(match.productId, app) : null;
    const product: AutoNewProduct = {
      id: `p_${randomUUID().replace(/-/g, '').slice(0, 20)}`,
      name: app,
      original: name,
      category: section ?? 'ANIQLANMAGAN',
      byWeight,
      amount: price,
      code,
      familyId: card?.familyId ?? null,
      label: card?.label ?? null,
    };
    newById.set(product.id, product);
    res.created.push(product);
    if (product.familyId && isPlainLabel(product.label) && !plainOf.has(product.familyId)) plainOf.set(product.familyId, product.id);
    matcher.add({ id: product.id, name: clean, names: [app, name], prices: [price], byWeight, category: product.category });
    const line = { code, name, price, label, appName: app, flavourOf: match ? shownName(match.productId) : undefined, via: 'name' as const };
    dto.created.push(line);
    if (!section) dto.unknown.push(line);
  }
  res.families = [...families.values()];
  return res;
}
