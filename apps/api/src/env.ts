function required(name: string, fallback?: string): string {
  const value = process.env[name] ?? fallback;
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

const DEFAULT_JWT_SECRET = 'dev-secret-change-me';
const DEFAULT_ADMIN_PASSWORD = 'change-me';
const isProduction = process.env.NODE_ENV === 'production';

export const env = {
  port: Number(process.env.PORT ?? 4000),
  jwtSecret: required('JWT_SECRET', DEFAULT_JWT_SECRET),
  telegramBotToken: process.env.TELEGRAM_BOT_TOKEN ?? '',
  telegramWebhookSecret: process.env.TELEGRAM_WEBHOOK_SECRET ?? '',
  miniappUrl: process.env.MINIAPP_URL ?? '',
  adminEmail: process.env.ADMIN_EMAIL ?? 'admin@arzonbor.uz',
  adminPassword: process.env.ADMIN_PASSWORD ?? DEFAULT_ADMIN_PASSWORD,
  // In production the default secret/password are public (they're in the
  // repo), so anyone could forge an admin token or log in. Admin access is
  // switched off until real values are set in the server's environment.
  secretsAreSafe:
    !isProduction ||
    ((process.env.JWT_SECRET ?? DEFAULT_JWT_SECRET) !== DEFAULT_JWT_SECRET &&
      (process.env.ADMIN_PASSWORD ?? DEFAULT_ADMIN_PASSWORD) !== DEFAULT_ADMIN_PASSWORD &&
      (process.env.JWT_SECRET ?? '').length >= 24),
};

if (!env.secretsAreSafe) {
  console.error('SECURITY: JWT_SECRET (24+ chars) and ADMIN_PASSWORD must be set — admin access is disabled until they are.');
}
