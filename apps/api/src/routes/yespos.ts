import { timingSafeEqual } from 'node:crypto';
import type { FastifyInstance, FastifyRequest } from 'fastify';
import { matchCodesByName, parseYesposStores, yesposCode, yesposRows, type YesposProduct, type YesposStoreConfig } from '@arzonbor/shared';
import { isAdminRequest } from '../auth/middleware.js';
import { prisma } from '../db.js';
import { SafetyStop, applyImport, planImport } from '../import/plan.js';
import { yesposBranchInfo, yesposBranches, yesposPing, yesposProducts } from '../pricing/yespos.js';

/**
 * YesPos price sync. Called by the GitHub Actions schedule (header
 * X-Sync-Secret = YESPOS_SYNC_SECRET) or by an admin. Off until YESPOS_STORES
 * lists a store; each store is 'dry' (report only) until switched to 'apply'.
 *
 * Automatic runs only update prices and stock of products this store already
 * has (matched by its own code), through the normal import: same safety check,
 * "Arzonladi/Qimmatladi" and price history (written only when a price changes).
 * Products new to the store are only counted; they come in through the admin
 * file import, where a person checks the matches.
 */
function fromScheduler(req: FastifyRequest): boolean {
  const secret = process.env.YESPOS_SYNC_SECRET ?? '';
  const got = req.headers['x-sync-secret'];
  if (secret.length < 16 || typeof got !== 'string') return false;
  const a = Buffer.from(got), b = Buffer.from(secret);
  return a.length === b.length && timingSafeEqual(a, b);
}

const yesposStores = () => parseYesposStores(process.env.YESPOS_STORES, process.env.YESPOS_APPLY, process.env.YESPOS_STORES_EXTRA);

/**
 * One-time switch of a store's codes from an old price file's own codes (e.g.
 * row numbers "r123") to its YesPos codes, by exact product name, so the
 * hourly sync can match the store's prices. The old file's names come from the
 * store's own products (id = prefix + code), or from the merge record when
 * that product was later joined with another; otherwise the product's name.
 * Only names that occur once on both sides are switched. dry = report only.
 */
async function relinkStore(c: YesposStoreConfig, prefix: string, dry: boolean) {
  const key = process.env[c.keyEnv];
  if (!key) return { storeId: c.storeId, ok: false, error: `${c.keyEnv} sozlanmagan` };
  const [products, info] = await Promise.all([yesposProducts(key, c.branch), yesposBranchInfo(key, c.branch)]);
  const priced = new Set(info.filter((i) => i.price > 0).map((i) => i.product_id));
  const theirs = products
    .filter((p) => priced.has(p.id))
    .map((p) => ({ code: yesposCode(p, c.code), name: p.name }))
    .filter((p): p is { code: string; name: string } => !!p.code && !!p.name);
  const theirCodes = new Set(theirs.map((t) => t.code));
  const rows = await prisma.$queryRaw<Array<{ code: string; name: string | null }>>`
    SELECT p."externalCode" AS code,
      COALESCE(own."nameOriginal",
        (SELECT m.product::json->>'nameOriginal' FROM "ProductMerge" m WHERE m."fromId" = ${prefix} || p."externalCode" ORDER BY m."createdAt" LIMIT 1),
        pr."nameOriginal", pr.name) AS name
    FROM "Price" p
    JOIN "Product" pr ON pr.id = p."productId"
    LEFT JOIN "Product" own ON own.id = ${prefix} || p."externalCode"
    WHERE p."storeId" = ${c.storeId} AND p."externalCode" IS NOT NULL`;
  const alreadyYespos = rows.filter((r) => theirCodes.has(r.code)).length;
  const ours = rows.filter((r) => !theirCodes.has(r.code) && r.name).map((r) => ({ code: r.code, name: r.name! }));
  const usedCodes = new Set(rows.map((r) => r.code));
  const { pairs, ambiguous, unmatched } = matchCodesByName(ours, theirs);
  const safe = pairs.filter((p) => !usedCodes.has(p.newCode));
  const summary = {
    storeId: c.storeId,
    ok: true,
    mode: dry ? 'dry' : 'apply',
    yesposWithPrice: theirs.length,
    ourCodes: rows.length,
    alreadyYespos,
    matched: safe.length,
    ambiguous,
    unmatched,
    matchedShare: rows.length ? Math.round(((safe.length + alreadyYespos) / rows.length) * 100) : 0,
  };
  if (dry || safe.length === 0) return summary;
  const oldCodes = safe.map((p) => p.oldCode), newCodes = safe.map((p) => p.newCode);
  await prisma.$transaction([
    prisma.$executeRaw`UPDATE "Price" p SET "externalCode" = v.new
      FROM unnest(${oldCodes}::text[], ${newCodes}::text[]) AS v(old, new)
      WHERE p."storeId" = ${c.storeId} AND p."externalCode" = v.old`,
    prisma.$executeRaw`UPDATE "MasterLink" l SET "storeCode" = v.new
      FROM unnest(${oldCodes}::text[], ${newCodes}::text[]) AS v(old, new)
      WHERE l."storeId" = ${c.storeId} AND l."storeCode" = v.old
        AND NOT EXISTS (SELECT 1 FROM "MasterLink" x WHERE x."storeId" = ${c.storeId} AND x."storeCode" = v.new)`,
    prisma.yesposRelink.createMany({ data: safe.map((p) => ({ storeId: c.storeId, oldCode: p.oldCode, newCode: p.newCode })) }),
  ]);
  return summary;
}

async function syncStore(c: YesposStoreConfig, catalogues: Map<string, Promise<YesposProduct[]>>, forceDry: boolean) {
  const key = process.env[c.keyEnv];
  if (!key) return { storeId: c.storeId, ok: false, error: `${c.keyEnv} sozlanmagan` };
  if (!catalogues.has(`${c.keyEnv}:${c.branch}`)) catalogues.set(`${c.keyEnv}:${c.branch}`, yesposProducts(key, c.branch));
  const [products, info] = await Promise.all([catalogues.get(`${c.keyEnv}:${c.branch}`)!, yesposBranchInfo(key, c.branch)]);
  const built = yesposRows(products, info, c.code);

  const known = new Set(
    (await prisma.price.findMany({ where: { storeId: c.storeId, externalCode: { not: null } }, select: { externalCode: true } })).map((p) => p.externalCode!),
  );
  const rows = built.rows.filter((r) => r.code && known.has(r.code));
  const summary = {
    storeId: c.storeId,
    ok: true,
    mode: forceDry ? 'dry' : c.mode,
    yesposProducts: products.length,
    withPrice: built.rows.length,
    noPrice: built.noPrice,
    matchedOurCodes: rows.length,
    newToUs: built.rows.length - rows.length,
    ourCodes: known.size,
  };
  // Too few matches means the codes don't line up (wrong store, branch or code field): never write then.
  if (rows.length === 0 || rows.length < known.size * 0.3) return { ...summary, ok: false, error: "Kodlar mos kelmadi: YESPOS_STORES dagi branch yoki code ni tekshiring" };

  const opts = { markMissing: true };
  if (summary.mode === 'dry') {
    const plan = await planImport(c.storeId, rows, opts);
    return { ...summary, wouldUpdate: plan.dto.updated.length, unchanged: plan.dto.unchanged, suspicious: plan.dto.suspicious.length, wouldMarkMissing: plan.dto.missing.length, safety: plan.dto.safety, samples: plan.dto.updated.slice(0, 20) };
  }
  try {
    const result = await applyImport(c.storeId, rows, opts);
    return { ...summary, ...result };
  } catch (e) {
    if (e instanceof SafetyStop) return { ...summary, ok: false, error: e.message, safety: e.issues };
    throw e;
  }
}

export async function registerYesposRoutes(app: FastifyInstance) {
  app.post<{ Body: { storeId?: string; dry?: boolean } | undefined }>('/yespos/sync', async (req, reply) => {
    if (!fromScheduler(req) && !isAdminRequest(req)) return reply.code(401).send({ error: 'Unauthorized' });
    const stores = yesposStores().filter((s) => (req.body?.storeId ? s.storeId === req.body.storeId : !s.paused));
    const catalogues = new Map<string, Promise<YesposProduct[]>>();
    const results = [];
    for (const s of stores) {
      try {
        results.push(await syncStore(s, catalogues, Boolean(req.body?.dry)));
      } catch (e) {
        req.log.error({ storeId: s.storeId, err: (e as Error).message }, 'yespos sync failed');
        results.push({ storeId: s.storeId, ok: false, error: (e as Error).message });
      }
    }
    return { at: new Date().toISOString(), stores: results, ok: results.every((r) => r.ok) };
  });

  app.post<{ Body: { storeId?: string; prefix?: string; dry?: boolean } | undefined }>('/yespos/relink', async (req, reply) => {
    if (!fromScheduler(req) && !isAdminRequest(req)) return reply.code(401).send({ error: 'Unauthorized' });
    const c = yesposStores().find((s) => s.storeId === req.body?.storeId);
    if (!c) return reply.code(404).send({ error: 'Bu do\'kon YESPOS_STORES / YESPOS_STORES_EXTRA da yo\'q' });
    const prefix = String(req.body?.prefix ?? '');
    if (!/^[a-z0-9_]{0,10}$/.test(prefix)) return reply.code(400).send({ error: 'prefix noto\'g\'ri' });
    return relinkStore(c, prefix, req.body?.dry !== false);
  });

  // Same check for the scheduler secret: reports which step stalls (host, branch list) and how long it takes.
  app.get<{ Querystring: { keyEnv?: string; deep?: string; branch?: string } }>('/yespos/ping', async (req, reply) => {
    if (!fromScheduler(req) && !isAdminRequest(req)) return reply.code(401).send({ error: 'Unauthorized' });
    const name = req.query.keyEnv ?? '';
    if (!/^YESPOS_KEY_[A-Z0-9_]+$/.test(name)) return reply.code(400).send({ error: 'keyEnv YESPOS_KEY_ bilan boshlanishi kerak' });
    const key = process.env[name];
    if (!key) return reply.code(404).send({ error: `${name} sozlanmagan` });
    return yesposPing(key, req.query.deep === '1', Number(req.query.branch) || 1);
  });

  // Which branches a key opens: the first thing to check when a key arrives.
  app.get<{ Querystring: { keyEnv?: string } }>('/yespos/branches', async (req, reply) => {
    if (!isAdminRequest(req)) return reply.code(401).send({ error: 'Unauthorized' });
    const name = req.query.keyEnv ?? '';
    if (!/^YESPOS_KEY_[A-Z0-9_]+$/.test(name)) return reply.code(400).send({ error: 'keyEnv YESPOS_KEY_ bilan boshlanishi kerak' });
    const key = process.env[name];
    if (!key) return reply.code(404).send({ error: `${name} sozlanmagan` });
    return { branches: await yesposBranches(key) };
  });
}
