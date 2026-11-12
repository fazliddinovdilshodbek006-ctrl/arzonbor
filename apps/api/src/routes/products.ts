import type { FastifyInstance } from 'fastify';
import type { Product } from '@prisma/client';
import type { ProductCategoryId } from '@arzonbor/shared';
import { guessProductCategory } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { databasePriceSource } from '../pricing/priceSource.js';
import { translateProductName } from '../ai/translateProductName.js';

async function withFromPrice(product: Product) {
  const prices = await prisma.price.findMany({
    where: { productId: product.id },
    orderBy: { amount: 'asc' },
  });
  return {
    id: product.id,
    name: product.name,
    nameRu: product.nameRu,
    nameEn: product.nameEn,
    unit: product.unit,
    imageUrl: product.imageUrl,
    isApproximate: product.isApproximate,
    category: product.category,
    fromPrice: prices[0]?.amount ?? null,
    currency: prices[0]?.currency ?? 'UZS',
    storeCount: prices.length,
  };
}

export async function registerProductRoutes(app: FastifyInstance) {
  app.get('/products', async () => {
    const products = await prisma.product.findMany({ orderBy: { createdAt: 'desc' } });
    return Promise.all(products.map(withFromPrice));
  });

  app.get<{ Querystring: { q?: string } }>('/products/search', async (req) => {
    const q = (req.query.q ?? '').trim();
    if (!q) return [];
    // Uzbek Latin apostrophes are typed many ways (yog'/yog‘/yogʻ/yog`), so
    // try every variant, and also match the Russian/English names.
    const variants = [...new Set([q, ...["'", '‘', 'ʻ', '’', '`'].map((a) => q.replace(/['‘ʻ’`]/g, a))])];
    const products = await prisma.product.findMany({
      where: {
        OR: variants.flatMap((v) => [
          { name: { contains: v, mode: 'insensitive' as const } },
          { nameRu: { contains: v, mode: 'insensitive' as const } },
          { nameEn: { contains: v, mode: 'insensitive' as const } },
        ]),
      },
      orderBy: { name: 'asc' },
      take: 20,
    });
    return Promise.all(products.map(withFromPrice));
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
          data: { nameRu: translation.ru, nameEn: translation.en },
        });
        translated += 1;
      }
      await new Promise((resolve) => setTimeout(resolve, DELAY_MS));
    }

    return { total: untranslated.length, translated, failed };
  });
}
