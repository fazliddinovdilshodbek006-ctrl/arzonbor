import type { FastifyReply, FastifyRequest } from 'fastify';
import { prisma } from '../db.js';
import { verifyToken } from './jwt.js';
import { env } from '../env.js';

/**
 * Protects product and price data from bulk downloading (scraping).
 *
 * - Only signed-in users get data: a Telegram user (token from verified
 *   Telegram initData) or an admin.
 * - Each user is limited per minute and per day. Normal shopping stays far
 *   below these numbers; a script that walks the whole catalogue does not.
 * - Going past the hard daily limit blocks the account until an admin
 *   unblocks it (POST /admin/users/:id/unblock).
 */
export const LIMITS = {
  perMinute: 60,
  perDay: 1500,
  /** Past this many requests in a day the account is blocked automatically. */
  blockAfterPerDay: 3000,
};

const pad = (n: number) => String(n).padStart(2, '0');
function buckets(now = new Date()) {
  const d = `${now.getUTCFullYear()}${pad(now.getUTCMonth() + 1)}${pad(now.getUTCDate())}`;
  return { minute: `m:${d}${pad(now.getUTCHours())}${pad(now.getUTCMinutes())}`, day: `d:${d}` };
}

/** Adds one to a counter and returns the new value. */
export async function bump(key: string, bucket: string): Promise<number> {
  const rows = await prisma.$queryRaw<{ count: number }[]>`
    INSERT INTO "ApiUsage" ("key", "bucket", "count") VALUES (${key}, ${bucket}, 1)
    ON CONFLICT ("key", "bucket") DO UPDATE SET "count" = "ApiUsage"."count" + 1
    RETURNING "count"`;
  return Number(rows[0]?.count ?? 0);
}

function tokenFrom(req: FastifyRequest) {
  const header = req.headers.authorization;
  if (!header?.startsWith('Bearer ')) return null;
  try {
    return verifyToken(header.slice('Bearer '.length));
  } catch {
    return null;
  }
}

/** True for a valid admin token (only when the server's secrets are properly set). */
export function isAdminRequest(req: FastifyRequest): boolean {
  return env.secretsAreSafe && tokenFrom(req)?.kind === 'admin';
}

/**
 * Call at the top of a data route. Returns false after writing the error
 * response itself (401 / 403 / 429), so the handler should just `return`.
 */
export async function guardData(req: FastifyRequest, reply: FastifyReply): Promise<{ admin: boolean } | false> {
  const payload = tokenFrom(req);
  if (payload?.kind === 'admin' && env.secretsAreSafe) return { admin: true };
  if (payload?.kind !== 'user') {
    reply.code(401).send({ error: 'Unauthorized' });
    return false;
  }

  const user = await prisma.user.findUnique({ where: { id: payload.userId }, select: { blockedAt: true } });
  if (!user) {
    reply.code(401).send({ error: 'Unauthorized' });
    return false;
  }
  if (user.blockedAt) {
    reply.code(403).send({ error: 'blocked' });
    return false;
  }

  const { minute, day } = buckets();
  const [perMinute, perDay] = await Promise.all([bump(payload.userId, minute), bump(payload.userId, day)]);

  if (perDay === 1) {
    // First request of the day for this user: tidy up old minute counters.
    await prisma.$executeRaw`DELETE FROM "ApiUsage" WHERE "key" = ${payload.userId} AND "createdAt" < NOW() - INTERVAL '2 days'`;
  }

  if (perDay > LIMITS.blockAfterPerDay) {
    await prisma.user.update({
      where: { id: payload.userId },
      data: { blockedAt: new Date(), blockedReason: `auto: ${perDay} requests in one day` },
    });
    req.log.warn({ userId: payload.userId, perDay }, 'user blocked for scraping');
    reply.code(403).send({ error: 'blocked' });
    return false;
  }
  if (perMinute > LIMITS.perMinute || perDay > LIMITS.perDay) {
    reply.code(429).send({ error: 'rate_limited' });
    return false;
  }
  return { admin: false };
}

/** Simple per-IP limit for sensitive endpoints such as admin login. */
export async function limitByIp(req: FastifyRequest, reply: FastifyReply, name: string, max: number, windowMinutes: number) {
  const ip = (req.headers['x-forwarded-for'] as string | undefined)?.split(',')[0].trim() || req.ip;
  const window = Math.floor(Date.now() / (windowMinutes * 60_000));
  const count = await bump(`ip:${ip}`, `${name}:${window}`);
  if (count > max) {
    reply.code(429).send({ error: 'rate_limited' });
    return false;
  }
  return true;
}
