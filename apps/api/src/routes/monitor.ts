import type { FastifyInstance } from 'fastify';
import { Prisma } from '@prisma/client';
import { REAL_PRICE_FILTER } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { sendToUser, START_BUTTON } from '../telegram/bot.js';

/**
 * Admin "Foydalanuvchilar" page: who uses the Mini App, from where, what they
 * look for, and messages from the bot. Days are counted in Tashkent time (UTC+5).
 */
const TZ = 'Asia/Tashkent';
const DAY = 86_400_000;

const userName = (u: { firstName: string | null; lastName: string | null; username: string | null }) =>
  [u.firstName, u.lastName].filter(Boolean).join(' ') || (u.username ? `@${u.username}` : 'Nomsiz');

async function productNames(ids: string[]): Promise<Map<string, string>> {
  if (ids.length === 0) return new Map();
  const rows = await prisma.product.findMany({ where: { id: { in: ids } }, select: { id: true, name: true, nameLatin: true } });
  return new Map(rows.map((p) => [p.id, p.nameLatin ?? p.name]));
}

async function storeNames(): Promise<Map<string, string>> {
  const rows = await prisma.store.findMany({ select: { id: true, name: true } });
  return new Map(rows.map((s) => [s.id, s.name]));
}

type Count = { key: string | null; n: bigint; users: bigint };

export async function registerMonitorRoutes(app: FastifyInstance) {
  app.get<{ Querystring: { days?: string } }>('/admin/monitor/overview', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const days = Math.min(90, Math.max(1, Number(req.query.days) || 7));
    const now = new Date();
    const since = new Date(now.getTime() - days * DAY);

    const [
      totalUsers,
      newUsers,
      active1d,
      active7d,
      botStarted,
      botBlocked,
      withPhone,
      withLocation,
      watchCount,
      watchUsers,
      daily,
      byType,
      searches,
      emptySearches,
      opened,
      carted,
      watched,
      storeSel,
      storeOpen,
      platforms,
      languages,
      sources,
      nearRows,
      points,
      funnelRows,
      storage,
    ] = await Promise.all([
      prisma.user.count(),
      prisma.user.count({ where: { createdAt: { gte: since } } }),
      prisma.user.count({ where: { lastSeenAt: { gte: new Date(now.getTime() - DAY) } } }),
      prisma.user.count({ where: { lastSeenAt: { gte: new Date(now.getTime() - 7 * DAY) } } }),
      prisma.user.count({ where: { botStartedAt: { not: null } } }),
      prisma.user.count({ where: { botBlockedAt: { not: null } } }),
      prisma.user.count({ where: { phone: { not: null } } }),
      prisma.user.count({ where: { lastLat: { not: null } } }),
      prisma.priceWatch.count(),
      prisma.priceWatch.groupBy({ by: ['userId'] }).then((r) => r.length),
      // Per day: new users, users who did anything, app opens, searches.
      prisma.$queryRaw<{ day: string; new_users: bigint; active: bigint; sessions: bigint; searches: bigint }[]>`
        WITH d AS (
          SELECT generate_series((${since}::timestamptz AT TIME ZONE ${TZ})::date, (now() AT TIME ZONE ${TZ})::date, interval '1 day')::date AS day
        )
        SELECT to_char(d.day, 'YYYY-MM-DD') AS day,
          (SELECT count(*) FROM "User" u WHERE (u."createdAt" AT TIME ZONE 'UTC' AT TIME ZONE ${TZ})::date = d.day) AS new_users,
          (SELECT count(DISTINCT e."userId") FROM "UserEvent" e WHERE (e."createdAt" AT TIME ZONE 'UTC' AT TIME ZONE ${TZ})::date = d.day) AS active,
          (SELECT count(*) FROM "UserEvent" e WHERE e.type = 'session_start' AND (e."createdAt" AT TIME ZONE 'UTC' AT TIME ZONE ${TZ})::date = d.day) AS sessions,
          (SELECT count(*) FROM "UserEvent" e WHERE e.type = 'search' AND (e."createdAt" AT TIME ZONE 'UTC' AT TIME ZONE ${TZ})::date = d.day) AS searches
        FROM d ORDER BY d.day`,
      prisma.$queryRaw<Count[]>`
        SELECT type AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE "createdAt" >= ${since} GROUP BY type`,
      prisma.$queryRaw<Count[]>`
        SELECT lower(text) AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE type = 'search' AND "createdAt" >= ${since} AND text IS NOT NULL
        GROUP BY lower(text) ORDER BY n DESC LIMIT 30`,
      prisma.$queryRaw<Count[]>`
        SELECT lower(text) AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE type = 'search' AND num = 0 AND "createdAt" >= ${since} AND text IS NOT NULL
        GROUP BY lower(text) ORDER BY n DESC LIMIT 30`,
      prisma.$queryRaw<Count[]>`
        SELECT "productId" AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE type = 'product_open' AND "createdAt" >= ${since} AND "productId" IS NOT NULL
        GROUP BY "productId" ORDER BY n DESC LIMIT 20`,
      prisma.$queryRaw<Count[]>`
        SELECT "productId" AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE type = 'cart_add' AND "createdAt" >= ${since} AND "productId" IS NOT NULL
        GROUP BY "productId" ORDER BY n DESC LIMIT 20`,
      prisma.$queryRaw<Count[]>`
        SELECT "productId" AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "PriceWatch"
        GROUP BY "productId" ORDER BY n DESC LIMIT 20`,
      prisma.$queryRaw<Count[]>`
        SELECT "storeId" AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE type = 'store_select' AND "createdAt" >= ${since} AND "storeId" IS NOT NULL GROUP BY "storeId"`,
      prisma.$queryRaw<Count[]>`
        SELECT "storeId" AS key, count(*) AS n, count(DISTINCT "userId") AS users FROM "UserEvent"
        WHERE type = 'store_open' AND "createdAt" >= ${since} AND "storeId" IS NOT NULL GROUP BY "storeId"`,
      prisma.$queryRaw<Count[]>`SELECT platform AS key, count(*) AS n, count(*) AS users FROM "User" GROUP BY platform ORDER BY n DESC`,
      prisma.$queryRaw<Count[]>`SELECT "languageCode" AS key, count(*) AS n, count(*) AS users FROM "User" GROUP BY "languageCode" ORDER BY n DESC`,
      prisma.$queryRaw<Count[]>`SELECT "startParam" AS key, count(*) AS n, count(*) AS users FROM "User" GROUP BY "startParam" ORDER BY n DESC`,
      prisma.user.findMany({ where: { nearStoreIds: { not: null } }, select: { nearStoreIds: true } }),
      // Rounded to about 100 m: enough to see areas, not exact homes.
      prisma.$queryRaw<{ lat: number; lng: number; n: bigint }[]>`
        SELECT round("lastLat"::numeric, 3)::float AS lat, round("lastLng"::numeric, 3)::float AS lng, count(*) AS n
        FROM "User" WHERE "lastLat" IS NOT NULL GROUP BY 1, 2`,
      prisma.$queryRaw<{ opened: bigint; searched: bigint; viewed: bigint; carted: bigint; picked: bigint }[]>`
        SELECT
          count(DISTINCT "userId") FILTER (WHERE type = 'session_start') AS opened,
          count(DISTINCT "userId") FILTER (WHERE type = 'search') AS searched,
          count(DISTINCT "userId") FILTER (WHERE type = 'product_open') AS viewed,
          count(DISTINCT "userId") FILTER (WHERE type = 'cart_add') AS carted,
          count(DISTINCT "userId") FILTER (WHERE type = 'store_select') AS picked
        FROM "UserEvent" WHERE "createdAt" >= ${since}`,
      prisma.$queryRaw<{ events: bigint; bytes: bigint; db: bigint }[]>`
        SELECT (SELECT count(*) FROM "UserEvent") AS events,
               pg_total_relation_size('"UserEvent"') + pg_total_relation_size('"BotMessage"') AS bytes,
               pg_database_size(current_database()) AS db`,
    ]);

    // Products opened from a search in the period, most searched first, and
    // which stores have them in stock.
    const searched = await prisma.$queryRaw<{ id: string; searches: number }[]>`
      SELECT "productId" AS id, sum("searches")::int AS searches FROM "ProductInterest"
      WHERE "day" > CURRENT_DATE - ${days}::int AND "searches" > 0
      GROUP BY 1 ORDER BY searches DESC, sum("points") DESC, 1 LIMIT 20`;
    const searchedPrices = searched.length
      ? await prisma.price.findMany({
          where: { productId: { in: searched.map((r) => r.id) }, inStock: true, amount: REAL_PRICE_FILTER },
          select: { productId: true, storeId: true, amount: true },
          orderBy: { amount: 'asc' },
        })
      : [];

    const stores = await storeNames();
    const products = await productNames([...new Set([...opened, ...carted, ...watched, ...searched.map((r) => ({ key: r.id }))].map((r) => r.key).filter(Boolean) as string[])]);
    const num = (v: bigint | number) => Number(v);
    const list = (rows: Count[], name?: (k: string) => string) =>
      rows.map((r) => ({ key: r.key, label: r.key ? (name ? name(r.key) : r.key) : 'Noma\'lum', count: num(r.n), users: num(r.users) }));

    // Which stores the app showed as nearest: first place and top-3 counts.
    const near = new Map<string, { first: number; top3: number }>();
    for (const u of nearRows) {
      (u.nearStoreIds ?? '').split(',').filter(Boolean).forEach((id, i) => {
        const cur = near.get(id) ?? { first: 0, top3: 0 };
        cur.top3 += 1;
        if (i === 0) cur.first += 1;
        near.set(id, cur);
      });
    }
    const selMap = new Map(storeSel.map((r) => [r.key, r]));
    const openMap = new Map(storeOpen.map((r) => [r.key, r]));
    const storeIds = new Set([...near.keys(), ...selMap.keys(), ...openMap.keys()].filter(Boolean) as string[]);
    const storeRows = [...storeIds]
      .map((id) => ({
        id,
        name: stores.get(id) ?? id,
        nearestFirst: near.get(id)?.first ?? 0,
        nearestTop3: near.get(id)?.top3 ?? 0,
        selected: num(selMap.get(id)?.n ?? 0),
        opened: num(openMap.get(id)?.n ?? 0),
      }))
      .sort((a, b) => b.nearestFirst - a.nearestFirst || b.selected - a.selected || b.opened - a.opened);

    const types = Object.fromEntries(byType.map((r) => [r.key, { count: num(r.n), users: num(r.users) }]));
    const f = funnelRows[0];
    const s = storage[0];
    return {
      asOf: now.toISOString(),
      days,
      totals: {
        users: totalUsers,
        newUsers,
        active1d,
        active7d,
        botStarted,
        botBlocked,
        withPhone,
        withLocation,
        watches: watchCount,
        watchUsers,
      },
      daily: daily.map((d) => ({ day: d.day, newUsers: num(d.new_users), active: num(d.active), sessions: num(d.sessions), searches: num(d.searches) })),
      events: types,
      funnel: f
        ? { opened: num(f.opened), searched: num(f.searched), viewed: num(f.viewed), carted: num(f.carted), picked: num(f.picked) }
        : { opened: 0, searched: 0, viewed: 0, carted: 0, picked: 0 },
      searches: list(searches),
      emptySearches: list(emptySearches),
      openedProducts: list(opened, (k) => products.get(k) ?? k),
      cartProducts: list(carted, (k) => products.get(k) ?? k),
      watchedProducts: list(watched, (k) => products.get(k) ?? k),
      searchedProducts: searched.map((r) => {
        const seen = new Set<string>();
        return {
          id: r.id,
          label: products.get(r.id) ?? r.id,
          searches: r.searches,
          stores: searchedPrices
            .filter((p) => p.productId === r.id && !seen.has(p.storeId) && seen.add(p.storeId))
            .map((p) => ({ id: p.storeId, name: stores.get(p.storeId) ?? p.storeId, amount: p.amount })),
        };
      }),
      searchedByStore: [...stores.entries()]
        .map(([id, name]) => ({
          id,
          name,
          have: new Set(searchedPrices.filter((p) => p.storeId === id).map((p) => p.productId)).size,
          of: searched.length,
        }))
        .filter((r) => r.of > 0)
        .sort((a, b) => b.have - a.have || a.name.localeCompare(b.name)),
      stores: storeRows,
      storePoints: (await prisma.store.findMany({ where: { lat: { not: null } }, select: { id: true, name: true, lat: true, lng: true } })),
      userPoints: points.map((p) => ({ lat: p.lat, lng: p.lng, count: num(p.n) })),
      platforms: list(platforms),
      languages: list(languages),
      sources: list(sources),
      storage: { events: num(s.events), bytes: num(s.bytes), dbBytes: num(s.db), dbLimitBytes: 1024 ** 3 },
    };
  });

  app.get<{ Querystring: { q?: string; sort?: string; skip?: string; filter?: string } }>('/admin/monitor/users', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const q = (req.query.q ?? '').trim();
    const skip = Math.max(0, Number(req.query.skip) || 0);
    const where: Prisma.UserWhereInput = {};
    if (q) {
      where.OR = [
        { firstName: { contains: q, mode: 'insensitive' } },
        { lastName: { contains: q, mode: 'insensitive' } },
        { username: { contains: q.replace(/^@/, ''), mode: 'insensitive' } },
        { phone: { contains: q } },
        { telegramId: q },
      ];
    }
    switch (req.query.filter) {
      case 'location': where.lastLat = { not: null }; break;
      case 'phone': where.phone = { not: null }; break;
      case 'blocked': where.botBlockedAt = { not: null }; break;
      case 'nobot': where.botStartedAt = null; break;
      case 'watches': where.priceWatches = { some: {} }; break;
    }
    const orderBy: Prisma.UserOrderByWithRelationInput =
      req.query.sort === 'new' ? { createdAt: 'desc' } : req.query.sort === 'sessions' ? { sessions: 'desc' } : { lastSeenAt: { sort: 'desc', nulls: 'last' } };
    const [total, users, stores] = await Promise.all([
      prisma.user.count({ where }),
      prisma.user.findMany({
        where,
        orderBy,
        skip,
        take: 50,
        select: {
          id: true, firstName: true, lastName: true, username: true, phone: true, platform: true, languageCode: true,
          createdAt: true, lastSeenAt: true, sessions: true, botStartedAt: true, botBlockedAt: true,
          locationAt: true, nearStoreIds: true, startParam: true,
          _count: { select: { events: true, priceWatches: true, cartItems: true } },
        },
      }),
      storeNames(),
    ]);
    const ids = users.map((u) => u.id);
    const searchCounts = ids.length
      ? await prisma.userEvent.groupBy({ by: ['userId'], where: { userId: { in: ids }, type: 'search' }, _count: true })
      : [];
    const searchBy = new Map(searchCounts.map((r) => [r.userId, r._count]));
    return {
      total,
      users: users.map((u) => ({
        id: u.id,
        name: userName(u),
        username: u.username,
        phone: u.phone,
        platform: u.platform,
        language: u.languageCode,
        createdAt: u.createdAt,
        lastSeenAt: u.lastSeenAt,
        sessions: u.sessions,
        events: u._count.events,
        searches: searchBy.get(u.id) ?? 0,
        watches: u._count.priceWatches,
        cart: u._count.cartItems,
        botStarted: Boolean(u.botStartedAt),
        botBlocked: Boolean(u.botBlockedAt),
        hasLocation: Boolean(u.locationAt),
        nearestStore: u.nearStoreIds ? stores.get(u.nearStoreIds.split(',')[0]) ?? null : null,
        source: u.startParam,
      })),
    };
  });

  app.get<{ Params: { id: string } }>('/admin/monitor/users/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const user = await prisma.user.findUnique({
      where: { id: req.params.id },
      include: {
        priceWatches: { select: { productId: true, createdAt: true }, orderBy: { createdAt: 'desc' } },
        cartItems: { select: { productId: true, quantity: true } },
      },
    });
    if (!user) return reply.code(404).send({ error: 'Topilmadi' });
    const [events, messages, stores] = await Promise.all([
      prisma.userEvent.findMany({ where: { userId: user.id }, orderBy: { createdAt: 'desc' }, take: 300 }),
      prisma.botMessage.findMany({ where: { userId: user.id }, orderBy: { createdAt: 'desc' }, take: 100 }),
      storeNames(),
    ]);
    const products = await productNames([
      ...new Set([...events.map((e) => e.productId), ...user.priceWatches.map((w) => w.productId), ...user.cartItems.map((c) => c.productId)].filter(Boolean) as string[]),
    ]);
    const near = (user.nearStoreIds ?? '').split(',').filter(Boolean);
    return {
      id: user.id,
      name: userName(user),
      username: user.username,
      phone: user.phone,
      telegramId: user.telegramId,
      platform: user.platform,
      language: user.languageCode,
      source: user.startParam,
      createdAt: user.createdAt,
      lastSeenAt: user.lastSeenAt,
      sessions: user.sessions,
      botStartedAt: user.botStartedAt,
      botBlockedAt: user.botBlockedAt,
      location: user.lastLat != null && user.lastLng != null ? { lat: user.lastLat, lng: user.lastLng, at: user.locationAt } : null,
      nearestStores: near.map((id) => ({ id, name: stores.get(id) ?? id })),
      watches: user.priceWatches.map((w) => ({ productId: w.productId, name: products.get(w.productId) ?? w.productId, at: w.createdAt })),
      cart: user.cartItems.map((c) => ({ productId: c.productId, name: products.get(c.productId) ?? c.productId, quantity: c.quantity })),
      events: events.map((e) => ({
        id: String(e.id),
        type: e.type,
        at: e.createdAt,
        text: e.text,
        num: e.num,
        product: e.productId ? products.get(e.productId) ?? e.productId : null,
        store: e.storeId ? stores.get(e.storeId) ?? e.storeId : null,
      })),
      messages: messages.map((m) => ({ id: m.id, direction: m.direction, kind: m.kind, text: m.text, ok: m.ok, error: m.error, at: m.createdAt })),
    };
  });

  // Latest messages users wrote to the bot, across everyone.
  app.get('/admin/monitor/inbox', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const rows = await prisma.botMessage.findMany({
      where: { direction: 'in' },
      orderBy: { createdAt: 'desc' },
      take: 100,
      include: { user: { select: { id: true, firstName: true, lastName: true, username: true } } },
    });
    return rows.map((m) => ({ id: m.id, text: m.text, at: m.createdAt, userId: m.userId, name: m.user ? userName(m.user) : 'Nomsiz' }));
  });

  // ---- Messages from the bot (sending is always the admin's own press) ----

  app.post<{ Body: { userId: string; text: string; withButton?: boolean; buttonText?: string } }>('/admin/messages/direct', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const text = (req.body?.text ?? '').trim();
    if (!text || text.length > 4000) return reply.code(400).send({ error: 'Matn 1–4000 belgi bo\'lishi kerak' });
    const user = await prisma.user.findUnique({ where: { id: req.body.userId }, select: { id: true, telegramId: true } });
    if (!user) return reply.code(404).send({ error: 'Foydalanuvchi topilmadi' });
    const res = await sendToUser(user, text, {
      kind: 'direct',
      buttonText: req.body.withButton ? (req.body.buttonText?.trim() || START_BUTTON).slice(0, 40) : null,
    });
    if (!res.ok) return reply.code(502).send({ error: res.blocked ? 'Foydalanuvchi botni bloklagan yoki ishga tushirmagan' : res.error ?? 'Yuborilmadi' });
    return { ok: true };
  });

  const audienceWhere = (audience: string): Prisma.UserWhereInput => {
    const base: Prisma.UserWhereInput = { telegramId: { not: null }, botBlockedAt: null };
    if (audience === 'active7d') return { ...base, lastSeenAt: { gte: new Date(Date.now() - 7 * DAY) } };
    if (audience === 'inactive7d') return { ...base, OR: [{ lastSeenAt: null }, { lastSeenAt: { lt: new Date(Date.now() - 7 * DAY) } }] };
    if (audience === 'bot') return { ...base, botStartedAt: { not: null } };
    return base;
  };

  app.get<{ Querystring: { audience?: string } }>('/admin/broadcasts/count', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    return { count: await prisma.user.count({ where: audienceWhere(req.query.audience ?? 'all') }) };
  });

  app.get('/admin/broadcasts', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    return prisma.broadcast.findMany({ orderBy: { createdAt: 'desc' }, take: 30 });
  });

  app.post<{ Body: { text: string; withButton?: boolean; buttonText?: string; audience?: string } }>('/admin/broadcasts', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const text = (req.body?.text ?? '').trim();
    if (!text || text.length > 4000) return reply.code(400).send({ error: 'Matn 1–4000 belgi bo\'lishi kerak' });
    const audience = ['all', 'active7d', 'inactive7d', 'bot'].includes(req.body.audience ?? '') ? (req.body.audience as string) : 'all';
    const total = await prisma.user.count({ where: audienceWhere(audience) });
    return prisma.broadcast.create({
      data: {
        text,
        audience,
        total,
        buttonText: req.body.withButton ? (req.body.buttonText?.trim() || START_BUTTON).slice(0, 40) : null,
      },
    });
  });

  /**
   * Sends the next part of a broadcast (the admin page calls this until
   * `done`). Each part fits in one 60 s request and stays under Telegram's
   * limit of about 30 messages a second. A user is never sent the same
   * broadcast twice, so a part sent again adds nothing.
   */
  app.post<{ Params: { id: string } }>('/admin/broadcasts/:id/send', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const b = await prisma.broadcast.findUnique({ where: { id: req.params.id } });
    if (!b) return reply.code(404).send({ error: 'Topilmadi' });
    if (b.finishedAt) return { ...b, done: true };
    const users = await prisma.user.findMany({
      where: { ...audienceWhere(b.audience), botMessages: { none: { broadcastId: b.id } } },
      select: { id: true, telegramId: true },
      orderBy: { createdAt: 'asc' },
      take: 150,
    });
    let sent = 0, failed = 0, blocked = 0;
    const started = Date.now();
    for (const u of users) {
      if (Date.now() - started > 45_000) break;
      let res = await sendToUser(u, b.text, { kind: 'broadcast', buttonText: b.buttonText, broadcastId: b.id });
      if (res.retryAfter) {
        await new Promise((r) => setTimeout(r, (res.retryAfter ?? 1) * 1000 + 200));
        res = await sendToUser(u, b.text, { kind: 'broadcast', buttonText: b.buttonText, broadcastId: b.id });
        if (res.retryAfter) break;
      }
      if (res.ok) sent += 1;
      else if (res.blocked) blocked += 1;
      else failed += 1;
      await new Promise((r) => setTimeout(r, 40)); // ~25 a second
    }
    const left = await prisma.user.count({ where: { ...audienceWhere(b.audience), botMessages: { none: { broadcastId: b.id } } } });
    const updated = await prisma.broadcast.update({
      where: { id: b.id },
      data: {
        sent: { increment: sent },
        failed: { increment: failed },
        blocked: { increment: blocked },
        ...(left === 0 ? { finishedAt: new Date() } : {}),
      },
    });
    return { ...updated, done: left === 0, left };
  });
}
