import { mergedCodeTargets } from '@arzonbor/shared';
import { prisma } from '../db.js';

/**
 * Codes this store listed twice whose second price was dropped (ProductMerge
 * reason 'instore', see dedupe.ts) → the card each code stands for now. The
 * card is followed through later merges (an 'instore' card joined to another
 * store's card afterwards), so a code never points to a product that is gone.
 * Read by the file import and the prepared-file upload: such a code in a file
 * is that card again, never a new product.
 */
export async function loadMergedCodes(storeId: string): Promise<Map<string, string>> {
  const merged = await prisma.$queryRaw<Array<{ code: string; intoId: string }>>`
    SELECT DISTINCT ON (code) code, "intoId" FROM (
      SELECT ("product"::json)->'price'->>'externalCode' AS code, "intoId", "createdAt"
      FROM "ProductMerge" WHERE "reason" = 'instore' AND ("product"::json)->'price'->>'storeId' = ${storeId}
    ) m WHERE code IS NOT NULL ORDER BY code, "createdAt" DESC`;
  if (!merged.length) return new Map();
  const exists = new Set<string>();
  const next = new Map<string, string>();
  const asked = new Set<string>();
  let frontier = [...new Set(merged.map((m) => m.intoId))];
  // a few steps at most: each one is a card merged again later
  for (let step = 0; frontier.length && step < 8; step++) {
    frontier.forEach((id) => asked.add(id));
    const found = await prisma.product.findMany({ where: { id: { in: frontier } }, select: { id: true } });
    for (const p of found) exists.add(p.id);
    const gone = frontier.filter((id) => !exists.has(id));
    if (!gone.length) break;
    const later = await prisma.productMerge.findMany({ where: { fromId: { in: gone } }, select: { fromId: true, intoId: true }, orderBy: { createdAt: 'desc' } });
    for (const m of later) if (!next.has(m.fromId)) next.set(m.fromId, m.intoId);
    frontier = [...new Set(later.map((m) => m.intoId))].filter((id) => !asked.has(id));
  }
  return mergedCodeTargets(merged, next, (id) => exists.has(id));
}
