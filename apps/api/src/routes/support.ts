import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { adminChats, ensureSupportWebhook, sendSupportReply, supportConnectCode, supportEnabled, supportUsername } from '../telegram/support.js';
import { TelegramApiError } from '../telegram/bot.js';
import { supportAiEnabled } from '../telegram/supportAi.js';

const userName = (u: { firstName: string | null; lastName: string | null; username: string | null } | null) =>
  u ? [u.firstName, u.lastName].filter(Boolean).join(' ') || (u.username ? `@${u.username}` : 'Nomsiz') : 'Nomsiz';

/** Admin "Foydalanuvchilar → Yordam": the support bot's chats. */
export async function registerSupportRoutes(app: FastifyInstance) {
  app.get('/admin/support/status', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    if (!supportEnabled()) return { enabled: false, username: null, webhookOk: false, adminChats: 0, connectCode: null, ai: supportAiEnabled() };
    const [webhookOk, username, chats] = await Promise.all([ensureSupportWebhook(req.log), supportUsername(), adminChats()]);
    return { enabled: true, username, webhookOk, adminChats: chats.length, connectCode: supportConnectCode(), ai: supportAiEnabled() };
  });

  app.get('/admin/support/conversations', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const latest = await prisma.$queryRaw<{ telegramId: string; userId: string | null; text: string; direction: string; createdAt: Date; unread: bigint }[]>`
      SELECT DISTINCT ON ("telegramId") "telegramId", "userId", text, direction, "createdAt",
        (SELECT count(*) FROM "SupportMessage" u WHERE u."telegramId" = m."telegramId" AND u.direction = 'in' AND u."readAt" IS NULL) AS unread
      FROM "SupportMessage" m ORDER BY "telegramId", "createdAt" DESC`;
    const users = await prisma.user.findMany({
      where: { id: { in: latest.map((l) => l.userId).filter(Boolean) as string[] } },
      select: { id: true, firstName: true, lastName: true, username: true },
    });
    const byId = new Map(users.map((u) => [u.id, u]));
    return latest
      .map((l) => ({
        telegramId: l.telegramId,
        userId: l.userId,
        name: userName(l.userId ? byId.get(l.userId) ?? null : null),
        username: l.userId ? byId.get(l.userId)?.username ?? null : null,
        last: l.text,
        lastFromUser: l.direction === 'in',
        at: l.createdAt,
        unread: Number(l.unread),
      }))
      .sort((a, b) => b.unread - a.unread || +new Date(b.at) - +new Date(a.at));
  });

  app.get<{ Params: { telegramId: string } }>('/admin/support/conversations/:telegramId', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { telegramId } = req.params;
    const [messages, user] = await Promise.all([
      prisma.supportMessage.findMany({ where: { telegramId }, orderBy: { createdAt: 'asc' }, take: 500 }),
      prisma.user.findUnique({ where: { telegramId }, select: { id: true, firstName: true, lastName: true, username: true } }),
    ]);
    await prisma.supportMessage.updateMany({ where: { telegramId, direction: 'in', readAt: null }, data: { readAt: new Date() } });
    return {
      telegramId,
      userId: user?.id ?? null,
      name: userName(user),
      username: user?.username ?? null,
      messages: messages.map((m) => ({ id: m.id, direction: m.direction, text: m.text, at: m.createdAt, byAi: m.byAi, topic: m.topic, escalated: m.escalated })),
    };
  });

  app.post<{ Body: { telegramId: string; text: string } }>('/admin/support/reply', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    if (!supportEnabled()) return reply.code(400).send({ error: 'Support bot ulanmagan' });
    const text = (req.body?.text ?? '').trim();
    if (!text || text.length > 4000) return reply.code(400).send({ error: 'Matn 1–4000 belgi bo\'lishi kerak' });
    const telegramId = String(req.body.telegramId ?? '');
    const exists = await prisma.supportMessage.findFirst({ where: { telegramId }, select: { userId: true } });
    if (!exists) return reply.code(404).send({ error: 'Suhbat topilmadi' });
    try {
      await sendSupportReply({ id: exists.userId, telegramId }, text);
    } catch (e) {
      const blocked = e instanceof TelegramApiError && e.code === 403;
      return reply.code(502).send({ error: blocked ? 'Foydalanuvchi support botni bloklagan' : 'Yuborilmadi' });
    }
    return { ok: true };
  });
}
