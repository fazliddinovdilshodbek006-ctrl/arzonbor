import { createHash, randomInt, timingSafeEqual } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { env } from '../env.js';
import { normalizePhone, verifyTelegramContact, verifyTelegramInitData } from '../auth/telegram.js';
import { requireUser } from '../auth/middleware.js';
import { signToken } from '../auth/jwt.js';
import { adminLoginRateLimit, codeLoginRateLimit } from '../auth/rateLimit.js';
import { botUsername, sendMessage } from '../telegram/bot.js';
import { LOGIN_PREFIX, isNonce, newNonce } from '../auth/codeLogin.js';

const OTP_TTL_MS = 5 * 60 * 1000;

// The typed-phone + code flow can't prove the number belongs to the person
// (anyone could type someone else's number). In production the only way to
// attach a phone is Telegram's own contact sharing (/auth/phone/contact);
// the old flow is off unless explicitly enabled for local development
// (ALLOW_DEV_PHONE_LOGIN=true, never in production — see env.ts).
const devPhoneLoginAllowed = env.devPhoneLoginAllowed;

/** Compares two strings without leaking, through timing, how much of them matched. */
function sameText(a: string, b: string): boolean {
  const hash = (s: string) => createHash('sha256').update(s).digest();
  return timingSafeEqual(hash(a), hash(b));
}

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
        username: tgUser.username ?? null,
        lastSeenAt: new Date(),
      },
      update: {
        firstName: tgUser.first_name,
        lastName: tgUser.last_name ?? null,
        languageCode: tgUser.language_code ?? null,
        username: tgUser.username ?? null,
        lastSeenAt: new Date(),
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
    if (!devPhoneLoginAllowed) {
      reply.code(410);
      return { error: 'Use Telegram contact sharing to add a phone number' };
    }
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
    if (!devPhoneLoginAllowed) {
      reply.code(410);
      return { error: 'Use Telegram contact sharing to add a phone number' };
    }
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

  // Attaches the user's real phone number, shared through Telegram's own
  // "Share phone number" dialog (WebApp.requestContact). Telegram signs the
  // response, and we also require contact.user_id to match the signed-in
  // Telegram user, so nobody can attach a number that isn't theirs.
  // If the signed response is missing, we fall back to the number the bot
  // received in its chat (see handleUpdate in telegram/bot.ts); the client
  // retries while that is on its way (409).
  app.post<{ Body: { initData: string; contact?: string } }>('/auth/phone/contact', async (req, reply) => {
    if (!env.telegramBotToken) {
      reply.code(501);
      return { error: 'TELEGRAM_BOT_TOKEN not configured on the server' };
    }
    const tgUser = verifyTelegramInitData(req.body.initData, env.telegramBotToken);
    if (!tgUser) {
      reply.code(401);
      return { error: 'Invalid Telegram initData' };
    }

    const contact = req.body.contact ? verifyTelegramContact(req.body.contact, env.telegramBotToken) : null;
    if (contact && contact.user_id !== tgUser.id) {
      reply.code(403);
      return { error: 'This phone number belongs to another Telegram account' };
    }

    if (contact) {
      const user = await prisma.user.upsert({
        where: { telegramId: String(tgUser.id) },
        create: {
          telegramId: String(tgUser.id),
          firstName: tgUser.first_name,
          lastName: tgUser.last_name ?? null,
          languageCode: tgUser.language_code ?? null,
          phone: normalizePhone(contact.phone_number),
        },
        update: { phone: normalizePhone(contact.phone_number) },
      });
      return { token: signToken({ kind: 'user', userId: user.id }), user: toAuthUser(user) };
    }

    const existing = await prisma.user.findUnique({ where: { telegramId: String(tgUser.id) } });
    if (!existing?.phone) {
      reply.code(409);
      return { error: 'Phone not received yet' };
    }
    return { token: signToken({ kind: 'user', userId: existing.id }), user: toAuthUser(existing) };
  });

  // Signing in from a browser with a code sent in Telegram (see auth/codeLogin.ts).
  app.post('/auth/code/start', async (_req, reply) => {
    const bot = env.telegramBotToken ? await botUsername() : null;
    if (!bot) {
      reply.code(501);
      return { error: 'Telegram bot is not set up on the server' };
    }
    const nonce = newNonce();
    return { nonce, link: `https://t.me/${bot}?start=${LOGIN_PREFIX}${nonce}` };
  });

  app.post<{ Body: { nonce?: string; code?: string } }>('/auth/code/verify', codeLoginRateLimit, async (req, reply) => {
    const { nonce, code } = req.body ?? {};
    if (!isNonce(nonce) || typeof code !== 'string' || !/^\d{6}$/.test(code.trim())) {
      reply.code(400);
      return { error: 'Invalid code' };
    }
    const user = await prisma.user.findFirst({
      where: { otpCode: `L:${nonce}:${code.trim()}`, otpExpiresAt: { gt: new Date() } },
    });
    if (!user) {
      reply.code(401);
      return { error: 'Invalid or expired code' };
    }
    const updated = await prisma.user.update({ where: { id: user.id }, data: { otpCode: null, otpExpiresAt: null } });
    return { token: signToken({ kind: 'user', userId: updated.id }), user: toAuthUser(updated) };
  });

  app.get('/auth/me', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    const user = await prisma.user.findUnique({ where: { id: userId } });
    if (!user) {
      reply.code(401);
      return { error: 'Unauthorized' };
    }
    return toAuthUser(user);
  });

  app.post<{ Body: { email: string; password: string } }>('/auth/admin', adminLoginRateLimit, async (req, reply) => {
    if (!env.adminSecretsAreSafe) {
      reply.code(503);
      return { error: "Admin kirish o'chirilgan: serverda JWT_SECRET va ADMIN_PASSWORD o'rnatilmagan" };
    }
    const { email, password } = req.body ?? {};
    if (typeof email !== 'string' || typeof password !== 'string') {
      reply.code(400);
      return { error: 'email and password are required' };
    }
    const emailOk = sameText(email.trim().toLowerCase(), env.adminEmail.trim().toLowerCase());
    const passwordOk = sameText(password, env.adminPassword);
    if (!emailOk || !passwordOk) {
      reply.code(401);
      return { error: 'Invalid credentials' };
    }
    const token = signToken({ kind: 'admin', email });
    return { token };
  });
}
