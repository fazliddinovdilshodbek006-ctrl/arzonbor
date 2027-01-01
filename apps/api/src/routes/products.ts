import type { FastifyInstance } from 'fastify';
import { Prisma, type Price, type Product } from '@prisma/client';
import { JUNK_PRICE_MAX, JUNK_PRICE_MIN, PLACEHOLDER_PRICES, PRODUCT_CATEGORIES, REAL_PRICE_FILTER, isJunkPrice, priceSteps, type ProductCategoryId, type ProductPriceHistoryDto } from '@arzonbor/shared';
import { correctToken, guessProductCategory, pickAlternatives, queryForms, rankByFlavour, rankByType, scoreSearchMatch, searchTokens, shouldHidePrefixOnlyMatches, shownPriceChange } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { isAdminRequest, requireAdmin } from '../auth/middleware.js';
import { translateProductName } from '../ai/translateProductName.js';
import { homeProductIds, recordInterest, type InterestSource } from '../popular.js';
import { computeNameFields, loadNameContext, rebuildAllNames, refreshOutdatedNames } from '../names/pipeline.js';

/** Shapes a product (with its prices loaded) for the apps. Only in-stock prices count. */
function toProductDto(product: Product & { prices: Price[] }) {
  // A placeholder price (999 999, 86 so'm...) already in the database is never shown.
  const prices = product.prices.filter((p) => !isJunkPrice(p.amount));
  // Cheapest first; among stores tied at that price, the one whose price
  // changed most recently first, so the corner mark shows that change.
  const inStock = prices
    .filter((p) => p.inStock)
    .sort((a, b) => a.amount - b.amount || (b.changedAt?.getTime() ?? 0) - (a.changedAt?.getTime() ?? 0));
  return {
    id: product.id,
    name: product.name,
    nameLatin: product.nameLatin,
    nameCyrillic: product.nameCyrillic,
    nameRu: product.nameRu,
    nameEn: product.nameEn,
    unit: product.unit,
    imageUrl: product.imageUrl,
    isApproximate: product.isApproximate,
    category: product.category,
    isFeatured: product.isFeatured,
    fromPrice: inStock[0]?.amount ?? null,
    currency: inStock[0]?.currency ?? 'UZS',
    storeCount: inStock.length,
    // every store that lists it (in stock or not), for the Mini App's store filter
    storeIds: prices.map((p) => p.storeId),
    inStock: inStock.length > 0,
    // "Arzonladi" / "Qimmatladi": the latest change of the cheapest in-stock price
    priceChange: inStock[0] ? shownPriceChange(inStock[0]) : null,
    familyId: product.familyId,
    variantLabel: product.variantLabel,
    variantCount: 1,
  };
}

const PRICE_STORE = { store: { select: { name: true, pricesCheckedAt: true } } } as const;

/** SQL condition: the price row `alias` holds a real price, not a placeholder (see isJunkPrice). */
const realPriceSql = (alias: 'pr' | 'pr2' | 'p2') =>
  Prisma.sql`(${Prisma.raw(`${alias}."amount"`)} BETWEEN ${JUNK_PRICE_MIN} AND ${JUNK_PRICE_MAX} AND ${Prisma.raw(`${alias}."amount"`)} <> ALL(${[...PLACEHOLDER_PRICES]}::int[]))`;

/** One product's prices for the store list on its card, cheapest first. */
function toPriceList(rows: Array<Price & { store: { name: string; pricesCheckedAt: Date | null } | null }>) {
  return rows
    .filter((row) => !isJunkPrice(row.amount))
    .map((row) => ({
      storeId: row.storeId,
      storeName: row.store?.name ?? 'Noma’lum do’kon',
      amount: row.amount,
      currency: row.currency,
      inStock: row.inStock,
      // How fresh the price is: its own change, or the store's last full check if newer.
      updatedAt: new Date(Math.max(row.updatedAt.getTime(), row.store?.pricesCheckedAt?.getTime() ?? 0)).toISOString(),
      priceChange: shownPriceChange(row),
    }))
    .sort((a, b) => a.amount - b.amount);
}

type LoadedProduct = Product & { prices: Price[] };

/**
 * Lists show one card per flavour family (David, 25 Dec 2026): the first
 * member in the list's order stands for the family, with the family's name,
 * its cheapest in-stock price over all flavours, and every store that has
 * any flavour. Products without a family pass through unchanged.
 */
async function collapseFamilies(list: LoadedProduct[]) {
  const familyIds = [...new Set(list.map((p) => p.familyId).filter((id): id is string => !!id))];
  if (familyIds.length === 0) return list.map(toProductDto);
  const [families, members] = await Promise.all([
    prisma.productFamily.findMany({ where: { id: { in: familyIds } } }),
    prisma.product.findMany({ where: { familyId: { in: familyIds } }, include: { prices: true } }),
  ]);
  const familyById = new Map(families.map((f) => [f.id, f]));
  const membersOf = new Map<string, LoadedProduct[]>();
  for (const m of members) membersOf.set(m.familyId!, [...(membersOf.get(m.familyId!) ?? []), { ...m, prices: m.prices.filter((pr) => !isJunkPrice(pr.amount)) }]);
  const seen = new Set<string>();
  const out: ReturnType<typeof toProductDto>[] = [];
  for (const p of list) {
    if (!p.familyId) {
      out.push(toProductDto(p));
      continue;
    }
    if (seen.has(p.familyId)) continue;
    seen.add(p.familyId);
    const family = familyById.get(p.familyId);
    const group = membersOf.get(p.familyId) ?? [p];
    if (!family || group.length < 2) {
      out.push(toProductDto(p));
      continue;
    }
    const base = toProductDto({ ...p, prices: group.flatMap((m) => m.prices) });
    const inStockStores = new Set(group.flatMap((m) => m.prices.filter((pr) => pr.inStock).map((pr) => pr.storeId)));
    out.push({
      ...base,
      name: family.name,
      nameLatin: family.name,
      nameCyrillic: family.nameCyrillic,
      nameRu: null,
      nameEn: null,
      imageUrl: p.imageUrl ?? group.find((m) => m.imageUrl)?.imageUrl ?? null,
      storeCount: inStockStores.size,
      storeIds: [...new Set(group.flatMap((m) => m.prices.map((pr) => pr.storeId)))],
      variantLabel: null,
      // two stores' rows of the same flavour count once
      variantCount: new Set(group.map((m) => (m.variantLabel ?? '').toLowerCase())).size,
    });
  }
  return out;
}

/**
 * Every word in the catalogue's search keys with how many products use it,
 * for correcting typos. Rebuilt every 10 minutes (or after names change).
 */
let vocabulary: { words: Map<string, number>; at: number } | null = null;
async function getVocabulary(): Promise<Map<string, number>> {
  if (vocabulary && Date.now() - vocabulary.at < 10 * 60_000) return vocabulary.words;
  const rows = await prisma.product.findMany({ select: { searchKey: true } });
  const words = new Map<string, number>();
  for (const r of rows) {
    for (const w of new Set(r.searchKey.split(/[ |]+/))) {
      if (w.length >= 3 && !/^\d/.test(w)) words.set(w, (words.get(w) ?? 0) + 1);
    }
  }
  vocabulary = { words, at: Date.now() };
  return words;
}
export const forgetVocabulary = () => {
  vocabulary = null;
};

/** Products matching every word, best first (see scoreSearchMatch). */
async function findProducts(tokens: string[], skip = 0, take = SEARCH_PAGE, categories: string[] = []) {
  // Searching inside one or more departments (typed in a category): filter here,
  // not on the phone, so a page isn't eaten by products from other departments.
  const inCategories = categories.length ? { category: { in: categories as ProductCategoryId[] } } : {};
  // A word typed with "-li" ("sarimsoqli") also finds its stem ("Lay's sarimsoq").
  const stemTokens = tokens.map((t) => queryForms(t).at(-1)!);
  // Candidates: products where every typed word starts some word.
  const candidates = await prisma.product.findMany({
    where: {
      ...inCategories,
      AND: tokens.map((t) => ({
        OR: queryForms(t).flatMap((f) => [{ searchKey: { startsWith: f } }, { searchKey: { contains: ` ${f}` } }]),
      })),
    },
    include: { prices: true, family: { select: { name: true } } },
    take: 1500,
  });
  let scored = candidates
    .map((p) => ({ p, score: scoreSearchMatch(p.searchKey, tokens) ?? scoreSearchMatch(p.searchKey, stemTokens) }))
    .filter((x): x is { p: (typeof candidates)[number]; score: NonNullable<ReturnType<typeof scoreSearchMatch>> } => x.score !== null);

  // For short words, if the typed word exists as a real word ("un" → flour),
  // show only those — not every word that merely starts with it ("unitaz").
  // Longer words ("shok") are likely still being typed, so prefixes stay
  // (ranked below whole-word matches).
  if (shouldHidePrefixOnlyMatches(tokens) && scored.some((x) => x.score.tier >= 2)) {
    scored = scored.filter((x) => x.score.tier >= 2);
  }

  // Letters in the middle of a word ("un" inside "kukun") only as a last
  // resort, and never for short words where that's almost always noise.
  if (scored.length === 0 && tokens.every((t) => t.length >= 4)) {
    const anywhere = await prisma.product.findMany({
      where: { ...inCategories, AND: tokens.map((t) => ({ searchKey: { contains: t } })) },
      include: { prices: true, family: { select: { name: true } } },
      take: 60,
    });
    scored = anywhere.map((p) => ({ p, score: { tier: 1 as const, inName: false } }));
  }

  // A word that is only the product's flavour doesn't make it a match:
  // "kartoshka" lists potatoes, not Lay's potato chips; "sarimsoq" lists
  // garlic, not garlic croutons. "Lays sarimsoqli" still finds Lay's.
  const flavourOf = new Map(
    scored.map(({ p }) => [p, { ...p, familyName: p.family?.name ?? null, storeCount: p.prices.filter((pr) => pr.inStock && !isJunkPrice(pr.amount)).length }] as const),
  );
  const fitBySource = rankByFlavour([...flavourOf.values()], tokens);
  const fit = (p: (typeof scored)[number]['p']) => fitBySource.get(flavourOf.get(p)!) ?? 2;
  if (scored.some((x) => fit(x.p) > 0)) scored = scored.filter((x) => fit(x.p) > 0);

  // The searched thing itself first (milk for "sut"), then products that
  // only mention it (biscuits "sut ta'mli", smetana "Sadaf sut").
  const typeRank = rankByType(scored.map((x) => x.p), stemTokens);

  // A product whose own name is exactly what was typed ("Piyoz" for "piyoz",
  // pack size aside) comes before longer names that only contain it
  // ("Qizil piyoz", "Piyoz ispan").
  const wanted = [tokens.join(' '), stemTokens.join(' ')];
  const exactName = (key: string) =>
    key
      .split(' | ')
      .slice(0, 3)
      .some((seg) => wanted.includes(seg.split(' ').filter((w) => w && !/^\d/.test(w) && !/^(kg|g|gr|l|ml|dona|sht)$/.test(w)).join(' ')));

  const ranked = scored
    .map(({ p, score }) => ({ p, dto: toProductDto(p), score, fit: fit(p), exact: exactName(p.searchKey), type: typeRank.get(p) ?? 1 }))
    // the product itself before another section's product that only opens
    // with the word, then main match, then closer match, then found in the product's own name,
    // then in stock, then sold in more stores (more to compare, and what most
    // shoppers mean), then cheaper. A–Z of the store's raw name (mixed Latin and
    // Cyrillic, so not a useful order for shoppers) only breaks the last ties.
    .sort(
      (a, b) =>
        b.fit - a.fit ||
        Number(b.exact) - Number(a.exact) ||
        // two exact names (loose "Piyoz" and "Piyoz 5 kg"): the one sold in more stores
        (a.exact && b.exact ? b.dto.storeCount - a.dto.storeCount : 0) ||
        b.type - a.type ||
        b.score.tier - a.score.tier ||
        Number(b.score.inName) - Number(a.score.inName) ||
        Number(b.dto.inStock) - Number(a.dto.inStock) ||
        b.dto.storeCount - a.dto.storeCount ||
        (a.dto.fromPrice ?? Infinity) - (b.dto.fromPrice ?? Infinity) ||
        a.dto.name.localeCompare(b.dto.name),
    );
  // One card per flavour family: its best-ranked flavour holds the place.
  const seenFamilies = new Set<string>();
  const unique = ranked.filter((x) => {
    if (!x.p.familyId) return true;
    if (seenFamilies.has(x.p.familyId)) return false;
    seenFamilies.add(x.p.familyId);
    return true;
  });
  return collapseFamilies(unique.slice(skip, skip + take).map((x) => x.p));
}

/** Results per page for a typed search; the Mini App asks for the next page with ?skip=. */
const SEARCH_PAGE = 60;

interface CategoryPageQuery {
  category?: string;
  take?: string;
  skip?: string;
  storeIds?: string;
  minPrice?: string;
  maxPrice?: string;
}

/**
 * One page of one or more categories: in stock first, then the products
 * sold in the most stores (recent shopper interest lifts a product up),
 * filtered by price range and by stores. Only the ids of the page are worked out in SQL; then just those
 * products are loaded.
 */
async function categoryPage(q: CategoryPageQuery) {
  const categories = (q.category ?? '').split(',').filter((c) => CATEGORY_IDS.has(c));
  const take = Math.min(100, Math.max(1, Number(q.take) || 40));
  const skip = Math.max(0, Number(q.skip) || 0);
  const storeIds = (q.storeIds ?? '').split(',').filter(Boolean).slice(0, 50);
  const num = (v?: string) => (v != null && v !== '' && Number.isFinite(Number(v)) ? Math.round(Number(v)) : null);
  const minPrice = num(q.minPrice);
  const maxPrice = num(q.maxPrice);

  const rows = await prisma.$queryRaw<Array<{ id: string; total: bigint }>>`
    WITH m AS (
      -- every product of the categories, with its cheapest in-stock price
      SELECT p."id", coalesce(p."familyId", p."id") AS k, (p."imageUrl" IS NOT NULL) AS ph,
             min(pr."amount") FILTER (WHERE pr."inStock") AS mp
        FROM "Product" p
        LEFT JOIN "Price" pr ON pr."productId" = p."id" AND ${realPriceSql('pr')}
       WHERE p."category"::text = ANY(${categories}::text[])
         AND (cardinality(${storeIds}::text[]) = 0 OR EXISTS (
               SELECT 1 FROM "Price" s WHERE s."productId" = p."id" AND s."storeId" = ANY(${storeIds}::text[])))
       GROUP BY p."id"
    ), f AS (
      -- per card (flavour family or lone product): lowest price over all its
      -- flavours and how many stores have it in stock
      SELECT coalesce(p2."familyId", p2."id") AS k,
             min(pr2."amount") FILTER (WHERE pr2."inStock") AS mp,
             count(DISTINCT pr2."storeId") FILTER (WHERE pr2."inStock") AS n
        FROM "Product" p2
        JOIN "Price" pr2 ON pr2."productId" = p2."id" AND ${realPriceSql('pr2')}
       WHERE coalesce(p2."familyId", p2."id") IN (SELECT k FROM m)
       GROUP BY 1
    ), i AS (
      -- recent interest (search, cart, open), newer days count more
      SELECT coalesce(p3."familyId", p3."id") AS k,
             SUM(it."points" / (1 + (CURRENT_DATE - it."day") / 7.0))::float AS sc
        FROM "ProductInterest" it
        JOIN "Product" p3 ON p3."id" = it."productId"
       WHERE it."day" > CURRENT_DATE - 14
         AND p3."category"::text = ANY(${categories}::text[])
       GROUP BY 1
    )
    SELECT x.id, count(*) OVER () AS total
      FROM (
        SELECT (array_agg(m."id" ORDER BY (m.mp IS NULL), m.ph DESC, m.mp, m."id"))[1] AS id,
               coalesce(min(f.mp), min(m.mp)) AS mp,
               coalesce(max(f.n), 0) AS n,
               coalesce(max(i.sc), 0) AS sc,
               bool_or(m.ph) AS ph
          FROM m
          LEFT JOIN f ON f.k = m.k
          LEFT JOIN i ON i.k = m.k
         GROUP BY m.k
      ) x
     WHERE (${minPrice}::int IS NULL OR x.mp >= ${minPrice}::int)
       AND (${maxPrice}::int IS NULL OR x.mp <= ${maxPrice}::int)
     -- in stock first; then products sold in the most stores, with shoppers'
     -- recent interest lifting a product up (5 points ≈ one more store, at
     -- most 9); photo first among equals, then the cheaper
     ORDER BY (x.mp IS NULL), (x.n + least(x.sc / 5.0, 9)) DESC, x.ph DESC, x.mp, x.id
     LIMIT ${take} OFFSET ${skip}`;
  const total = rows.length > 0 ? Number(rows[0].total) : skip > 0 ? null : 0;
  const ids = rows.map((r) => r.id);
  const products = ids.length
    ? await prisma.product.findMany({ where: { id: { in: ids } }, include: { prices: true } })
    : [];
  const byId = new Map(products.map((p) => [p.id, p]));
  return {
    items: await collapseFamilies(ids.flatMap((id) => (byId.has(id) ? [byId.get(id)!] : []))),
    // null only when asking past the end: the list has no more pages
    total: total ?? skip,
  };
}

/**
 * The names of every product in a category, for "similar products". Kept in
 * memory for 5 minutes: building it means reading the whole category.
 */
const ALT_POOL_MS = 5 * 60_000;
const altPools = new Map<string, { at: number; pool: Promise<AlternativeRow[]> }>();
type AlternativeRow = { id: string; name: string; nameRu: string | null; nameEn: string | null; searchExtra: string; isApproximate: boolean };
function alternativePool(category: ProductCategoryId): Promise<AlternativeRow[]> {
  const hit = altPools.get(category);
  if (hit && Date.now() - hit.at < ALT_POOL_MS) return hit.pool;
  const pool = prisma.product.findMany({
    where: { category },
    select: { id: true, name: true, nameRu: true, nameEn: true, searchExtra: true, isApproximate: true },
  });
  altPools.set(category, { at: Date.now(), pool });
  pool.catch(() => altPools.delete(category));
  return pool;
}

const REVIEW_SELECT = {
  id: true, name: true, nameOriginal: true, nameLatin: true, nameCyrillic: true, nameLanguage: true,
  reviewReasons: true, imageUrl: true, category: true, nameLocked: true, nameRu: true, brand: true,
  translationIssues: true,
} as const;

const CATEGORY_IDS = new Set<string>(PRODUCT_CATEGORIES.map((c) => c.id));

export async function registerProductRoutes(app: FastifyInstance) {
  // ?featured=1 → Home screen picks; ?category=X → one category;
  // ?ids=a,b → refresh specific products (cart). No params → everything,
  // which is the whole price database in one response, so admin only.
  app.get<{ Querystring: CategoryPageQuery & { featured?: string; ids?: string; limit?: string; drops?: string } }>(
    '/products',
    async (req, reply) => {
      const { featured, category, ids, limit } = req.query;
      // Home "Arzonlashganlar" row: products whose lowest price went down in
      // the last 14 days (a store's latest change was a drop, and that store
      // is now the cheapest), biggest drop first.
      if (req.query.drops) {
        const rows = await prisma.$queryRaw<Array<{ productId: string }>>`
          SELECT pr."productId"
            FROM "Price" pr
           WHERE pr."inStock"
             AND ${realPriceSql('pr')}
             AND pr."prevAmount" > pr."amount"
             AND pr."changedAt" > now() - interval '14 days'
             AND pr."amount" = (SELECT min(p2."amount") FROM "Price" p2 WHERE p2."productId" = pr."productId" AND p2."inStock" AND ${realPriceSql('p2')})
           GROUP BY pr."productId"
           ORDER BY max((pr."prevAmount" - pr."amount")::float / pr."prevAmount") DESC
           LIMIT 20`;
        const order = rows.map((r) => r.productId);
        if (order.length === 0) return [];
        const found = await prisma.product.findMany({ where: { id: { in: order } }, include: { prices: true } });
        const byId = new Map(found.map((p) => [p.id, p]));
        return (await collapseFamilies(order.flatMap((id) => (byId.has(id) ? [byId.get(id)!] : [])))).filter((p) => p.priceChange?.direction === 'down');
      }
      if (!featured && !category && !ids && !isAdminRequest(req)) {
        return reply.code(400).send({ error: 'featured, category or ids is required' });
      }
      if (category && !category.split(',').every((c) => CATEGORY_IDS.has(c))) {
        return reply.code(400).send({ error: 'Unknown category' });
      }
      if (category?.includes(',') && !req.query.take) {
        return reply.code(400).send({ error: 'Several categories need take' });
      }
      // Home row: most looked-for products first, then the owner's picks.
      if (featured && !category && !ids) {
        const order = await homeProductIds();
        const rows = await prisma.product.findMany({ where: { id: { in: order } }, include: { prices: true } });
        const byId = new Map(rows.map((p) => [p.id, p]));
        return collapseFamilies(order.flatMap((id) => (byId.has(id) ? [byId.get(id)!] : [])));
      }
      // Mini App category browsing, one page at a time (?take=&skip=), cheapest
      // in-stock first, with the shopper's price and store filters applied
      // here instead of on the phone. Answers { items, total }.
      if (category && !featured && !ids && req.query.take) {
        return categoryPage(req.query);
      }
      // Cart refresh: a product that was merged into another card since the
      // shopper saved it comes back as that card, marked with the old id, so a
      // saved cart (guest carts live only on the phone) keeps the item.
      if (ids && !featured && !category) {
        const wanted = ids.split(',').filter(Boolean).slice(0, 200);
        const found = await prisma.product.findMany({ where: { id: { in: wanted } }, include: { prices: true } });
        const have = new Set(found.map((p) => p.id));
        const replaces = new Map<string, string[]>();
        // id still to look up -> the ids the shopper saved that led to it
        let pending = new Map<string, string[]>(wanted.filter((id) => !have.has(id)).map((id) => [id, [id]] as [string, string[]]));
        for (let hop = 0; hop < 5 && pending.size > 0; hop += 1) {
          const merges = await prisma.productMerge.findMany({
            where: { fromId: { in: [...pending.keys()] } },
            select: { fromId: true, intoId: true },
            orderBy: { createdAt: 'desc' },
          });
          const moved = new Map<string, string[]>();
          const seen = new Set<string>();
          for (const m of merges) {
            if (seen.has(m.fromId)) continue; // newest merge of a card wins
            seen.add(m.fromId);
            moved.set(m.intoId, [...(moved.get(m.intoId) ?? []), ...pending.get(m.fromId)!]);
          }
          if (moved.size === 0) break;
          const targets = await prisma.product.findMany({ where: { id: { in: [...moved.keys()] } }, include: { prices: true } });
          for (const t of targets) {
            if (!have.has(t.id)) {
              found.push(t);
              have.add(t.id);
            }
            replaces.set(t.id, [...(replaces.get(t.id) ?? []), ...moved.get(t.id)!]);
            moved.delete(t.id);
          }
          // A card that was merged again later: follow the chain one more step.
          pending = moved;
        }
        return found.map((p) => (replaces.has(p.id) ? { ...toProductDto(p), replacesIds: replaces.get(p.id) } : toProductDto(p)));
      }
      const products = await prisma.product.findMany({
        where: {
          ...(featured ? { isFeatured: true } : {}),
          ...(category ? { category: category as ProductCategoryId } : {}),
          ...(ids ? { id: { in: ids.split(',').filter(Boolean).slice(0, 200) } } : {}),
        },
        include: { prices: true },
        orderBy: featured || category ? { name: 'asc' } : { createdAt: 'desc' },
        ...(limit ? { take: Math.min(Number(limit) || 50, 500) } : {}),
      });
      const list = products.map(toProductDto);
      // In-stock first, so browsing a category doesn't open on empty shelves.
      return featured || category ? list.sort((a, b) => Number(b.inStock) - Number(a.inStock)) : list;
    },
  );

  // Admin Katalog / Narxlar: one page at a time, so the back-office stays fast
  // however many stores and products there are.
  app.get<{
    Querystring: { q?: string; category?: string; storeId?: string; missing?: string; skip?: string; take?: string };
  }>('/products/admin-list', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { q, category, storeId, missing } = req.query;
    if (category && !CATEGORY_IDS.has(category)) {
      return reply.code(400).send({ error: 'Unknown category' });
    }
    const tokens = searchTokens(q ?? '');
    const where = {
      ...(category ? { category: category as ProductCategoryId } : {}),
      ...(storeId ? { prices: { some: { storeId } } } : {}),
      ...(missing ? { OR: [{ nameRu: null }, { nameEn: null }] } : {}),
      ...(tokens.length ? { AND: tokens.map((t) => ({ searchKey: { contains: t } })) } : {}),
    };
    const [total, missingTranslations, products] = await Promise.all([
      prisma.product.count({ where }),
      prisma.product.count({ where: { OR: [{ nameRu: null }, { nameEn: null }] } }),
      prisma.product.findMany({
        where,
        include: { prices: true },
        orderBy: { name: 'asc' },
        skip: Math.max(0, Number(req.query.skip) || 0),
        take: Math.min(200, Math.max(1, Number(req.query.take) || 50)),
      }),
    ]);
    return {
      total,
      missingTranslations,
      items: products.map((p) => ({
        ...toProductDto(p),
        prices: p.prices.map((pr) => ({ storeId: pr.storeId, amount: pr.amount, inStock: pr.inStock })),
      })),
    };
  });

  app.get('/products/category-counts', async () => {
    const rows = await prisma.product.groupBy({ by: ['category'], _count: { _all: true } });
    return Object.fromEntries(rows.map((r) => [r.category, r._count._all]));
  });

  app.get<{ Querystring: { q?: string; skip?: string; take?: string; category?: string } }>('/products/search', async (req) => {
    const tokens = searchTokens(req.query.q ?? '');
    if (tokens.length === 0) return [];
    const skip = Math.max(0, Math.min(1440, Number(req.query.skip) || 0));
    const take = Math.max(1, Math.min(100, Number(req.query.take) || SEARCH_PAGE));
    const categories = (req.query.category ?? '').split(',').filter((c) => CATEGORY_IDS.has(c));
    // New or outdated products get their Latin/Cyrillic names here (no-op when all are current).
    if ((await refreshOutdatedNames(5000)) > 0) forgetVocabulary();
    const results = await findProducts(tokens, skip, take, categories);
    if (results.length > 0 || skip > 0) return results;

    // Nothing found: forgive small typos ("guruh" → "guruch") in words that
    // don't start any word in the catalogue.
    const words = await getVocabulary();
    const corrected = tokens.map((t) => {
      for (const w of words.keys()) if (w.startsWith(t)) return t;
      return correctToken(t, words) ?? t;
    });
    if (corrected.every((t, i) => t === tokens[i])) return [];
    return findProducts(corrected, skip, take, categories);
  });

  // Products that could replace this one (same thing from another place,
  // or same type from another brand) — never just "same department".
  app.get<{ Params: { id: string } }>('/products/:id/alternatives', async (req, reply) => {
    const target = await prisma.product.findUnique({
      where: { id: req.params.id },
      select: { id: true, name: true, nameRu: true, nameEn: true, searchExtra: true, isApproximate: true, category: true },
    });
    if (!target) return reply.code(404).send({ error: 'Mahsulot topilmadi' });
    // Pick from names only, then load prices for just the picked ones.
    const pool = await alternativePool(target.category);
    const picked = pickAlternatives<AlternativeRow>(target, pool, 30).map((p) => p.id);
    if (picked.length === 0) return [];
    const rows = await prisma.product.findMany({ where: { id: { in: picked } }, include: { prices: true } });
    const byId = new Map(rows.map((p) => [p.id, p]));
    const self = await prisma.product.findUnique({ where: { id: target.id }, select: { familyId: true } });
    // Other flavours of the same product are listed as flavours, not as look-alikes.
    const others = picked.flatMap((id) => (byId.has(id) ? [byId.get(id)!] : [])).filter((p) => !self?.familyId || p.familyId !== self.familyId);
    return (await collapseFamilies(others)).sort((a, b) => Number(b.inStock) - Number(a.inStock));
  });

  // Every flavour of the product's family with its price in each store, in stock and cheapest first.
  // Empty when the product has no other flavours.
  app.get<{ Params: { id: string } }>('/products/:id/variants', async (req, reply) => {
    const product = await prisma.product.findUnique({ where: { id: req.params.id }, select: { familyId: true } });
    if (!product) return reply.code(404).send({ error: 'Mahsulot topilmadi' });
    if (!product.familyId) return [];
    const members = await prisma.product.findMany({ where: { familyId: product.familyId }, include: { prices: { include: PRICE_STORE } } });
    if (members.length < 2) return [];
    return members
      .map((m) => ({ ...toProductDto(m), prices: toPriceList(m.prices) }))
      .sort(
        (a, b) =>
          Number(b.inStock) - Number(a.inStock) ||
          (a.fromPrice ?? Infinity) - (b.fromPrice ?? Infinity) ||
          (a.variantLabel ?? '').localeCompare(b.variantLabel ?? ''),
      );
  });

  // A shopper opened this product (from search, the cart, Home...). Counts
  // toward the Home "Ommabop" row; nothing personal is stored.
  app.post<{ Params: { id: string }; Body: { source?: string } }>('/products/:id/interest', async (req, reply) => {
    const raw = req.body?.source;
    const source: InterestSource = raw === 'search' || raw === 'cart' ? raw : 'open';
    const auth = req.headers.authorization ?? '';
    // Behind Vercel req.ip is the proxy, so use the shopper's own address.
    const fwd = String(req.headers['x-forwarded-for'] ?? '').split(',')[0].trim();
    const who = auth ? auth.slice(-24) : fwd || req.ip;
    await recordInterest(req.params.id, source, who);
    reply.code(204);
  });

  app.get<{ Params: { id: string } }>('/products/:id/prices', async (req) =>
    // One database trip (it used to be three in a row).
    toPriceList(await prisma.price.findMany({ where: { productId: req.params.id, amount: REAL_PRICE_FILTER }, include: PRICE_STORE })),
  );

  // Each store's price over time, for the chart on the big product card.
  app.get<{ Params: { id: string } }>('/products/:id/price-history', async (req) => {
    const priceRows = await prisma.price.findMany({ where: { productId: req.params.id, amount: REAL_PRICE_FILTER } });
    if (priceRows.length === 0) return [];
    const [stores, history] = await Promise.all([
      prisma.store.findMany({ where: { id: { in: priceRows.map((p) => p.storeId) } }, select: { id: true, name: true } }),
      prisma.priceHistory.findMany({
        where: { productId: req.params.id },
        select: { storeId: true, amount: true, startedAt: true },
        orderBy: { startedAt: 'asc' },
      }),
    ]);
    const storeNameById = new Map(stores.map((s) => [s.id, s.name]));
    const historyByStore = new Map<string, Array<{ amount: number; startedAt: Date }>>();
    for (const h of history) {
      if (!historyByStore.has(h.storeId)) historyByStore.set(h.storeId, []);
      historyByStore.get(h.storeId)!.push(h);
    }
    const out: ProductPriceHistoryDto[] = priceRows.map((row) => ({
      storeId: row.storeId,
      storeName: storeNameById.get(row.storeId) ?? 'Noma’lum do’kon',
      inStock: row.inStock,
      steps: priceSteps(historyByStore.get(row.storeId) ?? [], { amount: row.amount, since: row.changedAt ?? row.updatedAt }),
    }));
    // In stock first, then the cheapest now.
    return out.sort(
      (a, b) => Number(b.inStock) - Number(a.inStock) || (a.steps.at(-1)?.amount ?? 0) - (b.steps.at(-1)?.amount ?? 0),
    );
  });

  app.post<{ Body: { name: string; unit: string; imageUrl?: string; isApproximate?: boolean; category?: ProductCategoryId } }>(
    '/products',
    async (req, reply) => {
      if (!(await requireAdmin(req, reply))) return;
      const { name, unit, imageUrl, isApproximate, category } = req.body;
      const translation = await translateProductName(name);
      const names = computeNameFields(
        {
          name,
          nameOriginal: name,
          nameRu: translation?.ru ?? null,
          nameEn: translation?.en ?? null,
          searchExtra: '',
          nameLatin: null,
          nameCyrillic: null,
          nameLocked: false,
          nameRuLocked: false,
          needsReview: false,
        },
        await loadNameContext(),
      );
      const product = await prisma.product.create({
        data: {
          name,
          unit,
          imageUrl,
          isApproximate: isApproximate ?? false,
          category: category ?? guessProductCategory(name),
          nameEn: translation?.en ?? null,
          ...names,
        },
      });
      forgetVocabulary();
      reply.code(201);
      return product;
    },
  );

  // nameLatin / nameCyrillic: a person's correction — locks the forms so
  // imports and rebuilds never overwrite them. approve: accept the forms as
  // they are (also locks them) and take the product off the review list.
  app.patch<{
    Params: { id: string };
    Body: {
      category?: ProductCategoryId;
      nameRu?: string | null;
      nameEn?: string | null;
      nameLatin?: string;
      nameCyrillic?: string;
      approve?: boolean;
    };
  }>('/products/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { category, nameRu, nameEn, nameLatin, nameCyrillic, approve } = req.body;
    if ([category, nameRu, nameEn, nameLatin, nameCyrillic, approve].every((v) => v === undefined)) {
      return reply.code(400).send({ error: 'Nothing to change' });
    }
    if ((nameLatin !== undefined && !nameLatin.trim()) || (nameCyrillic !== undefined && !nameCyrillic.trim())) {
      return reply.code(400).send({ error: "Nom bo'sh bo'lishi mumkin emas" });
    }
    const touchesNames = nameLatin !== undefined || nameCyrillic !== undefined || approve === true;
    const product = await prisma.product.update({
      where: { id: req.params.id },
      data: {
        ...(category !== undefined ? { category } : {}),
        // a Russian name typed by a person is kept; clearing it lets the dictionary fill it again
        ...(nameRu !== undefined ? { nameRu: nameRu?.trim() || null, nameRuLocked: !!nameRu?.trim() } : {}),
        ...(nameEn !== undefined ? { nameEn } : {}),
        ...(nameLatin !== undefined ? { nameLatin: nameLatin.trim() } : {}),
        ...(nameCyrillic !== undefined ? { nameCyrillic: nameCyrillic.trim() } : {}),
        ...(touchesNames ? { nameLocked: true, needsReview: false, reviewReasons: '' } : {}),
      },
    });
    if (touchesNames || nameRu !== undefined || nameEn !== undefined) {
      forgetVocabulary();
      const fields = computeNameFields(product, await loadNameContext());
      return prisma.product.update({
        where: { id: product.id },
        data: {
          searchKey: fields.searchKey,
          ...(product.nameRuLocked ? {} : { nameRu: fields.nameRu }),
          ...(product.nameLocked ? {} : { needsReview: fields.needsReview, reviewReasons: fields.reviewReasons }),
        },
      });
    }
    return product;
  });

  // ── Name review (admin) ──
  // Products whose Latin/Cyrillic names the rules weren't sure about.
  app.get<{ Querystring: { reason?: string; q?: string; skip?: string; take?: string } }>('/products/review', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    await refreshOutdatedNames(5000);
    const { reason, q } = req.query;
    const where = {
      needsReview: true,
      ...(reason ? { reviewReasons: { contains: reason } } : {}),
      ...(q ? { OR: [{ name: { contains: q, mode: 'insensitive' as const } }, { nameLatin: { contains: q, mode: 'insensitive' as const } }] } : {}),
    };
    const [total, items, counts] = await Promise.all([
      prisma.product.count({ where }),
      prisma.product.findMany({
        where,
        select: REVIEW_SELECT,
        orderBy: { name: 'asc' },
        skip: Math.max(0, Number(req.query.skip) || 0),
        take: Math.min(200, Math.max(1, Number(req.query.take) || 50)),
      }),
      prisma.$queryRaw<Array<{ reason: string; n: bigint }>>`
        SELECT unnest(string_to_array("reviewReasons", ',')) AS reason, count(*) AS n
        FROM "Product" WHERE "needsReview" GROUP BY 1`,
    ]);
    return { total, counts: Object.fromEntries(counts.map((c) => [c.reason, Number(c.n)])), items };
  });

  // Rebuilds Latin/Cyrillic names for every product (locked ones keep the person's version).
  app.post('/products/rebuild-names', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const updated = await rebuildAllNames();
    forgetVocabulary();
    return { updated };
  });

  // ── Exceptions dictionary (admin) ──
  app.get('/name-exceptions', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    return prisma.nameException.findMany({ orderBy: { latin: 'asc' } });
  });

  app.post<{ Body: { latin: string; cyrillic: string } }>('/name-exceptions', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const latin = (req.body.latin ?? '').trim().toLowerCase().replace(/[‘’ʻʼ`´]/g, "'");
    const cyrillic = (req.body.cyrillic ?? '').trim().toLowerCase();
    if (!/^[a-z']+$/.test(latin) || !/^[\u0400-\u04FF]+$/.test(cyrillic)) {
      return reply.code(400).send({ error: "Bitta so'z kiriting: lotin harflarida va kirill harflarida" });
    }
    const row = await prisma.nameException.upsert({ where: { latin }, create: { latin, cyrillic }, update: { cyrillic } });
    const updated = await rebuildAllNames();
    forgetVocabulary();
    reply.code(201);
    return { exception: row, updated };
  });

  app.delete<{ Params: { id: string } }>('/name-exceptions/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    await prisma.nameException.delete({ where: { id: req.params.id } });
    const updated = await rebuildAllNames();
    forgetVocabulary();
    return { updated };
  });

  // One-click catch-up for products created before auto-translation existed
  // (or where the AI Gateway was down/unbilled at creation time). Safe to
  // call repeatedly — only touches products still missing a translation.
  //
  // Sequential with a spacing delay, not concurrent: the free AI Gateway
  // tier rate-limits aggressively, and firing several requests at once (each
  // internally retrying) blew through it almost immediately in production.
  app.post('/products/backfill-translations', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const untranslated = await prisma.product.findMany({
      where: { OR: [{ nameRu: null }, { nameEn: null }] },
    });

    const DELAY_MS = 2500;
    let translated = 0;
    let failed = 0;
    for (const product of untranslated) {
      const translation = await translateProductName(product.name);
      if (!translation) {
        failed += 1;
      } else {
        await prisma.product.update({
          where: { id: product.id },
          data: {
            nameRu: translation.ru,
            nameEn: translation.en,
            // the name step rebuilds the search key (with dictionary words) on the next search
            namesVersion: 0,
          },
        });
        translated += 1;
      }
      await new Promise((resolve) => setTimeout(resolve, DELAY_MS));
    }

    return { total: untranslated.length, translated, failed };
  });
}
