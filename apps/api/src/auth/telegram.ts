import { createHmac, timingSafeEqual } from 'node:crypto';

export interface TelegramInitDataUser {
  id: number;
  first_name: string;
  last_name?: string;
  username?: string;
  language_code?: string;
}

export interface TelegramSharedContact {
  phone_number: string;
  first_name?: string;
  last_name?: string;
  user_id?: number;
}

/** initData older than this is rejected, so a leaked string can't be replayed forever. */
const MAX_AGE_SECONDS = 24 * 60 * 60;

/**
 * Checks the HMAC signature Telegram puts on Mini App data (initData, and the
 * signed response of WebApp.requestContact) per
 * https://core.telegram.org/bots/webapps#validating-data-received-via-the-mini-app
 * Returns the parsed key/value pairs when the signature is valid and fresh.
 */
export function verifyTelegramSignedData(raw: string, botToken: string): URLSearchParams | null {
  if (!botToken || !raw) return null;

  const params = new URLSearchParams(raw);
  const hash = params.get('hash');
  if (!hash) return null;
  params.delete('hash');

  const dataCheckString = [...params.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([key, value]) => `${key}=${value}`)
    .join('\n');

  const secretKey = createHmac('sha256', 'WebAppData').update(botToken).digest();
  const computedHash = createHmac('sha256', secretKey).update(dataCheckString).digest('hex');

  const a = Buffer.from(computedHash, 'hex');
  const b = Buffer.from(hash, 'hex');
  if (a.length !== b.length || !timingSafeEqual(a, b)) return null;

  const authDate = Number(params.get('auth_date'));
  if (!authDate || Date.now() / 1000 - authDate > MAX_AGE_SECONDS) return null;

  return params;
}

/** Returns the Telegram user from initData if the signature checks out, otherwise null. */
export function verifyTelegramInitData(initData: string, botToken: string): TelegramInitDataUser | null {
  const params = verifyTelegramSignedData(initData, botToken);
  const userJson = params?.get('user');
  if (!userJson) return null;
  try {
    return JSON.parse(userJson) as TelegramInitDataUser;
  } catch {
    return null;
  }
}

/** Returns the contact from a signed WebApp.requestContact response, otherwise null. */
export function verifyTelegramContact(raw: string, botToken: string): TelegramSharedContact | null {
  const params = verifyTelegramSignedData(raw, botToken);
  const contactJson = params?.get('contact');
  if (!contactJson) return null;
  try {
    return JSON.parse(contactJson) as TelegramSharedContact;
  } catch {
    return null;
  }
}

/** Telegram sends numbers without "+" (e.g. "998901234567"); store them in one shape. */
export function normalizePhone(phone: string): string {
  const digits = phone.replace(/\D/g, '');
  return `+${digits}`;
}
