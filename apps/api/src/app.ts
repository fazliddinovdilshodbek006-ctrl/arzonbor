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
import { registerAdminRoutes } from './routes/admin.js';
import { env } from './env.js';

export async function buildApp() {
  const app = Fastify({ logger: true });

  // Only our own apps may call the API from a browser. (This doesn't stop
  // scripts — guardData does that — but it stops other websites from
  // quietly using our API through their visitors.)
  const allowedOrigins = new Set(
    [
      env.miniappUrl,
      process.env.ADMIN_URL,
      'https://arzonbor-miniapp.vercel.app',
      'https://arzonbor-admin.vercel.app',
    ]
      .filter(Boolean)
      .map((u) => new URL(u as string).origin),
  );
  await app.register(cors, {
    origin: (origin, cb) => {
      const ok =
        !origin || // same-origin / server-to-server / Telegram webhook
        allowedOrigins.has(origin) ||
        (process.env.NODE_ENV !== 'production' && /^http:\/\/localhost(:\d+)?$/.test(origin));
      cb(null, ok);
    },
  });

  app.get('/health', async () => ({ ok: true }));

  await registerRegionRoutes(app);
  await registerStoreRoutes(app);
  await registerProductRoutes(app);
  await registerPriceRoutes(app);
  await registerCartRoutes(app);
  await registerAuthRoutes(app);
  await registerStatsRoutes(app);
  await registerTelegramRoutes(app);
  await registerAdminRoutes(app);

  return app;
}
