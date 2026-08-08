import type { FastifyInstance } from 'fastify';
import type { ProductCategoryId } from '@arzonbor/shared';
import { guessProductCategory } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { databasePriceSource } from '../pricing/priceSource.js';

async function withFromPrice(
  productId: string,
  name: string,
  unit: string,
  imageUrl: string | null,
  isApproximate: boolean,
  category: ProductCategoryId,
) {
  const prices = await prisma.price.findMany({
    where: { productId },
    orderBy: { amount: 'asc' },
  });
  return {
    id: productId,
    name,
    unit,
    imageUrl,
    isApproximate,
    category,
    fromPrice: prices[0]?.amount ?? null,
    currency: prices[0]?.currency ?? 'UZS',
    storeCount: prices.length,
  };
}

export async function registerProductRoutes(app: FastifyInstance) {
  app.get('/products', async () => {
    const products = await prisma.product.findMany({ orderBy: { createdAt: 'desc' } });
    return Promise.all(products.map((p) => withFromPrice(p.id, p.name, p.unit, p.imageUrl, p.isApproximate, p.category)));
  });

  app.get<{ Querystring: { q?: string } }>('/products/search', async (req) => {
    const q = (req.query.q ?? '').trim();
    if (!q) return [];
    const products = await prisma.product.findMany({
      where: { name: { contains: q, mode: 'insensitive' } },
      orderBy: { name: 'asc' },
      take: 20,
    });
    return Promise.all(products.map((p) => withFromPrice(p.id, p.name, p.unit, p.imageUrl, p.isApproximate, p.category)));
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
      const product = await prisma.product.create({
        data: { name, unit, imageUrl, isApproximate: isApproximate ?? false, category: category ?? guessProductCategory(name) },
      });
      reply.code(201);
      return product;
    },
  );

  app.patch<{ Params: { id: string }; Body: { category?: ProductCategoryId } }>('/products/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { category } = req.body;
    if (!category) return reply.code(400).send({ error: 'category is required' });
    const product = await prisma.product.update({ where: { id: req.params.id }, data: { category } });
    return product;
  });
}
