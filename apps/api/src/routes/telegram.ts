import { timingSafeEqual } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { env } from '../env.js';
import { handleUpdate, type TelegramUpdate } from '../telegram/bot.js';
import { checkSupportAi, dailySummary } from '../telegram/supportAi.js';
import { ensureBotProfiles } from '../telegram/profile.js';
import { timingSafeEqual as tse } from 'node:crypto';
import { adminChats, sendToAdmins, ensureSupportWebhook, handleSupportUpdate, supportEnabled, supportSecretMatches, type SupportUpdate } from '../telegram/support.js';

const isProduction = process.env.NODE_ENV === 'production' || Boolean(process.env.VERCEL);

function secretMatches(received: unknown): boolean {
  if (typeof received !== 'string') return false;
  const a = Buffer.from(received);
  const b = Buffer.from(env.telegramWebhookSecret);
  return a.length === b.length && timingSafeEqual(a, b);
}

export async function registerTelegramRoutes(app: FastifyInstance) {
  app.post<{ Body: TelegramUpdate }>('/telegram/webhook', async (req, reply) => {
    // Without the secret anyone could post a fake "Telegram update" here, e.g.
    // a shared contact with someone else's phone number, and have it saved as
    // confirmed. So in production the webhook only works when the secret is
    // set (and registered with Telegram via `npm run set-webhook`).
    if (!env.telegramWebhookSecret) {
      if (isProduction) {
        req.log.error('TELEGRAM_WEBHOOK_SECRET is not set — rejecting webhook call');
        reply.code(503);
        return { error: 'Webhook secret not configured' };
      }
    } else if (!secretMatches(req.headers['x-telegram-bot-api-secret-token'])) {
      reply.code(401);
      return { error: 'Invalid secret token' };
    }
    // Always answer 200: on an error Telegram re-sends the same update again and
    // again (on Jan 1 2027 one broken /start reply was retried for minutes).
    try {
      await handleUpdate(req.body);
    } catch (err) {
      req.log.error({ err }, 'telegram update failed');
    }
    return { ok: true };
  });

  // Connects the support bot now (the start-up call may not finish on a serverless instance).
  // Safe to open: it only points the bot at this API, and says nothing secret.
  app.get('/telegram/support-setup', async (req) => ({ enabled: supportEnabled(), connected: await ensureSupportWebhook(req.log) }));

  // Puts the bots' description texts (telegram/profile.ts) on Telegram. Safe to open:
  // it only writes those fixed texts, and only where Telegram has different ones.
  app.get('/telegram/bot-profile', async () => ensureBotProfiles());

  // Asks the support AI one short test question and says which model answered (kept 10 min).
  app.get('/telegram/support-ai-check', async () => checkSupportAi());

  // Daily summary of support messages to the admins' Telegram chats. Called by the
  // GitHub workflow support-summary.yml with X-Sync-Secret = YESPOS_SYNC_SECRET.
  app.post<{ Querystring: { hours?: string; dry?: string } }>('/telegram/support-summary', async (req, reply) => {
    const secret = process.env.YESPOS_SYNC_SECRET ?? '';
    const got = req.headers['x-sync-secret'];
    const ok = secret.length >= 16 && typeof got === 'string' && got.length === secret.length && tse(Buffer.from(got), Buffer.from(secret));
    if (!ok) return reply.code(401).send({ error: 'Unauthorized' });
    if (!supportEnabled()) return { sent: 0, reason: 'support bot off' };
    const hours = Math.min(72, Math.max(1, Number(req.query.hours) || 24));
    const text = await dailySummary(new Date(Date.now() - hours * 3600_000));
    if (req.query.dry === '1') return { sent: 0, chats: (await adminChats()).length };
    return { sent: await sendToAdmins(text) };
  });

  // The separate support bot (see telegram/support.ts). Its secret is derived, never set by hand.
  app.post<{ Body: SupportUpdate }>('/telegram/support-webhook', async (req, reply) => {
    if (!supportEnabled()) return reply.code(404).send({ error: 'Support bot is off' });
    if (!supportSecretMatches(req.headers['x-telegram-bot-api-secret-token'])) return reply.code(401).send({ error: 'Invalid secret token' });
    try {
      await handleSupportUpdate(req.body);
    } catch (err) {
      req.log.error({ err }, 'support update failed');
    }
    return { ok: true };
  });
}
