import { randomBytes, randomInt } from 'node:crypto';

/**
 * Signing in outside Telegram (the Mini App opened in a browser) with a code
 * that arrives in Telegram (David, 1 Jan 2027):
 *
 * 1. The page asks POST /auth/code/start for a link t.me/<bot>?start=login_<nonce>.
 * 2. The person opens it and presses Start; the bot sends them a 6-digit code
 *    and keeps `L:<nonce>:<code>` on their account for 5 minutes.
 * 3. They type the code on the page; POST /auth/code/verify signs them in.
 *
 * The code only ever goes to the Telegram account that pressed Start, so a
 * link passed around can't sign anyone in without that person handing over
 * the code. Attempts are rate-limited per IP.
 */
export const LOGIN_PREFIX = 'login_';
export const CODE_TTL_MS = 5 * 60 * 1000;
const NONCE = /^[A-Za-z0-9_-]{20,40}$/;

export function newNonce(): string {
  return randomBytes(18).toString('base64url'); // 24 characters
}

/** The nonce from a "/start login_<nonce>" payload, or null for any other payload. */
export function nonceFromStartPayload(payload: string | null | undefined): string | null {
  if (!payload?.startsWith(LOGIN_PREFIX)) return null;
  const nonce = payload.slice(LOGIN_PREFIX.length);
  return NONCE.test(nonce) ? nonce : null;
}

export function isNonce(value: unknown): value is string {
  return typeof value === 'string' && NONCE.test(value);
}

export function newCode(): string {
  return String(randomInt(100000, 1000000));
}

/** What is stored in User.otpCode while a code waits. */
export const storedCode = (nonce: string, code: string) => `L:${nonce}:${code}`;

export const codeMessage = (code: string) =>
  `ArzonBor'ga kirish kodi: ${code}\n\n` +
  "Kodni faqat o'zingiz ochgan ArzonBor sahifasiga yozing va hech kimga bermang. " +
  "Agar kirishni siz so'ramagan bo'lsangiz, bu xabarga e'tibor bermang.\n\nKod 5 daqiqa amal qiladi.";
