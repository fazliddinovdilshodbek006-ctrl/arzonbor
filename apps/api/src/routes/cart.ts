import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireUser } from '../auth/middleware.js';

export async function registerCartRoutes(app: FastifyInstance) {
  app.get('/cart', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    return prisma.cartItem.findMany({
      where: { userId },
      include: { product: true },
      orderBy: { createdAt: 'asc' },
    });
  });

  app.post<{ Body: { productId: string; quantity?: number } }>('/cart', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    const { productId, quantity = 1 } = req.body;
    // Whole numbers for packaged goods, half-steps for weighed ones (0.5 kg, 1.5 kg).
    if (typeof productId !== 'string' || typeof quantity !== 'number' || !Number.isFinite(quantity) || quantity <= 0 || quantity > 1000 || Math.round(quantity * 2) !== quantity * 2) {
      reply.code(400);
      return { error: "Noto'g'ri miqdor" };
    }
    const item = await prisma.cartItem.upsert({
      where: { userId_productId: { userId, productId } },
      create: { userId, productId, quantity },
      update: { quantity },
      include: { product: true },
    });
    reply.code(201);
    return item;
  });

  app.delete<{ Params: { productId: string } }>('/cart/:productId', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    await prisma.cartItem.delete({
      where: { userId_productId: { userId, productId: req.params.productId } },
    }).catch(() => null);
    reply.code(204);
  });
}
