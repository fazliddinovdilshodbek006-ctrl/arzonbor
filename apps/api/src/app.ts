import Fastify from 'fastify';
import cors from '@fastify/cors';
import { registerRegionRoutes } from './routes/regions.js';
import { registerStoreRoutes } from './routes/stores.js';
import { registerProductRoutes } from './routes/products.js';
import { registerPriceRoutes } from './routes/prices.js';
import { registerCartRoutes } from './routes/cart.js';
import { registerAuthRoutes } from './routes/auth.js';
import { registerStatsRoutes } from './routes/stats.js';
import { registerTelegramRoutes } from './routes/telegram.js';
import { registerDictionaryRoutes } from './routes/dictionary.js';
import { registerImportRoutes } from './routes/import.js';
import { registerRateLimit } from './auth/rateLimit.js';
import { registerPartnerRoutes } from './routes/partner.js';
import { registerPartnerAdminRoutes } from './routes/partnerAdmin.js';
import { registerYesposRoutes } from './routes/yespos.js';
import { registerWatchRoutes } from './routes/watches.js';
import { registerPublicCache } from './publicCache.js';
import { registerEventRoutes } from './routes/events.js';
import { registerMonitorRoutes } from './routes/monitor.js';
import { registerSupportRoutes } from './routes/support.js';
import { ensureSupportWebhook } from './telegram/support.js';

export async function buildApp() {
  const app = Fastify({ logger: true });

  // maxAge: the browser asks "may I call this?" (OPTIONS) once a day, not
  // before every request — each of those questions was a full trip to the server.
  await app.register(cors, { origin: true, maxAge: 86400 });
  registerPublicCache(app);
  await registerRateLimit(app);

  app.get('/health', async () => ({ ok: true }));

  await registerRegionRoutes(app);
  await registerStoreRoutes(app);
  await registerProductRoutes(app);
  await registerPriceRoutes(app);
  await registerCartRoutes(app);
  await registerAuthRoutes(app);
  await registerPartnerRoutes(app);
  await registerPartnerAdminRoutes(app);
  await registerStatsRoutes(app);
  await registerTelegramRoutes(app);
  await registerDictionaryRoutes(app);
  await registerImportRoutes(app);
  await registerYesposRoutes(app);
  await registerWatchRoutes(app);
  await registerEventRoutes(app);
  await registerMonitorRoutes(app);
  await registerSupportRoutes(app);
  // Points the support bot at this API (once per server start, no-op when SUPPORT_BOT_TOKEN is empty).
  void ensureSupportWebhook(app.log);

  return app;
}
