import { env } from '../env.js';
import { prisma } from '../db.js';
import { normalizePhone } from '../auth/telegram.js';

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

/** A message with one button that opens the Mini App at `url` (plain message when url is null). */
export async function sendMessageWithButton(chatId: string | number, text: string, buttonText: string, url: string | null): Promise<void> {
  await callTelegram('sendMessage', {
    chat_id: chatId,
    text,
    ...(url ? { reply_markup: { inline_keyboard: [[{ text: buttonText, web_app: { url } }]] } } : {}),
  });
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
  message?: {
    chat: { id: number };
    from?: { id: number; first_name: string; last_name?: string; language_code?: string };
    text?: string;
    contact?: { phone_number: string; user_id?: number };
  };
}

/**
 * When the user taps "Share phone number" in the Mini App, Telegram also
 * posts that contact into the bot chat. We only accept it when the contact
 * is the sender's own account (contact.user_id === from.id) — a forwarded
 * contact card of someone else is ignored.
 */
async function handleContact(message: NonNullable<TelegramUpdate['message']>): Promise<void> {
  const { from, contact } = message;
  if (!from || !contact) return;
  if (contact.user_id !== from.id) {
    await sendMessage(message.chat.id, "Faqat o'zingizning raqamingizni ulashishingiz mumkin.");
    return;
  }
  const phone = normalizePhone(contact.phone_number);
  await prisma.user.upsert({
    where: { telegramId: String(from.id) },
    create: {
      telegramId: String(from.id),
      firstName: from.first_name,
      lastName: from.last_name ?? null,
      languageCode: from.language_code ?? null,
      phone,
    },
    update: { phone },
  });
  await callTelegram('sendMessage', {
    chat_id: message.chat.id,
    text: `Raqamingiz tasdiqlandi: ${phone}`,
    reply_markup: { remove_keyboard: true },
  });
}

export async function handleUpdate(update: TelegramUpdate): Promise<void> {
  const message = update.message;
  if (!message) return;
  if (message.contact) {
    await handleContact(message);
    return;
  }
  if (message.text?.startsWith('/start')) {
    await handleStart(message.chat.id);
  }
}

export async function setWebhook(url: string): Promise<void> {
  await callTelegram('setWebhook', {
    url,
    secret_token: env.telegramWebhookSecret || undefined,
  });
}
