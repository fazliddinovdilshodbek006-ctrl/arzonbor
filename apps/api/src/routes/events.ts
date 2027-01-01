import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireUser } from '../auth/middleware.js';
import { cleanEvent, nearestStores, recordEvents, type EventInput } from '../monitor/events.js';

interface EventsBody {
  events?: Record<string, unknown>[];
  /** Sent with session_start: Telegram client and the startapp payload. */
  platform?: string;
  startParam?: string;
  /** Sent with a location event; kept on the user, never in the events table. */
  lat?: number;
  lng?: number;
}

const validCoord = (lat: unknown, lng: unknown): lat is number =>
  typeof lat === 'number' && typeof lng === 'number' && Math.abs(lat) <= 90 && Math.abs(lng) <= 180 && !(lat === 0 && lng === 0);

export async function registerEventRoutes(app: FastifyInstance) {
  // The Mini App sends what the user did in small batches (see apps/miniapp/src/track.ts).
  app.post<{ Body: EventsBody }>('/events', async (req, reply) => {
    const userId = await requireUser(req, reply);
    if (!userId) return;
    const body = req.body ?? {};
    const now = new Date();
    const events: EventInput[] = [];
    for (const raw of (Array.isArray(body.events) ? body.events : []).slice(0, 50)) {
      const e = raw && typeof raw === 'object' ? cleanEvent(raw, now) : null;
      if (e) events.push(e);
    }
    if (events.length === 0) return reply.code(204).send();

    const sessions = events.filter((e) => e.type === 'session_start').length;
    const userUpdate: Record<string, unknown> = { lastSeenAt: now };
    if (sessions) {
      userUpdate.sessions = { increment: sessions };
      if (typeof body.platform === 'string' && body.platform) userUpdate.platform = body.platform.slice(0, 20);
    }

    const loc = events.find((e) => e.type === 'location');
    if (loc && validCoord(body.lat, body.lng)) {
      const point = { lat: body.lat as number, lng: body.lng as number };
      const near = await nearestStores(point);
      Object.assign(userUpdate, {
        lastLat: point.lat,
        lastLng: point.lng,
        locationAt: now,
        nearStoreIds: near.map((s) => s.id).join(',') || null,
      });
      loc.storeId = near[0]?.id ?? null;
      loc.num = near[0]?.m ?? null;
    } else if (loc) {
      events.splice(events.indexOf(loc), 1);
    }

    const [user] = await Promise.all([
      prisma.user.update({ where: { id: userId }, data: userUpdate, select: { startParam: true } }),
      recordEvents(userId, events),
    ]);
    if (sessions && !user.startParam && typeof body.startParam === 'string' && body.startParam) {
      await prisma.user.update({ where: { id: userId }, data: { startParam: body.startParam.slice(0, 64) } });
    }
    return reply.code(204).send();
  });
}
