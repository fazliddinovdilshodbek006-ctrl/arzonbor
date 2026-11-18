import { setWebhook } from '../src/telegram/bot.js';

const url = process.argv[2];
if (!url) {
  console.error('Usage: tsx scripts/set-webhook.ts <webhook-url>');
  process.exit(1);
}

await setWebhook(url);
console.log('Webhook set to', url);
