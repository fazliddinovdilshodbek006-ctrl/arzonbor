import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import { normalizeSearchText, searchTokens } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { signToken } from '../auth/jwt.js';
import { passwordMatches } from '../auth/partnerPassword.js';
import { compareItems, compareSummary, type Sort, type Status } from '../partner/compare.js';
import { tokenPayload } from '../auth/middleware.js';
import { clientIp } from '../auth/rateLimit.js';
import { applyMerges } from '../import/dedupe.js';
import { forgetProducts, getAnalysis, type ProblemKind } from '../partner/analysis.js';

/**
 * Store-owner panel (/hamkor in the admin app). A partner sees only their own
 * stores: how they compare, and products that need their answer. "Same
 * product" answers merge the two products right away (undo: admin →
 * Birlashtirishlar).
 */

async function requirePartner(req: FastifyRequest, reply: FastifyReply) {
  const payload = tokenPayload(req);
  if (payload?.kind === 'partner') {
    const partner = await prisma.partner.findUnique({ where: { id: payload.partnerId } });
    if (partner) return partner;
  }
  reply.code(401).send({ error: 'Unauthorized' });
  return null;
}

const loginLimit = {
  config: {
    rateLimit: { max: 10, timeWindow: '15 minutes', keyGenerator: (req: FastifyRequest) => `partner-login:${clientIp(req)}` },
  },
};

const KINDS: ProblemKind[] = ['pair', 'price', 'unclear'];
const ANSWERS = new Set(['same', 'different', 'ok', 'wrong', 'comment']);

export async function registerPartnerRoutes(app: FastifyInstance) {
  app.post<{ Body: { login?: string; password?: string } }>('/auth/partner', loginLimit, async (req, reply) => {
    const { login, password } = req.body ?? {};
    if (typeof login !== 'string' || typeof password !== 'string') {
      return reply.code(400).send({ error: 'Login va parolni kiriting' });
    }
    const partner = await prisma.partner.findUnique({ where: { login: login.trim().toLowerCase() } });
    if (!partner || !passwordMatches(password, partner.passwordHash)) {
      return reply.code(401).send({ error: "Login yoki parol noto'g'ri" });
    }
    return { token: signToken({ kind: 'partner', partnerId: partner.id }), name: partner.name };
  });

  app.get('/partner/me', async (req, reply) => {
    const partner = await requirePartner(req, reply);
    if (!partner) return;
    const stores = await prisma.store.findMany({
      where: { id: { in: partner.storeIds } },
      select: { id: true, name: true, address: true },
    });
    stores.sort((a, b) => partner.storeIds.indexOf(a.id) - partner.storeIds.indexOf(b.id));
    return { name: partner.name, stores };
  });


  // ── "Narxlar": one store against the competitors ──
  const ownStore = (partner: { storeIds: string[] }, id?: string) =>
    id && partner.storeIds.includes(id) ? id : partner.storeIds[0];

  app.get<{ Querystring: { storeId?: string } }>('/partner/compare', async (req, reply) => {
    const partner = await requirePartner(req, reply);
    if (!partner) return;
    const storeId = ownStore(partner, req.query.storeId);
    if (!storeId) return reply.code(404).send({ error: "Do'kon biriktirilmagan" });
    return compareSummary(storeId, partner.storeIds);
  });

  app.get<{ Querystring: { storeId?: string; vs?: string; status?: string; category?: string; q?: string; sort?: string; skip?: string; take?: string; all?: string } }>(
    '/partner/compare/items',
    async (req, reply) => {
      const partner = await requirePartner(req, reply);
      if (!partner) return;
      const storeId = ownStore(partner, req.query.storeId);
      if (!storeId) return reply.code(404).send({ error: "Do'kon biriktirilmagan" });
      const { status, sort } = req.query;
      return compareItems(storeId, partner.storeIds, {
        vs: req.query.vs || 'min',
        status: status === 'cheaper' || status === 'same' || status === 'pricier' ? (status as Status) : undefined,
        category: req.query.category || undefined,
        q: req.query.q,
        sort: (['pct_desc', 'pct_asc', 'name', 'price_desc'].includes(sort ?? '') ? sort : 'pct_desc') as Sort,
        skip: Math.max(0, Number(req.query.skip) || 0),
        take: req.query.all ? 50000 : Math.min(100, Math.max(1, Number(req.query.take) || 30)),
      });
    },
  );

  app.get('/partner/overview', async (req, reply) => {
    const partner = await requirePartner(req, reply);
    if (!partner) return;
    const { problems, ...rest } = await getAnalysis(partner.storeIds);
    const answered = await answeredIds(partner.id);
    const problemCounts = Object.fromEntries(
      KINDS.map((k) => {
        const list = problems.filter((p) => p.kind === k);
        return [k, { total: list.length, open: list.filter((p) => !answered.has(p.product.id)).length }];
      }),
    );
    return { ...rest, problemCounts, answeredTotal: answered.size };
  });

  app.get<{ Querystring: { kind?: string; show?: string; storeId?: string; q?: string; skip?: string; take?: string } }>(
    '/partner/problems',
    async (req, reply) => {
      const partner = await requirePartner(req, reply);
      if (!partner) return;
      const { kind, show, storeId, q } = req.query;
      const { problems } = await getAnalysis(partner.storeIds);
      const notes = await prisma.partnerNote.findMany({ where: { partnerId: partner.id }, orderBy: { createdAt: 'desc' } });
      const noteBy = new Map<string, (typeof notes)[number]>();
      for (const n of notes) if (!noteBy.has(n.productId)) noteBy.set(n.productId, n);
      const tokens = searchTokens(q ?? '');
      const list = problems.filter(
        (p) =>
          (!kind || p.kind === kind) &&
          (show === 'done' ? noteBy.has(p.product.id) : !noteBy.has(p.product.id)) &&
          (!storeId || p.product.prices.some((x) => x.storeId === storeId)) &&
          (tokens.length === 0 || tokens.every((t) => normalizeSearchText(`${p.product.name} ${p.candidate?.name ?? ''}`).includes(t))),
      );
      const skip = Math.max(0, Number(req.query.skip) || 0);
      const take = Math.min(100, Math.max(1, Number(req.query.take) || 20));
      return {
        total: list.length,
        items: list.slice(skip, skip + take).map((p) => ({ ...p, note: noteBy.get(p.product.id) ?? null })),
      };
    },
  );

  // Products from the partner's stores, for linking by hand.
  app.get<{ Querystring: { q?: string; notStore?: string } }>('/partner/search', async (req, reply) => {
    const partner = await requirePartner(req, reply);
    if (!partner) return;
    const tokens = searchTokens(req.query.q ?? '');
    if (tokens.length === 0) return [];
    const rows = await prisma.product.findMany({
      where: {
        AND: tokens.map((t) => ({ searchKey: { contains: t } })),
        prices: {
          some: { storeId: { in: partner.storeIds.filter((s) => s !== req.query.notStore) } },
          ...(req.query.notStore ? { none: { storeId: req.query.notStore } } : {}),
        },
      },
      select: { id: true, name: true, imageUrl: true, prices: { where: { storeId: { in: partner.storeIds } }, select: { storeId: true, amount: true } } },
      take: 20,
      orderBy: { name: 'asc' },
    });
    return rows;
  });

  app.post<{ Body: { problem?: string; productId?: string; answer?: string; otherId?: string; text?: string } }>(
    '/partner/answer',
    async (req, reply) => {
      const partner = await requirePartner(req, reply);
      if (!partner) return;
      const { problem, productId, answer, otherId } = req.body ?? {};
      const text = typeof req.body?.text === 'string' ? req.body.text.trim().slice(0, 1000) : '';
      if (!productId || !answer || !ANSWERS.has(answer) || !problem) {
        return reply.code(400).send({ error: "Javob to'liq emas" });
      }
      if (answer === 'comment' && !text) return reply.code(400).send({ error: 'Izoh bo‘sh' });

      // Only products sold in this partner's stores.
      const ids = [productId, ...(answer === 'same' && otherId ? [otherId] : [])];
      const owned = await prisma.product.findMany({
        where: { id: { in: ids }, prices: { some: { storeId: { in: partner.storeIds } } } },
        select: { id: true, name: true, prices: { select: { storeId: true } } },
      });
      if (owned.length !== ids.length) return reply.code(404).send({ error: 'Mahsulot topilmadi' });

      let mergeId: string | null = null;
      if (answer === 'same') {
        if (!otherId || otherId === productId) return reply.code(400).send({ error: 'Qaysi mahsulot bilan bir xil?' });
        const from = owned.find((p) => p.id === productId)!;
        const into = owned.find((p) => p.id === otherId)!;
        const fromStores = from.prices.map((p) => p.storeId);
        const intoStores = into.prices.map((p) => p.storeId);
        if (fromStores.some((s) => intoStores.includes(s))) {
          return reply.code(409).send({ error: "Ikkalasi bitta do'konda bor — bir do'konda bir xil mahsulot ikki marta bo'lmaydi" });
        }
        const before = await prisma.productMerge.findFirst({ where: { fromId: from.id, intoId: into.id }, select: { id: true } });
        await applyMerges([
          { reason: 'partner', from: { id: from.id, name: from.name, stores: fromStores }, into: { id: into.id, name: into.name, stores: intoStores } },
        ]);
        const merge = await prisma.productMerge.findFirst({
          where: { fromId: from.id, intoId: into.id, ...(before ? { id: { not: before.id } } : {}) },
          orderBy: { createdAt: 'desc' },
          select: { id: true },
        });
        if (!merge) return reply.code(409).send({ error: "Birlashtirib bo'lmadi" });
        mergeId = merge.id;
      }

      const note = await prisma.partnerNote.create({
        data: { partnerId: partner.id, problem, productId, answer, otherId: otherId ?? null, text: text || null, mergeId },
      });
      if (mergeId) forgetProducts(partner.storeIds, [productId]);
      return note;
    },
  );

  // Takes an answer back (a merge stays: undo it from admin → Birlashtirishlar).
  app.delete<{ Params: { id: string } }>('/partner/answer/:id', async (req, reply) => {
    const partner = await requirePartner(req, reply);
    if (!partner) return;
    const n = await prisma.partnerNote.deleteMany({ where: { id: req.params.id, partnerId: partner.id, mergeId: null } });
    if (n.count === 0) return reply.code(404).send({ error: 'Topilmadi' });
    return { ok: true };
  });
}

async function answeredIds(partnerId: string) {
  const rows = await prisma.partnerNote.findMany({ where: { partnerId }, select: { productId: true }, distinct: ['productId'] });
  return new Set(rows.map((r) => r.productId));
}
