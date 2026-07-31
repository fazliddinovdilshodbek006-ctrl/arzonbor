import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';

export async function registerPriceRoutes(app: FastifyInstance) {
  app.put<{
    Body: { entries: { productId: string; storeId: string; amount: number }[] };
  }>('/prices/matrix', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { entries } = req.body;
    await prisma.$transaction(
      entries.map((e) =>
        prisma.price.upsert({
          where: { productId_storeId: { productId: e.productId, storeId: e.storeId } },
          create: { productId: e.productId, storeId: e.storeId, amount: e.amount },
          update: { amount: e.amount },
        }),
      ),
    );
    return { updated: entries.length };
  });
}
