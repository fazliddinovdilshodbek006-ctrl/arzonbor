import { createHmac } from 'node:crypto';

export interface TelegramInitDataUser {
  id: number;
  first_name: string;
  last_name?: string;
  language_code?: string;
}

/**
 * Verifies Telegram WebApp initData per
 * https://core.telegram.org/bots/webapps#validating-data-received-via-the-mini-app
 * Returns the parsed user if the HMAC signature checks out, otherwise null.
 */
export function verifyTelegramInitData(
  initData: string,
  botToken: string,
): TelegramInitDataUser | null {
  if (!botToken) return null;

  const params = new URLSearchParams(initData);
  const hash = params.get('hash');
  if (!hash) return null;
  params.delete('hash');

  const dataCheckString = [...params.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([key, value]) => `${key}=${value}`)
    .join('\n');

  const secretKey = createHmac('sha256', 'WebAppData').update(botToken).digest();
  const computedHash = createHmac('sha256', secretKey).update(dataCheckString).digest('hex');

  if (computedHash !== hash) return null;

  const userJson = params.get('user');
  if (!userJson) return null;

  try {
    return JSON.parse(userJson) as TelegramInitDataUser;
  } catch {
    return null;
  }
}

