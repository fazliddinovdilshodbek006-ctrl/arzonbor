import { env } from './env.js';
import { setupMenuButton, handleUpdate, type TelegramUpdate } from './telegram/bot.js';

if (!env.telegramBotToken) {
  throw new Error('Missing required env var: TELEGRAM_BOT_TOKEN');
}

const apiBase = `https://api.telegram.org/bot${env.telegramBotToken}`;

async function getUpdates(offset: number): Promise<TelegramUpdate[]> {
  const res = await fetch(`${apiBase}/getUpdates`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ offset, timeout: 30 }),
  });
  const body = (await res.json()) as { ok: boolean; description?: string; result: TelegramUpdate[] };
  if (!body.ok) {
    throw new Error(`Telegram API getUpdates failed: ${body.description ?? res.statusText}`);
  }
  return body.result;
}

/**
 * Local-dev-only polling loop. Production uses the /telegram/webhook route
 * instead — Vercel's serverless functions can't run a long-lived loop.
 */
async function pollUpdates() {
  let offset = 0;
  console.log('ArzonBor bot polling started.');
  for (;;) {
    try {
      const updates = await getUpdates(offset);
      for (const update of updates) {
        offset = update.update_id + 1;
        await handleUpdate(update);
      }
    } catch (err) {
      console.error('Bot polling error:', err);
      await new Promise((resolve) => setTimeout(resolve, 5000));
    }
  }
}

await setupMenuButton();
await pollUpdates();
