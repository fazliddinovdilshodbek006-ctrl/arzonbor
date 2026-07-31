function required(name: string, fallback?: string): string {
  const value = process.env[name] ?? fallback;
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

export const env = {
  port: Number(process.env.PORT ?? 4000),
  jwtSecret: required('JWT_SECRET', 'dev-secret-change-me'),
  telegramBotToken: process.env.TELEGRAM_BOT_TOKEN ?? '',
  telegramWebhookSecret: process.env.TELEGRAM_WEBHOOK_SECRET ?? '',
  miniappUrl: process.env.MINIAPP_URL ?? '',
  adminEmail: process.env.ADMIN_EMAIL ?? 'admin@arzonbor.uz',
  adminPassword: process.env.ADMIN_PASSWORD ?? 'change-me',
};
