import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';

function startOfDay(d: Date) {
  const x = new Date(d);
  x.setHours(0, 0, 0, 0);
  return x;
}

export async function registerStatsRoutes(app: FastifyInstance) {
  app.get('/stats/dashboard', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;

    const now = new Date();
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);
    const today = startOfDay(now);

    const [totalStores, totalProducts, activeUsers, storesThisMonth, productsThisMonth, todayPriceUpdates] =
      await Promise.all([
        prisma.store.count(),
        prisma.product.count(),
        prisma.user.count(),
        prisma.store.count({ where: { createdAt: { gte: startOfMonth } } }),
        prisma.product.count({ where: { createdAt: { gte: startOfMonth } } }),
        prisma.price.count({ where: { updatedAt: { gte: today } } }),
      ]);

    const weeklyPriceUpdates: number[] = [];
    for (let i = 6; i >= 0; i--) {
      const dayStart = startOfDay(new Date(now.getTime() - i * 24 * 60 * 60 * 1000));
      const dayEnd = new Date(dayStart.getTime() + 24 * 60 * 60 * 1000);
      weeklyPriceUpdates.push(
        await prisma.price.count({ where: { updatedAt: { gte: dayStart, lt: dayEnd } } }),
      );
    }

    const recentPrices = await prisma.price.findMany({
      orderBy: { updatedAt: 'desc' },
      take: 5,
      include: { product: true, store: true },
    });
    const recentActivity = recentPrices.map((p) => ({
      text: `${p.store.name} — ${p.product.name} narxi yangilandi`,
      minutesAgo: Math.max(0, Math.round((now.getTime() - p.updatedAt.getTime()) / 60000)),
    }));

    return {
      totalStores,
      storesDeltaThisMonth: storesThisMonth,
      totalProducts,
      productsDeltaThisMonth: productsThisMonth,
      todayPriceUpdates,
      asOf: now.toISOString(),
      activeUsers,
      activeUsersWeeklyDeltaPct: 0,
      weeklyPriceUpdates,
      recentActivity,
    };
  });
}
