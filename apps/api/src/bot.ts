import { env } from './env.js';

if (!env.telegramBotToken) {
  throw new Error('Missing required env var: TELEGRAM_BOT_TOKEN');
}

const apiBase = `https://api.telegram.org/bot${env.telegramBotToken}`;

async function callTelegram<T>(method: string, params: Record<string, unknown>): Promise<T> {
  const res = await fetch(`${apiBase}/${method}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(params),
  });
  const body = (await res.json()) as { ok: boolean; description?: string; result: T };
  if (!body.ok) {
    throw new Error(`Telegram API ${method} failed: ${body.description ?? res.statusText}`);
  }
  return body.result;
}

async function setupMenuButton() {
  if (!env.miniappUrl) {
    console.warn('MINIAPP_URL is not set — skipping mini app menu button setup.');
    return;
  }
  await callTelegram('setChatMenuButton', {
    menu_button: { type: 'web_app', text: 'ArzonBor', web_app: { url: env.miniappUrl } },
  });
}

async function handleStart(chatId: number) {
  await callTelegram('sendMessage', {
    chat_id: chatId,
    text: "ArzonBor'ga xush kelibsiz! Eng arzon narxlarni ko'rish uchun quyidagi tugmani bosing.",
    reply_markup: env.miniappUrl
      ? {
          inline_keyboard: [[{ text: "ArzonBor'ni ochish", web_app: { url: env.miniappUrl } }]],
        }
      : undefined,
  });
}

interface TelegramUpdate {
  update_id: number;
  message?: { chat: { id: number }; text?: string };
}

async function pollUpdates() {
  let offset = 0;
  console.log('ArzonBor bot polling started.');
  for (;;) {
    try {
      const updates = await callTelegram<TelegramUpdate[]>('getUpdates', {
        offset,
        timeout: 30,
      });
      for (const update of updates) {
        offset = update.update_id + 1;
        const text = update.message?.text;
        const chatId = update.message?.chat.id;
        if (chatId && text?.startsWith('/start')) {
          await handleStart(chatId);
        }
      }
    } catch (err) {
      console.error('Bot polling error:', err);
      await new Promise((resolve) => setTimeout(resolve, 5000));
    }
  }
}

await setupMenuButton();
await pollUpdates();
