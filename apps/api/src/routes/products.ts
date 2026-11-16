import type { FastifyInstance } from 'fastify';
import type { Price, Product } from '@prisma/client';
import { PRODUCT_CATEGORIES, type ProductCategoryId } from '@arzonbor/shared';
import { buildSearchKey, guessProductCategory, pickAlternatives, scoreSearchMatch, searchTokens, shouldHidePrefixOnlyMatches } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { isAdminRequest, requireAdmin } from '../auth/middleware.js';
import { databasePriceSource } from '../pricing/priceSource.js';
import { translateProductName } from '../ai/translateProductName.js';

/** Shapes a product (with its prices loaded) for the apps. Only in-stock prices count. */
function toProductDto(product: Product & { prices: Price[] }) {
  const inStock = product.prices.filter((p) => p.inStock).sort((a, b) => a.amount - b.amount);
  return {
    id: product.id,
    name: product.name,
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
    inStock: inStock.length > 0,
  };
}

const keyFor = (p: { name: string; nameRu: string | null; nameEn: string | null; searchExtra?: string }) =>
  buildSearchKey([p.name, p.nameRu, p.nameEn, p.searchExtra]);

/** Fills in search keys for products saved before keys existed (cheap no-op afterwards). */
async function backfillSearchKeys() {
  const missing = await prisma.product.findMany({ where: { searchKey: '' }, take: 500 });
  for (const p of missing) {
    await prisma.product.update({ where: { id: p.id }, data: { searchKey: keyFor(p) } });
  }
}

const CATEGORY_IDS = new Set<string>(PRODUCT_CATEGORIES.map((c) => c.id));

export async function registerProductRoutes(app: FastifyInstance) {
  // ?featured=1 → Home screen picks; ?category=X → one category;
  // ?ids=a,b → refresh specific products (cart). No params → everything,
  // which is the whole price database in one response, so admin only.
  app.get<{ Querystring: { featured?: string; category?: ProductCategoryId; ids?: string; limit?: string } }>(
    '/products',
    async (req, reply) => {
      const { featured, category, ids, limit } = req.query;
      if (!featured && !category && !ids && !isAdminRequest(req)) {
        return reply.code(400).send({ error: 'featured, category or ids is required' });
      }
      if (category && !CATEGORY_IDS.has(category)) {
        return reply.code(400).send({ error: 'Unknown category' });
      }
      const products = await prisma.product.findMany({
        where: {
          ...(featured ? { isFeatured: true } : {}),
          ...(category ? { category } : {}),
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

  app.get('/products/category-counts', async () => {
    const rows = await prisma.product.groupBy({ by: ['category'], _count: { _all: true } });
    return Object.fromEntries(rows.map((r) => [r.category, r._count._all]));
  });

  app.get<{ Querystring: { q?: string } }>('/products/search', async (req) => {
    const tokens = searchTokens(req.query.q ?? '');
    if (tokens.length === 0) return [];
    await backfillSearchKeys();
    // Candidates: products where every typed word starts some word.
    const candidates = await prisma.product.findMany({
      where: { AND: tokens.map((t) => ({ OR: [{ searchKey: { startsWith: t } }, { searchKey: { contains: ` ${t}` } }] })) },
      include: { prices: true },
      take: 1500,
    });
    let scored = candidates
      .map((p) => ({ p, score: scoreSearchMatch(p.searchKey, tokens) }))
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
        where: { AND: tokens.map((t) => ({ searchKey: { contains: t } })) },
        include: { prices: true },
        take: 60,
      });
      scored = anywhere.map((p) => ({ p, score: { tier: 1 as const, inName: false } }));
    }

    return scored
      .map(({ p, score }) => ({ dto: toProductDto(p), score }))
      // closer match first, then found in the Uzbek name, then in stock, then A–Z
      .sort(
        (a, b) =>
          b.score.tier - a.score.tier ||
          Number(b.score.inName) - Number(a.score.inName) ||
          Number(b.dto.inStock) - Number(a.dto.inStock) ||
          a.dto.name.localeCompare(b.dto.name),
      )
      .slice(0, 60)
      .map((x) => x.dto);
  });

  // Products that could replace this one (same thing from another place,
  // or same type from another brand) — never just "same department".
  app.get<{ Params: { id: string } }>('/products/:id/alternatives', async (req, reply) => {
    const target = await prisma.product.findUnique({ where: { id: req.params.id } });
    if (!target) return reply.code(404).send({ error: 'Mahsulot topilmadi' });
    const pool = await prisma.product.findMany({ where: { category: target.category }, include: { prices: true } });
    const self = pool.find((p) => p.id === target.id);
    if (!self) return [];
    return pickAlternatives(self, pool, 30)
      .map(toProductDto)
      .sort((a, b) => Number(b.inStock) - Number(a.inStock));
  });

  app.get<{ Params: { id: string } }>('/products/:id/prices', async (req) => {
    const storePrices = await databasePriceSource.getPrices(req.params.id);
    if (storePrices.length === 0) return [];
    const stores = await prisma.store.findMany({
      where: { id: { in: storePrices.map((p) => p.storeId) } },
      select: { id: true, name: true },
    });
    const priceRows = await prisma.price.findMany({ where: { productId: req.params.id } });
    const storeNameById = new Map(stores.map((s) => [s.id, s.name]));
    return priceRows
      .map((row) => ({
        storeId: row.storeId,
        storeName: storeNameById.get(row.storeId) ?? 'Noma’lum do’kon',
        amount: row.amount,
        currency: row.currency,
        inStock: row.inStock,
        updatedAt: row.updatedAt.toISOString(),
      }))
      .sort((a, b) => a.amount - b.amount);
  });

  app.post<{ Body: { name: string; unit: string; imageUrl?: string; isApproximate?: boolean; category?: ProductCategoryId } }>(
    '/products',
    async (req, reply) => {
      if (!(await requireAdmin(req, reply))) return;
      const { name, unit, imageUrl, isApproximate, category } = req.body;
      const translation = await translateProductName(name);
      const product = await prisma.product.create({
        data: {
          name,
          unit,
          imageUrl,
          isApproximate: isApproximate ?? false,
          category: category ?? guessProductCategory(name),
          nameRu: translation?.ru ?? null,
          nameEn: translation?.en ?? null,
          searchKey: keyFor({ name, nameRu: translation?.ru ?? null, nameEn: translation?.en ?? null }),
        },
      });
      reply.code(201);
      return product;
    },
  );

  app.patch<{ Params: { id: string }; Body: { category?: ProductCategoryId; nameRu?: string | null; nameEn?: string | null } }>(
    '/products/:id',
    async (req, reply) => {
      if (!(await requireAdmin(req, reply))) return;
      const { category, nameRu, nameEn } = req.body;
      if (category === undefined && nameRu === undefined && nameEn === undefined) {
        return reply.code(400).send({ error: 'category, nameRu, or nameEn is required' });
      }
      const product = await prisma.product.update({
        where: { id: req.params.id },
        data: {
          ...(category !== undefined ? { category } : {}),
          ...(nameRu !== undefined ? { nameRu } : {}),
          ...(nameEn !== undefined ? { nameEn } : {}),
        },
      });
      if (nameRu !== undefined || nameEn !== undefined) {
        return prisma.product.update({ where: { id: product.id }, data: { searchKey: keyFor(product) } });
      }
      return product;
    },
  );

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
            searchKey: keyFor({ ...product, nameRu: translation.ru, nameEn: translation.en }),
          },
        });
        translated += 1;
      }
      await new Promise((resolve) => setTimeout(resolve, DELAY_MS));
    }

    return { total: untranslated.length, translated, failed };
  });
}
