import type { FastifyInstance } from 'fastify';

/**
 * Lets Vercel's CDN keep copies of the answers every shopper gets the same
 * (stores, product lists, prices), so most Mini App requests are answered
 * from a server near the shopper: no trip to the US, no cold start, no
 * database wake-up.
 *
 * - Only GET requests without an Authorization header (admin and personal
 *   requests are never cached; the CDN also skips them on its own).
 * - Fresh for `seconds`, then the old copy is still served for up to 10
 *   minutes while a new one is fetched in the background. Prices change at
 *   most once an hour (store syncs), so a minute of delay is invisible.
 */
const RULES: Array<{ test: RegExp; seconds: number }> = [
  { test: /^\/regions$/, seconds: 3600 },
  { test: /^\/stores$/, seconds: 120 },
  { test: /^\/products\/category-counts$/, seconds: 300 },
  { test: /^\/products\/[^/]+\/alternatives$/, seconds: 300 },
  { test: /^\/products\/[^/]+\/(prices|price-history)$/, seconds: 60 },
  { test: /^\/products\/search$/, seconds: 60 },
  { test: /^\/products$/, seconds: 60 },
];

const STALE_SECONDS = 600;

export function cacheSecondsFor(method: string, url: string, hasAuth: boolean): number | null {
  if (method !== 'GET' || hasAuth) return null;
  const path = url.split('?')[0];
  if (path === '/products/admin-list' || path === '/products/review') return null;
  return RULES.find((r) => r.test.test(path))?.seconds ?? null;
}

export function registerPublicCache(app: FastifyInstance) {
  app.addHook('onSend', async (req, reply, payload) => {
    const seconds = cacheSecondsFor(req.method, req.url, Boolean(req.headers.authorization));
    if (seconds && reply.statusCode === 200 && !reply.hasHeader('cache-control')) {
      reply.header('Cache-Control', `public, max-age=0, s-maxage=${seconds}, stale-while-revalidate=${STALE_SECONDS}`);
      reply.header('Vary', 'Origin, Authorization');
    }
    return payload;
  });
}
