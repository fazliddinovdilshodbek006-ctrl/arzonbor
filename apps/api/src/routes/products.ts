import type { FastifyInstance } from 'fastify';
import type { Price, Product } from '@prisma/client';
import type { ProductCategoryId } from '@arzonbor/shared';
import { buildSearchKey, guessProductCategory, searchTokens } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { guardData } from '../auth/guard.js';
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

export async function registerProductRoutes(app: FastifyInstance) {
  // Data endpoints are only for signed-in users and are rate limited (see
  // auth/guard.ts). There is deliberately no "everything" listing for users:
  //   ?featured=1        → Home screen picks
  //   ?category=X&page=N → one category, PAGE_SIZE at a time
  //   ?ids=a,b           → refresh specific products (cart), at most MAX_IDS
  // Admins (back-office) may list the whole catalogue with no parameters.
  const PAGE_SIZE = 40;
  const MAX_IDS = 50;
  app.get<{ Querystring: { featured?: string; category?: ProductCategoryId; ids?: string; page?: string } }>(
    '/products',
    async (req, reply) => {
      const access = await guardData(req, reply);
      if (!access) return;
      const { featured, category, ids, page } = req.query;

      if (!featured && !category && !ids) {
        if (!access.admin) return reply.code(400).send({ error: 'featured, category or ids is required' });
        const all = await prisma.product.findMany({ include: { prices: true }, orderBy: { createdAt: 'desc' } });
        return all.map(toProductDto);
      }

      const products = await prisma.product.findMany({
        where: {
          ...(featured ? { isFeatured: true } : {}),
          ...(category ? { category } : {}),
          ...(ids ? { id: { in: ids.split(',').filter(Boolean).slice(0, MAX_IDS) } } : {}),
        },
        include: { prices: true },
        orderBy: { name: 'asc' },
        ...(featured ? { take: PAGE_SIZE } : {}),
      });
      // In-stock first, so browsing a category doesn't open on empty shelves.
      const list = products.map(toProductDto).sort((a, b) => Number(b.inStock) - Number(a.inStock));
      if (!category) return list;
      const p = Math.max(0, Number(page) || 0);
      return list.slice(p * PAGE_SIZE, (p + 1) * PAGE_SIZE);
    },
  );

  app.get('/products/category-counts', async () => {
    const rows = await prisma.product.groupBy({ by: ['category'], _count: { _all: true } });
    return Object.fromEntries(rows.map((r) => [r.category, r._count._all]));
  });

  app.get<{ Querystring: { q?: string } }>('/products/search', async (req, reply) => {
    if (!(await guardData(req, reply))) return;
    const tokens = searchTokens(req.query.q ?? '');
    if (tokens.length === 0) return [];
    await backfillSearchKeys();
    // First products where every typed word starts a word; only if that's not
    // enough, add products that merely contain the letters somewhere.
    const wordStarts = await prisma.product.findMany({
      where: { AND: tokens.map((t) => ({ OR: [{ searchKey: { startsWith: t } }, { searchKey: { contains: ` ${t}` } }] })) },
      include: { prices: true },
      take: 300,
    });
    const anywhere =
      wordStarts.length >= 60
        ? []
        : await prisma.product.findMany({
            where: {
              AND: tokens.map((t) => ({ searchKey: { contains: t } })),
              id: { notIn: wordStarts.map((p) => p.id) },
            },
            include: { prices: true },
            take: 100,
          });
    const products = [...wordStarts, ...anywhere];
    // Best matches first: the typed words start a word in the product's own
    // name > they start a word in its extra keywords > they appear anywhere.
    const relevance = (key: string) => {
      const [own, ...rest] = key.split(' | ');
      const wordStart = (text: string) => tokens.every((t) => ` ${text}`.includes(` ${t}`));
      return wordStart(own) ? 2 : wordStart(rest.join(' ')) ? 1 : 0;
    };
    return products
      .map((p) => ({ dto: toProductDto(p), rel: relevance(p.searchKey) }))
      // relevance first, then in-stock before out-of-stock, then A–Z
      .sort((a, b) => b.rel - a.rel || Number(b.dto.inStock) - Number(a.dto.inStock) || a.dto.name.localeCompare(b.dto.name))
      .slice(0, 60)
      .map((x) => x.dto);
  });

  app.get<{ Params: { id: string } }>('/products/:id/prices', async (req, reply) => {
    if (!(await guardData(req, reply))) return;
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
