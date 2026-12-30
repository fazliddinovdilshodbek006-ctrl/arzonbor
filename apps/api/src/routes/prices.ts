import type { FastifyInstance } from 'fastify';
import { isJunkPrice, junkPriceReason } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { planChangeStates, writePriceHistory } from '../pricing/history.js';

export async function registerPriceRoutes(app: FastifyInstance) {
  app.put<{
    Body: { entries: { productId: string; storeId: string; amount: number }[] };
  }>('/prices/matrix', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    // A placeholder price (999 999, 999 990, under 100 so'm) is not saved; the old price stays.
    const junk = req.body.entries.filter((e) => isJunkPrice(e.amount));
    const entries = req.body.entries.filter((e) => !isJunkPrice(e.amount));
    const skippedJunk = junk.map((e) => ({ ...e, reason: junkPriceReason(e.amount) }));
    if (junk.length) req.log.warn({ skipped: skippedJunk }, 'junk prices skipped');
    if (entries.length === 0) return { updated: 0, skippedJunk };
    // Only real changes go into the price history (and show "arzonladi" / "qimmatladi").
    const before = await prisma.price.findMany({
      where: { OR: entries.map((e) => ({ productId: e.productId, storeId: e.storeId })) },
      select: { productId: true, storeId: true, amount: true },
    });
    const was = new Map(before.map((p) => [`${p.productId}|${p.storeId}`, p.amount]));
    const changed = entries.filter((e) => was.get(`${e.productId}|${e.storeId}`) !== e.amount);
    const at = new Date();
    const states = await planChangeStates(changed, at);
    await prisma.$transaction(
      entries.map((e) =>
        prisma.price.upsert({
          where: { productId_storeId: { productId: e.productId, storeId: e.storeId } },
          create: { productId: e.productId, storeId: e.storeId, amount: e.amount },
          update: { amount: e.amount },
        }),
      ),
    );
    await writePriceHistory(changed, states, at, 'admin');
    return { updated: entries.length, skippedJunk };
  });
}
