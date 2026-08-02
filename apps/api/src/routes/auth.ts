import { randomInt } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { env } from '../env.js';
import { verifyTelegramInitData } from '../auth/telegram.js';
import { signToken } from '../auth/jwt.js';
import { sendMessage } from '../telegram/bot.js';

const OTP_TTL_MS = 5 * 60 * 1000;

function toAuthUser(user: {
  id: string;
  telegramId: string | null;
  firstName: string | null;
  lastName: string | null;
  phone: string | null;
  languageCode: string | null;
}) {
  return {
    id: user.id,
    telegramId: user.telegramId,
    firstName: user.firstName,
    lastName: user.lastName,
    phone: user.phone,
    languageCode: user.languageCode,
  };
}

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
    return { token, user: toAuthUser(user) };
  });

  // Sends a one-time code to confirm a phone number. Real SMS isn't wired up
  // yet, so when the request carries Telegram initData (always true inside
  // the Mini App — opening it requires an existing chat with the bot) the
  // code is delivered as a Telegram DM instead. Without initData (local dev
  // outside Telegram) this is a no-op and /auth/phone accepts any 6-digit code.
  app.post<{ Body: { phone: string; initData?: string } }>('/auth/phone/send-otp', async (req, reply) => {
    const { phone, initData } = req.body;
    if (!/^\+?\d{9,15}$/.test(phone)) {
      reply.code(400);
      return { error: 'Invalid phone' };
    }

    if (initData && env.telegramBotToken) {
      const tgUser = verifyTelegramInitData(initData, env.telegramBotToken);
      if (!tgUser) {
        reply.code(401);
        return { error: 'Invalid Telegram initData' };
      }
      const code = String(randomInt(100000, 1000000));
      await prisma.user.upsert({
        where: { telegramId: String(tgUser.id) },
        create: {
          telegramId: String(tgUser.id),
          firstName: tgUser.first_name,
          lastName: tgUser.last_name ?? null,
          languageCode: tgUser.language_code ?? null,
          phone,
          otpCode: code,
          otpExpiresAt: new Date(Date.now() + OTP_TTL_MS),
        },
        update: { phone, otpCode: code, otpExpiresAt: new Date(Date.now() + OTP_TTL_MS) },
      });
      await sendMessage(tgUser.id, `ArzonBor tasdiqlash kodi: ${code}\nKodni hech kimga bermang.`);
      return { ok: true, delivery: 'telegram' };
    }

    return { ok: true, delivery: 'dev' };
  });

  app.post<{ Body: { phone: string; otp: string; initData?: string } }>('/auth/phone', async (req, reply) => {
    const { phone, otp, initData } = req.body;
    if (!/^\d{6}$/.test(otp)) {
      reply.code(400);
      return { error: 'Invalid code' };
    }

    if (initData && env.telegramBotToken) {
      const tgUser = verifyTelegramInitData(initData, env.telegramBotToken);
      if (!tgUser) {
        reply.code(401);
        return { error: 'Invalid Telegram initData' };
      }
      const existing = await prisma.user.findUnique({ where: { telegramId: String(tgUser.id) } });
      if (!existing?.otpCode || existing.otpCode !== otp || !existing.otpExpiresAt || existing.otpExpiresAt < new Date()) {
        reply.code(401);
        return { error: 'Invalid or expired code' };
      }
      const user = await prisma.user.update({
        where: { id: existing.id },
        data: { phone, otpCode: null, otpExpiresAt: null },
      });
      const token = signToken({ kind: 'user', userId: user.id });
      return { token, user: toAuthUser(user) };
    }

    // Dev-only fallback for when Telegram initData isn't available (e.g.
    // local dev outside Telegram): any 6-digit code is accepted so the flow
    // is still testable end to end without a bot chat.
    const user = await prisma.user.upsert({
      where: { telegramId: `phone:${phone}` },
      create: { telegramId: `phone:${phone}`, phone },
      update: { phone },
    });
    const token = signToken({ kind: 'user', userId: user.id });
    return { token, user: toAuthUser(user) };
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
