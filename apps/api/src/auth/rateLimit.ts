import type { FastifyInstance, FastifyRequest } from 'fastify';
import rateLimit from '@fastify/rate-limit';
import { isAdminRequest, tokenPayload } from './middleware.js';

/**
 * Limits how many requests one person can make per minute, so a script can't
 * pull the whole price database quickly or flood the database.
 *
 * Counters live in the memory of each server instance (no extra database
 * work per request). On Vercel several instances may run at once, so the real
 * limit is somewhat higher than these numbers — this is a brake, not a wall.
 *
 * Normal use of the Mini App stays far below these numbers.
 */
export const LIMITS = {
  /** Signed-in Mini App user (counted per account). */
  userPerMinute: 120,
  /** No token: counted per IP. Higher, because many phones share one mobile-operator IP. */
  ipPerMinute: 300,
  /** Admin login attempts per IP. */
  adminLoginPer15Minutes: 10,
  /** Browser sign-in code attempts per IP (a 6-digit code, valid 5 minutes). */
  codeLoginPer15Minutes: 10,
};

/** The visitor's IP. On Vercel the platform sets x-real-ip / x-forwarded-for itself. */
export function clientIp(req: FastifyRequest): string {
  const real = req.headers['x-real-ip'];
  if (typeof real === 'string' && real) return real.trim();
  const forwarded = req.headers['x-forwarded-for'];
  if (typeof forwarded === 'string' && forwarded) return forwarded.split(',')[0].trim();
  return req.ip;
}

export async function registerRateLimit(app: FastifyInstance) {
  await app.register(rateLimit, {
    global: true,
    timeWindow: '1 minute',
    keyGenerator: (req) => {
      if (isAdminRequest(req)) return 'admin';
      const payload = tokenPayload(req);
      return payload?.kind === 'user' ? `u:${payload.userId}` : `ip:${clientIp(req)}`;
    },
    max: (_req, key) => (key === 'admin' ? 5000 : key.startsWith('u:') ? LIMITS.userPerMinute : LIMITS.ipPerMinute),
    // Telegram's own servers call the webhook; it has its own secret check.
    allowList: (req) => req.url === '/health' || req.url.startsWith('/telegram/webhook'),
    errorResponseBuilder: (_req, context) => ({
      statusCode: 429,
      error: "Juda ko'p so'rov. Birozdan keyin qayta urinib ko'ring.",
      retryAfter: context.after,
    }),
  });
}

/** Route option for the admin login: few attempts per IP, so the password can't be guessed. */
export const adminLoginRateLimit = {
  config: {
    rateLimit: {
      max: LIMITS.adminLoginPer15Minutes,
      timeWindow: '15 minutes',
      keyGenerator: (req: FastifyRequest) => `admin-login:${clientIp(req)}`,
    },
  },
};

/** Route option for the browser sign-in code: few tries per IP, so the code can't be guessed. */
export const codeLoginRateLimit = {
  config: {
    rateLimit: {
      max: LIMITS.codeLoginPer15Minutes,
      timeWindow: '15 minutes',
      keyGenerator: (req: FastifyRequest) => `code-login:${clientIp(req)}`,
    },
  },
};
