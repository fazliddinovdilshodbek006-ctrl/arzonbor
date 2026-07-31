import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { env } from '../env.js';
import { verifyTelegramInitData } from '../auth/telegram.js';
import { signToken } from '../auth/jwt.js';

export async function registerAuthRoutes(app: FastifyInstance) {
  app.post<{ Body: { initData: string } }>('/auth/telegram', async (req, reply) => {
    if (!env.telegramBotToken) {
      reply.code(501);
      return { error: 'TELEGRAM_BOT_TOKEN not configured on the server' };
    }
    const tgUser = verifyTelegramInitData(req.body.initData, env.telegramBotToken);
    if (!tgUser) {
      reply.code(401);
      return { error: 'Invalid Telegram initData' };
    }
    const user = await prisma.user.upsert({
      where: { telegramId: String(tgUser.id) },
      create: {
        telegramId: String(tgUser.id),
        firstName: tgUser.first_name,
        lastName: tgUser.last_name ?? null,
        languageCode: tgUser.language_code ?? null,
      },
      update: {
        firstName: tgUser.first_name,
        lastName: tgUser.last_name ?? null,
        languageCode: tgUser.language_code ?? null,
      },
    });
    const token = signToken({ kind: 'user', userId: user.id });
    return {
      token,
      user: {
        id: user.id,
        telegramId: user.telegramId,
        firstName: user.firstName,
        lastName: user.lastName,
        phone: user.phone,
        languageCode: user.languageCode,
      },
    };
  });

  app.post<{ Body: { phone: string; otp: string } }>('/auth/phone', async (req, reply) => {
    // Fallback path for when Telegram initData auth isn't available (e.g.
    // local dev outside Telegram). No real SMS provider is wired up yet —
    // any 6-digit code is accepted so the flow is testable end to end.
    const { phone, otp } = req.body;
    if (!/^\d{6}$/.test(otp)) {
      reply.code(400);
      return { error: 'Invalid code' };
    }
    const user = await prisma.user.upsert({
      where: { telegramId: `phone:${phone}` },
      create: { telegramId: `phone:${phone}`, phone },
      update: { phone },
    });
    const token = signToken({ kind: 'user', userId: user.id });
    return {
      token,
      user: {
        id: user.id,
        telegramId: user.telegramId,
        firstName: user.firstName,
        lastName: user.lastName,
        phone: user.phone,
        languageCode: user.languageCode,
      },
    };
  });

  app.post<{ Body: { email: string; password: string } }>('/auth/admin', async (req, reply) => {
    const { email, password } = req.body;
    if (email !== env.adminEmail || password !== env.adminPassword) {
      reply.code(401);
      return { error: 'Invalid credentials' };
    }
    const token = signToken({ kind: 'admin', email });
    return { token };
  });
}
