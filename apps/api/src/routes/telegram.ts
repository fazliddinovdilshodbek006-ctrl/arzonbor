import type { FastifyInstance } from 'fastify';
import { env } from '../env.js';
import { handleUpdate, type TelegramUpdate } from '../telegram/bot.js';

export async function registerTelegramRoutes(app: FastifyInstance) {
  app.post<{ Body: TelegramUpdate }>('/telegram/webhook', async (req, reply) => {
    if (env.telegramWebhookSecret) {
      const secret = req.headers['x-telegram-bot-api-secret-token'];
      if (secret !== env.telegramWebhookSecret) {
        reply.code(401);
        return { error: 'Invalid secret token' };
      }
    }
    await handleUpdate(req.body);
    return { ok: true };
  });
}
