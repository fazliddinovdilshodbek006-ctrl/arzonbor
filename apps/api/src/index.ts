import Fastify from 'fastify';
import cors from '@fastify/cors';
import { env } from './env.js';
import { registerRegionRoutes } from './routes/regions.js';
import { registerStoreRoutes } from './routes/stores.js';
import { registerProductRoutes } from './routes/products.js';
import { registerPriceRoutes } from './routes/prices.js';
import { registerCartRoutes } from './routes/cart.js';
import { registerAuthRoutes } from './routes/auth.js';
import { registerStatsRoutes } from './routes/stats.js';

const app = Fastify({ logger: true });

await app.register(cors, { origin: true });

app.get('/health', async () => ({ ok: true }));

await registerRegionRoutes(app);
await registerStoreRoutes(app);
await registerProductRoutes(app);
await registerPriceRoutes(app);
await registerCartRoutes(app);
await registerAuthRoutes(app);
await registerStatsRoutes(app);

app.listen({ port: env.port, host: '0.0.0.0' }).catch((err) => {
  app.log.error(err);
  process.exit(1);
});
