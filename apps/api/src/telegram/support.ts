import { createHmac, timingSafeEqual } from 'node:crypto';
import { env } from '../env.js';
import { prisma } from '../db.js';
import { TelegramApiError } from './errors.js';
import { decide } from './supportAi.js';

/**
 * The separate support bot. Users write to it; every message is saved
 * (admin "Foydalanuvchilar → Yordam") and copied to the admins' own Telegram
 * chats. An admin answers from the panel, or by replying to the copy in
 * Telegram; the bot sends the answer back to the user.
 *
 * Admins connect their chat once by sending "/ulash <code>" to the support
 * bot (the code is shown on the panel's Yordam page).
 */

async function call<T>(method: string, params: Record<string, unknown>): Promise<T> {
  const res = await fetch(`https://api.telegram.org/bot${env.supportBotToken}/${method}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(params),
  });
  const body = (await res.json()) as { ok: boolean; description?: string; error_code?: number; result: T };
  if (!body.ok) throw new TelegramApiError(method, body.error_code ?? res.status, body.description ?? res.statusText);
  return body.result;
}

export const supportEnabled = () => Boolean(env.supportBotToken);

/** The webhook secret, derived from the main secret so no extra setting is needed. */
export function supportWebhookSecret(): string {
  return createHmac('sha256', env.telegramWebhookSecret || env.jwtSecret).update('support-bot').digest('hex').slice(0, 48);
}

export function supportSecretMatches(received: unknown): boolean {
  if (typeof received !== 'string') return false;
  const a = Buffer.from(received);
  const b = Buffer.from(supportWebhookSecret());
  return a.length === b.length && timingSafeEqual(a, b);
}

/** The code an admin sends as "/ulash <code>"; changes if JWT_SECRET changes. */
export function supportConnectCode(): string {
  const n = parseInt(createHmac('sha256', env.jwtSecret).update('support-admin').digest('hex').slice(0, 8), 16);
  return String(n % 1_000_000).padStart(6, '0');
}

const ADMIN_KEY = 'supportAdminChats';

export async function adminChats(): Promise<string[]> {
  const row = await prisma.appSetting.findUnique({ where: { key: ADMIN_KEY } });
  return row ? row.value.split(',').filter(Boolean) : [];
}

async function addAdminChat(chatId: string): Promise<void> {
  const chats = new Set(await adminChats());
  chats.add(chatId);
  const value = [...chats].join(',');
  await prisma.appSetting.upsert({ where: { key: ADMIN_KEY }, create: { key: ADMIN_KEY, value }, update: { value } });
}

/** Sends a plain message to every connected admin chat; returns how many got it. */
export async function sendToAdmins(text: string): Promise<number> {
  let sent = 0;
  for (const chat of await adminChats()) {
    try {
      await call('sendMessage', { chat_id: chat, text: text.slice(0, 4000) });
      sent += 1;
    } catch {
      /* blocked or gone */
    }
  }
  return sent;
}

let username: string | null = null;
/** The support bot's @username (for the main bot's "Yordam" button), cached. */
export async function supportUsername(): Promise<string | null> {
  if (!supportEnabled()) return null;
  if (username) return username;
  try {
    const me = await call<{ username?: string }>('getMe', {});
    username = me.username ?? null;
  } catch {
    username = null;
  }
  return username;
}

let webhookChecked = false;
/** Points the support bot at this API once per server start; cheap when already set. */
export async function ensureSupportWebhook(log?: { warn: (o: object, m: string) => void }): Promise<boolean> {
  if (!supportEnabled()) return false;
  const url = `${env.apiPublicUrl}/telegram/support-webhook`;
  try {
    const info = await call<{ url: string }>('getWebhookInfo', {});
    if (info.url !== url) {
      await call('setWebhook', { url, secret_token: supportWebhookSecret(), allowed_updates: ['message'] });
      await call('setMyCommands', { commands: [{ command: 'start', description: 'Boshlash' }] });
    }
    webhookChecked = true;
    return true;
  } catch (err) {
    log?.warn({ err: (err as Error).message }, 'support webhook setup failed');
    return false;
  }
}
export const supportWebhookChecked = () => webhookChecked;

interface From {
  id: number;
  first_name: string;
  last_name?: string;
  username?: string;
  language_code?: string;
}

export interface SupportUpdate {
  update_id: number;
  message?: {
    message_id: number;
    chat: { id: number; type?: string };
    from?: From;
    text?: string;
    caption?: string;
    photo?: unknown[];
    voice?: unknown;
    video?: unknown;
    document?: unknown;
    sticker?: unknown;
    location?: unknown;
    reply_to_message?: { message_id: number };
  };
}

const GREETING =
  "Assalomu alaykum! Bu ArzonBor yordam boti.\n\nSavol, taklif yoki xatoni shu yerga yozing. Javobimiz shu chatga keladi.";
const THANKS = 'Xabaringiz qabul qilindi. Tez orada javob beramiz.';

const display = (f: From) => [f.first_name, f.last_name].filter(Boolean).join(' ') + (f.username ? ` (@${f.username})` : '');

function describe(m: NonNullable<SupportUpdate['message']>): string {
  const body = m.text ?? m.caption ?? '';
  const kind = m.photo ? '[rasm]' : m.voice ? '[ovozli xabar]' : m.video ? '[video]' : m.document ? '[fayl]' : m.sticker ? '[stiker]' : m.location ? '[joylashuv]' : '';
  return [kind, body].filter(Boolean).join(' ').slice(0, 4000) || '[xabar]';
}

/** Sends an answer to a user through the support bot and saves it. */
export async function sendSupportReply(user: { id: string | null; telegramId: string }, text: string): Promise<void> {
  await call('sendMessage', { chat_id: user.telegramId, text });
  await prisma.supportMessage.create({
    data: { userId: user.id, telegramId: user.telegramId, direction: 'out', text, readAt: new Date() },
  });
}

async function handleAdminReply(m: NonNullable<SupportUpdate['message']>): Promise<boolean> {
  const replyTo = m.reply_to_message?.message_id;
  if (!replyTo) return false;
  const original = await prisma.supportMessage.findFirst({
    where: { direction: 'in', forwards: { contains: `${m.chat.id}:${replyTo}` } },
    orderBy: { createdAt: 'desc' },
  });
  if (!original) return false;
  const text = (m.text ?? m.caption ?? '').trim();
  if (!text) {
    await call('sendMessage', { chat_id: m.chat.id, text: 'Hozircha faqat matnli javob yuboriladi.' });
    return true;
  }
  try {
    await sendSupportReply({ id: original.userId, telegramId: original.telegramId }, text);
    await prisma.supportMessage.updateMany({ where: { telegramId: original.telegramId, direction: 'in', readAt: null }, data: { readAt: new Date() } });
    await call('sendMessage', { chat_id: m.chat.id, text: 'Javob yuborildi.', reply_to_message_id: m.message_id });
  } catch (e) {
    const blocked = e instanceof TelegramApiError && e.code === 403;
    await call('sendMessage', { chat_id: m.chat.id, text: blocked ? 'Yuborilmadi: foydalanuvchi botni bloklagan.' : 'Yuborilmadi, qayta urinib ko\'ring.' });
  }
  return true;
}

export async function handleSupportUpdate(update: SupportUpdate): Promise<void> {
  const m = update.message;
  if (!m?.from || (m.chat.type && m.chat.type !== 'private')) return;
  const chatId = String(m.chat.id);
  const text = (m.text ?? '').trim();

  if (/^\/ulash\b/.test(text)) {
    const code = text.split(/\s+/)[1] ?? '';
    if (code === supportConnectCode()) {
      await addAdminChat(chatId);
      await call('sendMessage', { chat_id: m.chat.id, text: "Ulandi. Endi foydalanuvchilar yozgan xabarlar shu yerga keladi. Javob berish uchun xabarga reply qiling." });
    } else {
      await call('sendMessage', { chat_id: m.chat.id, text: "Kod noto'g'ri. Kodni admin paneldagi Yordam sahifasidan oling." });
    }
    return;
  }

  const admins = await adminChats();
  if (admins.includes(chatId)) {
    if (await handleAdminReply(m)) return;
    if (text.startsWith('/start')) {
      await call('sendMessage', { chat_id: m.chat.id, text: 'Siz admin sifatida ulangansiz. Foydalanuvchiga javob berish uchun uning xabariga reply qiling.' });
      return;
    }
    // An admin writing normally is treated like any user (handy for testing).
  }

  const user = await prisma.user.upsert({
    where: { telegramId: chatId },
    create: { telegramId: chatId, firstName: m.from.first_name, lastName: m.from.last_name ?? null, username: m.from.username ?? null, languageCode: m.from.language_code ?? null },
    update: { firstName: m.from.first_name, lastName: m.from.last_name ?? null, username: m.from.username ?? null },
    select: { id: true },
  });

  if (text.startsWith('/start')) {
    await call('sendMessage', { chat_id: m.chat.id, text: GREETING });
    return;
  }

  const saved = await prisma.supportMessage.create({
    data: { userId: user.id, telegramId: chatId, direction: 'in', text: describe(m) },
  });

  // The AI answers first. It stays out when the team answered this person in
  // the last 12 hours (a person is already on it) and for photos or voice,
  // which it can't read; then the message goes straight to the team.
  const teamRecently = await prisma.supportMessage.findFirst({
    where: { telegramId: chatId, direction: 'out', byAi: false, createdAt: { gte: new Date(Date.now() - 12 * 3600_000) } },
    select: { id: true },
  });
  let decision = null;
  if (!teamRecently && (m.text || m.caption) && !m.photo && !m.voice && !m.video && !m.document) {
    const history = await prisma.supportMessage.findMany({
      where: { telegramId: chatId },
      orderBy: { createdAt: 'desc' },
      take: 10,
      select: { direction: true, text: true },
    });
    decision = await decide(history.reverse());
  }

  if (decision && !decision.escalate) {
    await call('sendMessage', { chat_id: m.chat.id, text: decision.reply });
    await prisma.$transaction([
      prisma.supportMessage.update({ where: { id: saved.id }, data: { topic: decision.topic, readAt: new Date() } }),
      prisma.supportMessage.create({
        data: { userId: user.id, telegramId: chatId, direction: 'out', text: decision.reply, byAi: true, topic: decision.topic, readAt: new Date() },
      }),
    ]);
    return;
  }

  // To the team: copy to every connected admin chat, a header with who wrote, then the message itself.
  const forwards: string[] = [];
  for (const admin of admins) {
    try {
      const head = await call<{ message_id: number }>('sendMessage', {
        chat_id: admin,
        text: `${display(m.from)} yozdi${decision ? ' (AI o\'zi javob bermadi)' : ''}:`,
      });
      const copy = await call<{ message_id: number }>('copyMessage', { chat_id: admin, from_chat_id: m.chat.id, message_id: m.message_id });
      forwards.push(`${admin}:${head.message_id}`, `${admin}:${copy.message_id}`);
    } catch {
      /* that admin blocked the bot; the panel still has the message */
    }
  }
  await prisma.supportMessage.update({
    where: { id: saved.id },
    data: { escalated: true, topic: decision?.topic ?? null, forwards: forwards.length ? forwards.join(',') : null },
  });

  if (decision) {
    await call('sendMessage', { chat_id: m.chat.id, text: decision.reply });
    await prisma.supportMessage.create({
      data: { userId: user.id, telegramId: chatId, direction: 'out', text: decision.reply, byAi: true, topic: decision.topic, readAt: new Date() },
    });
    return;
  }
  if (teamRecently) return; // a person is already answering: no automatic line
  // AI off or failed: thank them once per hour at most, so a burst of messages gets one reply.
  const recent = await prisma.supportMessage.count({
    where: { telegramId: chatId, direction: 'in', createdAt: { gte: new Date(Date.now() - 3600_000) } },
  });
  if (recent <= 1) await call('sendMessage', { chat_id: m.chat.id, text: THANKS });
}
