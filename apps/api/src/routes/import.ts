import type { FastifyInstance } from 'fastify';
import type { ImportOptionsDto, ImportRowDto, PreparedRowDto, PreparedStoreDto } from '@arzonbor/shared';
import { requireAdmin } from '../auth/middleware.js';
import { prisma } from '../db.js';
import { SafetyStop, applyImport, planImport } from '../import/plan.js';
import { applyPreparedPart } from '../import/prepared.js';
import { applyMerges, findMerges, undoMerge } from '../import/dedupe.js';

/** `columns`: the store's column choice to remember (SavedMapping from priceFile.ts; the old {field: header} shape is still accepted). */
type Body = { storeId: string; rows: ImportRowDto[]; options?: ImportOptionsDto; columns?: Record<string, unknown> };

/** Store files (a few thousand rows) are bigger than Fastify's 1 MB default. */
const BODY_LIMIT = 15 * 1024 * 1024;
const MAX_ROWS = 50_000;

function check(body: Body | undefined): string | null {
  if (!body?.storeId) return "Do'kon tanlanmagan";
  if (!Array.isArray(body.rows) || body.rows.length === 0) return "Faylda mahsulot qatorlari topilmadi";
  if (body.rows.length > MAX_ROWS) return `Fayl juda katta (${MAX_ROWS} qatordan ko'p)`;
  return null;
}

export async function registerImportRoutes(app: FastifyInstance) {
  // What the file would change — nothing is written.
  app.post<{ Body: Body }>('/import/preview', { bodyLimit: BODY_LIMIT }, async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const err = check(req.body);
    if (err) return reply.code(400).send({ error: err });
    const plan = await planImport(req.body.storeId, req.body.rows, req.body.options ?? {});
    return plan.dto;
  });

  // Writes it — only when every safety blocker of the preview was ticked
  // (options.confirm); otherwise 409 with the open blockers. The column choice
  // and the row count are remembered for this store's next file.
  app.post<{ Body: Body }>('/import/apply', { bodyLimit: BODY_LIMIT }, async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const err = check(req.body);
    if (err) return reply.code(400).send({ error: err });
    let result;
    try {
      result = await applyImport(req.body.storeId, req.body.rows, req.body.options ?? {});
    } catch (e) {
      if (e instanceof SafetyStop) return reply.code(409).send({ error: e.message, safety: e.issues });
      throw e;
    }
    if (req.body.columns) {
      const columns = (req.body.columns as { v?: number }).v === 2 ? { ...req.body.columns, lastRows: req.body.rows.length } : req.body.columns;
      await prisma.store.update({ where: { id: req.body.storeId }, data: { importColumns: JSON.stringify(columns) } });
    }
    return result;
  });

  // A new store whose file was already cleaned and matched by hand, in parts of
  // up to PREPARED_PART rows. Safe to send again: rows already there are skipped.
  app.post<{ Body: { store: PreparedStoreDto; rows: PreparedRowDto[] } }>('/import/prepared', { bodyLimit: BODY_LIMIT }, async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    try {
      return await applyPreparedPart(req.body?.store, req.body?.rows);
    } catch (e) {
      if ((e as { statusCode?: number }).statusCode === 400) return reply.code(400).send({ error: (e as Error).message });
      throw e;
    }
  });

  // The same product listed once per store: list the pairs, or merge them (apply: true).
  app.post<{ Body: { apply?: boolean } }>('/import/merge-duplicates', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const pairs = await findMerges();
    if (!req.body?.apply) return { pairs };
    return { pairs, merged: await applyMerges(pairs) };
  });

  // Products merged so far (newest first), so a wrong merge can be split again.
  app.get('/import/merges', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    return prisma.productMerge.findMany({
      orderBy: { createdAt: 'desc' },
      take: 3000,
      select: { id: true, fromName: true, intoName: true, intoId: true, reason: true, createdAt: true },
    });
  });

  app.post<{ Params: { id: string } }>('/import/merges/:id/undo', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    if (!(await undoMerge(req.params.id))) return reply.code(404).send({ error: 'Topilmadi' });
    return { ok: true };
  });
}
