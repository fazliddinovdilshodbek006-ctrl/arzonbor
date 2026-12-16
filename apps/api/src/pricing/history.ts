import { randomUUID } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { nextChangeState, type PriceChangeState } from '@arzonbor/shared';
import { prisma } from '../db.js';

/** One store's new price for one product. */
export interface PriceChange {
  productId: string;
  storeId: string;
  amount: number;
}

const key = (productId: string, storeId: string) => `${productId}|${storeId}`;
const chunk = <T,>(list: T[], n: number) => Array.from({ length: Math.ceil(list.length / n) }, (_, i) => list.slice(i * n, i * n + n));

/**
 * Works out the "arzonladi / qimmatladi" state for each changed price: the
 * price before it and the day that price started. Call before writing the
 * new amounts (it reads the current Price row). Nothing is written. Prices
 * that stay the same, and products new to the store, get no entry.
 */
export async function planChangeStates(changes: PriceChange[], at: Date): Promise<Map<string, PriceChangeState>> {
  const out = new Map<string, PriceChangeState>();
  if (!changes.length) return out;
  const history = new Map<string, Array<{ amount: number; startedAt: Date }>>();
  const current = new Map<string, { amount: number; changedAt: Date | null; updatedAt: Date }>();
  for (const part of chunk(changes, 1000)) {
    const pairs = part.map((c) => Prisma.sql`(${c.productId}, ${c.storeId})`);
    const prices = await prisma.$queryRaw<Array<{ productId: string; storeId: string; amount: number; changedAt: Date | null; updatedAt: Date }>>`
      SELECT "productId", "storeId", "amount", "changedAt", "updatedAt" FROM "Price"
      WHERE ("productId", "storeId") IN (${Prisma.join(pairs)})`;
    for (const p of prices) current.set(key(p.productId, p.storeId), p);
    const rows = await prisma.$queryRaw<Array<{ productId: string; storeId: string; amount: number; startedAt: Date }>>`
      SELECT "productId", "storeId", "amount", "startedAt" FROM "PriceHistory"
      WHERE ("productId", "storeId") IN (${Prisma.join(pairs)})`;
    for (const r of rows) {
      const k = key(r.productId, r.storeId);
      if (!history.has(k)) history.set(k, []);
      history.get(k)!.push({ amount: r.amount, startedAt: r.startedAt });
    }
  }
  for (const c of changes) {
    const k = key(c.productId, c.storeId);
    const now = current.get(k);
    if (!now) continue;
    const state = nextChangeState({ amount: now.amount, since: currentSince(now, history.get(k) ?? []) }, c.amount, at);
    if (state) out.set(k, state);
  }
  return out;
}

/**
 * When the current price started: the start of the latest run of history rows
 * with that amount; failing that, the last change or the row's last update.
 */
function currentSince(now: { amount: number; changedAt: Date | null; updatedAt: Date }, history: Array<{ amount: number; startedAt: Date }>): Date {
  const sorted = [...history].sort((a, b) => b.startedAt.getTime() - a.startedAt.getTime());
  if (!sorted.length || sorted[0].amount !== now.amount) return now.changedAt ?? now.updatedAt;
  let since = sorted[0].startedAt;
  for (const h of sorted.slice(1)) {
    if (h.amount !== now.amount) break;
    since = h.startedAt;
  }
  return since;
}

/** Stores the change state on the price rows and adds the new prices to the history. */
export async function writePriceHistory(changes: PriceChange[], states: Map<string, PriceChangeState>, at: Date, source: 'import' | 'admin'): Promise<void> {
  for (const part of chunk(changes, 1000)) {
    await prisma.priceHistory.createMany({
      data: part.map((c) => ({ id: `ph_${randomUUID().replace(/-/g, '').slice(0, 22)}`, productId: c.productId, storeId: c.storeId, amount: c.amount, startedAt: at, source })),
    });
    const values = part.flatMap((c) => {
      const s = states.get(key(c.productId, c.storeId));
      return s ? [Prisma.sql`(${c.productId}, ${c.storeId}, ${s.prevAmount}::int, ${s.prevSince}::timestamp, ${s.changedAt}::timestamp)`] : [];
    });
    if (!values.length) continue;
    await prisma.$executeRaw`
      UPDATE "Price" AS p SET "prevAmount" = v.prev_amount, "prevSince" = v.prev_since, "changedAt" = v.changed_at
      FROM (VALUES ${Prisma.join(values)}) AS v(product_id, store_id, prev_amount, prev_since, changed_at)
      WHERE p."productId" = v.product_id AND p."storeId" = v.store_id`;
  }
}

export { key as priceKey };
