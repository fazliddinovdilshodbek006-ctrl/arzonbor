function required(name: string, fallback?: string): string {
  const value = process.env[name] ?? fallback;
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

// These defaults are public (they're in the repo), so they are only good for
// local development.
const DEFAULT_JWT_SECRET = 'dev-secret-change-me';
// Also public: the sample value from .env.example.
const PUBLIC_JWT_SECRETS = new Set([DEFAULT_JWT_SECRET, 'change-me-dev-secret']);
const DEFAULT_ADMIN_PASSWORD = 'change-me';
const isProduction = process.env.NODE_ENV === 'production' || Boolean(process.env.VERCEL);

const jwtSecret = required('JWT_SECRET', DEFAULT_JWT_SECRET);
const adminPassword = process.env.ADMIN_PASSWORD ?? DEFAULT_ADMIN_PASSWORD;

export const env = {
  port: Number(process.env.PORT ?? 4000),
  jwtSecret,
  telegramBotToken: process.env.TELEGRAM_BOT_TOKEN ?? '',
  telegramWebhookSecret: process.env.TELEGRAM_WEBHOOK_SECRET ?? '',
  // The separate support bot (made in @BotFather). Empty = support bot off.
  supportBotToken: process.env.SUPPORT_BOT_TOKEN ?? '',
  // Free key from https://aistudio.google.com/apikey: the support bot's AI answers. Empty = every message goes to the team.
  geminiApiKey: process.env.GEMINI_API_KEY ?? '',
  apiPublicUrl: (process.env.API_PUBLIC_URL ?? 'https://arzonbor-api.vercel.app').replace(/\/$/, ''),
  // The bot's "open" buttons. Telegram only takes https links; on Jan 1 2027 this
  // held an email by mistake and every /start reply failed, so anything that
  // isn't an https address falls back to the live Mini App.
  miniappUrl: /^https:\/\/[^\s@]+$/.test(process.env.MINIAPP_URL ?? '')
    ? (process.env.MINIAPP_URL as string).replace(/\/$/, '')
    : process.env.VERCEL || process.env.NODE_ENV === 'production'
      ? 'https://arzonbor-miniapp.vercel.app'
      : '',
  adminEmail: process.env.ADMIN_EMAIL ?? 'admin@arzonbor.uz',
  adminPassword,
  isProduction,
  // With the public default secret anyone could forge an admin token, and with
  // the default password anyone could log in. In production, admin access is
  // switched off until real values are set in the server's environment.
  adminSecretsAreSafe:
    !isProduction ||
    (!PUBLIC_JWT_SECRETS.has(jwtSecret) && jwtSecret.length >= 16 && adminPassword !== DEFAULT_ADMIN_PASSWORD && adminPassword.length > 0),
  // The old typed-phone + code login can't prove the number is yours. Never in
  // production; locally only when explicitly switched on.
  devPhoneLoginAllowed: !isProduction && process.env.ALLOW_DEV_PHONE_LOGIN === 'true',
};

if (!env.adminSecretsAreSafe) {
  console.error(
    'SECURITY: JWT_SECRET (16+ chars) and ADMIN_PASSWORD (not the default) must be set — admin access is disabled until they are.',
  );
}
