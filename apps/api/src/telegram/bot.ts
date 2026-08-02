import { env } from '../env.js';

const apiBase = () => `https://api.telegram.org/bot${env.telegramBotToken}`;

async function callTelegram<T>(method: string, params: Record<string, unknown>): Promise<T> {
  const res = await fetch(`${apiBase()}/${method}`, {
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

export async function sendMessage(chatId: string | number, text: string): Promise<void> {
  await callTelegram('sendMessage', { chat_id: chatId, text });
}

export async function setupMenuButton(): Promise<void> {
  if (!env.miniappUrl) {
    console.warn('MINIAPP_URL is not set — skipping mini app menu button setup.');
    return;
  }
  await callTelegram('setChatMenuButton', {
    menu_button: { type: 'web_app', text: 'ArzonBor', web_app: { url: env.miniappUrl } },
  });
}

async function handleStart(chatId: number): Promise<void> {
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

export interface TelegramUpdate {
  update_id: number;
  message?: { chat: { id: number }; text?: string };
}

export async function handleUpdate(update: TelegramUpdate): Promise<void> {
  const text = update.message?.text;
  const chatId = update.message?.chat.id;
  if (chatId && text?.startsWith('/start')) {
    await handleStart(chatId);
  }
}

export async function setWebhook(url: string): Promise<void> {
  await callTelegram('setWebhook', {
    url,
    secret_token: env.telegramWebhookSecret || undefined,
  });
}
