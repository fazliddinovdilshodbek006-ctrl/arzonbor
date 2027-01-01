import { env } from '../env.js';
import { CODE_TTL_MS, codeMessage, newCode, nonceFromStartPayload, storedCode } from '../auth/codeLogin.js';
import { prisma } from '../db.js';
import { normalizePhone } from '../auth/telegram.js';
import { supportUsername } from './support.js';
import { TelegramApiError } from './errors.js';

export { TelegramApiError };

const apiBase = () => `https://api.telegram.org/bot${env.telegramBotToken}`;

export async function callTelegram<T>(method: string, params: Record<string, unknown>): Promise<T> {
  const res = await fetch(`${apiBase()}/${method}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(params),
  });
  const body = (await res.json()) as {
    ok: boolean;
    description?: string;
    error_code?: number;
    parameters?: { retry_after?: number };
    result: T;
  };
  if (!body.ok) {
    throw new TelegramApiError(method, body.error_code ?? res.status, body.description ?? res.statusText, body.parameters?.retry_after);
  }
  return body.result;
}

export async function sendMessage(chatId: string | number, text: string): Promise<void> {
  await callTelegram('sendMessage', { chat_id: chatId, text });
}

/** Mini App address, optionally opening one product. */
export function miniappLink(productId?: string): string | null {
  if (!env.miniappUrl) return null;
  return productId ? `${env.miniappUrl}/?product=${encodeURIComponent(productId)}` : env.miniappUrl;
}

type Row = ({ text: string; web_app: { url: string } } | { text: string; url: string })[];
const webAppKeyboard = (buttonText: string, url: string | null, extra: Row[] = []) => {
  const rows: Row[] = url && buttonText ? [[{ text: buttonText, web_app: { url } }], ...extra] : extra;
  return rows.length ? { inline_keyboard: rows } : undefined;
};

/** A message with one button that opens the Mini App at `url` (plain message when url is null). */
export async function sendMessageWithButton(chatId: string | number, text: string, buttonText: string, url: string | null, extra: Row[] = []): Promise<void> {
  await callTelegram('sendMessage', { chat_id: chatId, text, reply_markup: webAppKeyboard(buttonText, url, extra) });
}

export type BotMessageKind = 'start' | 'direct' | 'broadcast' | 'price_drop' | 'user_text';

export interface SendResult {
  ok: boolean;
  blocked: boolean;
  error?: string;
  retryAfter?: number;
}

/**
 * Sends one message to one user from the bot and writes it to BotMessage, so
 * the admin panel shows every message a user got. A 403 ("bot was blocked by
 * the user") marks the user as blocked; the next /start clears it.
 */
export async function sendToUser(
  user: { id: string; telegramId: string | null },
  text: string,
  opts: { kind: BotMessageKind; buttonText?: string | null; productId?: string; broadcastId?: string; extra?: Row[] },
): Promise<SendResult> {
  if (!user.telegramId) return { ok: false, blocked: false, error: 'no telegram id' };
  const url = opts.buttonText ? miniappLink(opts.productId) : null;
  let result: SendResult;
  try {
    await sendMessageWithButton(user.telegramId, text, opts.buttonText ?? '', url, opts.extra);
    result = { ok: true, blocked: false };
  } catch (e) {
    const tg = e instanceof TelegramApiError ? e : null;
    result = { ok: false, blocked: tg?.code === 403, error: tg?.description ?? (e as Error).message, retryAfter: tg?.retryAfter };
  }
  if (result.retryAfter) return result; // too fast: the caller tries this user again, nothing to record yet
  await prisma.botMessage.create({
    data: {
      userId: user.id,
      direction: 'out',
      kind: opts.kind,
      text,
      ok: result.ok,
      error: result.error?.slice(0, 300) ?? null,
      broadcastId: opts.broadcastId ?? null,
    },
  });
  if (result.blocked) await prisma.user.update({ where: { id: user.id }, data: { botBlockedAt: new Date() } });
  return result;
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

/** The /start reply. Change the words here; the button always opens the Mini App. */
export const startText = (firstName?: string | null) =>
  `Assalomu alaykum${firstName ? `, ${firstName}` : ''}!\n\n` +
  "ArzonBor Namangandagi do'konlar narxini solishtiradi: kerakli mahsulot qaysi do'konda arzonroq ekanini bir joyda ko'rasiz.\n\n" +
  'Boshlash uchun pastdagi tugmani bosing.';
export const START_BUTTON = "ArzonBor'ni ochish";

interface TelegramFrom {
  id: number;
  first_name: string;
  last_name?: string;
  username?: string;
  language_code?: string;
}

export interface TelegramUpdate {
  update_id: number;
  message?: {
    chat: { id: number; type?: string };
    from?: TelegramFrom;
    text?: string;
    contact?: { phone_number: string; user_id?: number };
  };
  /** Sent when a user blocks (status "kicked") or unblocks the bot. */
  my_chat_member?: {
    chat: { id: number; type?: string };
    from: TelegramFrom;
    new_chat_member: { status: string };
  };
}

/** Finds or creates the user behind a bot chat, keeping name/username fresh. */
async function upsertFromTelegram(from: TelegramFrom, extra: Record<string, unknown> = {}) {
  return prisma.user.upsert({
    where: { telegramId: String(from.id) },
    create: {
      telegramId: String(from.id),
      firstName: from.first_name,
      lastName: from.last_name ?? null,
      username: from.username ?? null,
      languageCode: from.language_code ?? null,
      ...extra,
    },
    update: {
      firstName: from.first_name,
      lastName: from.last_name ?? null,
      username: from.username ?? null,
      ...extra,
    },
  });
}

async function handleStart(message: NonNullable<TelegramUpdate['message']>): Promise<void> {
  const { from, chat } = message;
  if (!from) {
    await sendMessageWithButton(chat.id, startText(), START_BUTTON, miniappLink());
    return;
  }
  // "/start abc" comes from a t.me/<bot>?start=abc link: keep the first one as where they came from.
  const payload = message.text?.split(/\s+/)[1]?.slice(0, 64) || null;
  // "/start login_<nonce>": someone signing in to the Mini App in a browser (auth/codeLogin.ts).
  const loginNonce = nonceFromStartPayload(payload);
  if (loginNonce) {
    const code = newCode();
    await upsertFromTelegram(from, {
      botBlockedAt: null,
      otpCode: storedCode(loginNonce, code),
      otpExpiresAt: new Date(Date.now() + CODE_TTL_MS),
    });
    await sendMessage(chat.id, codeMessage(code));
    return;
  }
  const existing = await prisma.user.findUnique({
    where: { telegramId: String(from.id) },
    select: { botStartedAt: true, startParam: true },
  });
  const user = await upsertFromTelegram(from, {
    botBlockedAt: null,
    ...(existing?.botStartedAt ? {} : { botStartedAt: new Date() }),
    ...(payload && !existing?.startParam ? { startParam: payload } : {}),
  });
  // Second row: "Yordam" opens the support bot, once it is set up.
  const support = await supportUsername();
  await sendToUser(user, startText(from.first_name), {
    kind: 'start',
    buttonText: START_BUTTON,
    extra: support ? [[{ text: 'Yordam', url: `https://t.me/${support}` }]] : [],
  });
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
  await upsertFromTelegram(from, { phone });
  await callTelegram('sendMessage', {
    chat_id: message.chat.id,
    text: `Raqamingiz tasdiqlandi: ${phone}`,
    reply_markup: { remove_keyboard: true },
  });
}

/** Whatever else a user writes to the bot is kept for the admin panel. No reply yet. */
async function handleUserText(message: NonNullable<TelegramUpdate['message']>): Promise<void> {
  const { from, text } = message;
  if (!from || !text) return;
  if (message.chat.type && message.chat.type !== 'private') return;
  const user = await upsertFromTelegram(from);
  await prisma.botMessage.create({
    data: { userId: user.id, direction: 'in', kind: 'user_text', text: text.slice(0, 4000) },
  });
}

export async function handleUpdate(update: TelegramUpdate): Promise<void> {
  const member = update.my_chat_member;
  if (member) {
    if (member.chat.type !== 'private') return;
    const status = member.new_chat_member.status;
    if (status === 'kicked') await upsertFromTelegram(member.from, { botBlockedAt: new Date() });
    else if (status === 'member') await upsertFromTelegram(member.from, { botBlockedAt: null });
    return;
  }
  const message = update.message;
  if (!message) return;
  if (message.contact) {
    await handleContact(message);
    return;
  }
  if (message.text?.startsWith('/start')) {
    await handleStart(message);
    return;
  }
  if (message.text) await handleUserText(message);
}

export async function setWebhook(url: string): Promise<void> {
  await callTelegram('setWebhook', {
    url,
    secret_token: env.telegramWebhookSecret || undefined,
    // my_chat_member tells us when someone blocks the bot.
    allowed_updates: ['message', 'my_chat_member'],
  });
}

let mainUsername: string | null = null;
/** The main bot's @username (for sign-in links), cached after the first ask. */
export async function botUsername(): Promise<string | null> {
  if (mainUsername) return mainUsername;
  try {
    const me = await callTelegram<{ username?: string }>('getMe', {});
    mainUsername = me.username ?? null;
  } catch {
    mainUsername = null;
  }
  return mainUsername;
}
