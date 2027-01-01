import type { FastifyInstance } from 'fastify';
import { REAL_PRICE_FILTER } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireUser } from '../auth/middleware.js';
import { sendToUser } from '../telegram/bot.js';
import { recordEvent } from '../monitor/events.js';

/** Lowest in-stock price of a product right now, or null when no store has it. */
async function lowestPrice(productId: string): Promise<number | null> {
  const row = await prisma.price.findFirst({
    where: { productId, inStock: true, amount: REAL_PRICE_FILTER },
    orderBy: { amount: 'asc' },
    select: { amount: true },
  });
  return row?.amount ?? null;
}

const formatSum = (n: number) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');

/**
 * Writes to every shopper whose followed product is now cheaper than the
 * price they last saw, once per drop; the new price becomes the base so the
 * next message comes only after a further drop. Runs after each hourly price
 * sync and writes only between 8:00 and 22:00 Tashkent time.
 */
export async function notifyPriceWatches(log?: { warn: (o: object, m: string) => void }): Promise<{ sent: number; checked: number }> {
  let sent = 0;
  // Quiet hours: the sync also runs late in the evening; drops seen then are sent next morning.
  const hour = (new Date().getUTCHours() + 5) % 24; // Tashkent is UTC+5 all year
  if (hour < 8 || hour >= 22) return { sent, checked: 0 };
  const watches = await prisma.priceWatch.findMany({
    include: { user: { select: { telegramId: true } } },
    orderBy: { createdAt: 'asc' },
    take: 5000,
  });
  if (watches.length === 0) return { sent, checked: 0 };
  const productIds = [...new Set(watches.map((w) => w.productId))];
  const [products, prices] = await Promise.all([
    prisma.product.findMany({ where: { id: { in: productIds } }, select: { id: true, name: true, nameLatin: true } }),
    prisma.price.findMany({
      // a placeholder price (86 so'm, 999 999) must never send a "price dropped" message
      where: { productId: { in: productIds }, inStock: true, amount: REAL_PRICE_FILTER },
      select: { productId: true, amount: true, store: { select: { name: true } } },
    }),
  ]);
  const nameById = new Map(products.map((p) => [p.id, p.nameLatin ?? p.name]));
  const best = new Map<string, { amount: number; store: string }>();
  for (const p of prices) {
    const cur = best.get(p.productId);
    if (!cur || p.amount < cur.amount) best.set(p.productId, { amount: p.amount, store: p.store?.name ?? '' });
  }
  for (const w of watches) {
    const now = best.get(w.productId);
    const name = nameById.get(w.productId);
    if (!now || !name) continue;
    if (w.basePrice == null) {
      await prisma.priceWatch.update({ where: { id: w.id }, data: { basePrice: now.amount } });
      continue;
    }
    if (now.amount >= w.basePrice) continue;
    if (w.user.telegramId && sent < 300) {
      const text = `Narx tushdi: ${name}\nEndi ${formatSum(now.amount)} so'm${now.store ? ` (${now.store})` : ''}, oldin ${formatSum(w.basePrice)} so'm edi.`;
      // Logged in BotMessage; a shopper who blocked the bot keeps the watch, only the base moves.
      const res = await sendToUser({ id: w.userId, telegramId: w.user.telegramId }, text, {
        kind: 'price_drop',
        buttonText: 'Mahsulotni ochish',
        productId: w.productId,
      });
      if (res.ok) sent += 1;
      else log?.warn({ watch: w.id, err: res.error }, 'price watch message failed');
    }
    await prisma.priceWatch.update({ where: { id: w.id }, data: { basePrice: now.amount, notifiedAt: new Date() } });
  }
  return { sent, checked: watches.length };
}

export async function registerWatchRoutes(app: FastifyInstance) {
  // Products this shopper follows (ids only; the app already has the cards).
  app.get('/watches', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    const rows = await prisma.priceWatch.findMany({ where: { userId }, select: { productId: true } });
    return rows.map((r) => r.productId);
  });

  app.put<{ Params: { productId: string } }>('/watches/:productId', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    const { productId } = req.params;
    const exists = await prisma.product.findUnique({ where: { id: productId }, select: { id: true } });
    if (!exists) return reply.code(404).send({ error: 'Mahsulot topilmadi' });
    const count = await prisma.priceWatch.count({ where: { userId } });
    if (count >= 100) return reply.code(400).send({ error: "100 tadan ortiq mahsulotni kuzatib bo'lmaydi" });
    const basePrice = await lowestPrice(productId);
    await prisma.priceWatch.upsert({
      where: { userId_productId: { userId, productId } },
      create: { userId, productId, basePrice },
      update: { basePrice },
    });
    await recordEvent(userId, { type: 'watch_add', productId }, req.log);
    return { ok: true };
  });

  app.delete<{ Params: { productId: string } }>('/watches/:productId', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    const { count } = await prisma.priceWatch.deleteMany({ where: { userId, productId: req.params.productId } });
    if (count) await recordEvent(userId, { type: 'watch_remove', productId: req.params.productId }, req.log);
    return { ok: true };
  });
}
