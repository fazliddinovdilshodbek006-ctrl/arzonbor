import { randomUUID } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { PRICE_DROP_RULE, nextDropState, type PricePoint } from '@arzonbor/shared';
import { prisma } from '../db.js';

/** One store's new price for one product. */
export interface PriceChange {
  productId: string;
  storeId: string;
  amount: number;
}

export interface DropState {
  dropFrom: number | null;
  droppedAt: Date | null;
}

const key = (productId: string, storeId: string) => `${productId}|${storeId}`;
const chunk = <T,>(list: T[], n: number) => Array.from({ length: Math.ceil(list.length / n) }, (_, i) => list.slice(i * n, i * n + n));

/**
 * Works out the "arzonladi" state for each changed price, from the store's
 * price history for that product. Call before writing the new amounts (it
 * reads the running drop from the current Price row). Nothing is written.
 */
export async function planDropStates(changes: PriceChange[], at: Date): Promise<Map<string, DropState>> {
  const out = new Map<string, DropState>();
  if (!changes.length) return out;
  // history older than the 30-day window only matters for "known long enough"
  // and for the price that was running when the window opened — the last
  // point before it is enough, so read a little more than the window.
  const since = new Date(at.getTime() - (PRICE_DROP_RULE.windowDays + 400) * 86_400_000);
  const history = new Map<string, PricePoint[]>();
  const current = new Map<string, { amount: number; dropFrom: number | null; droppedAt: Date | null }>();
  for (const part of chunk(changes, 1000)) {
    const pairs = part.map((c) => Prisma.sql`(${c.productId}, ${c.storeId})`);
    const rows = await prisma.$queryRaw<Array<{ productId: string; storeId: string; amount: number; startedAt: Date }>>`
      SELECT "productId", "storeId", "amount", "startedAt" FROM "PriceHistory"
      WHERE ("productId", "storeId") IN (${Prisma.join(pairs)}) AND "startedAt" >= ${since}`;
    for (const r of rows) {
      const k = key(r.productId, r.storeId);
      if (!history.has(k)) history.set(k, []);
      history.get(k)!.push({ amount: r.amount, startedAt: r.startedAt });
    }
    const prices = await prisma.$queryRaw<Array<{ productId: string; storeId: string; amount: number; dropFrom: number | null; droppedAt: Date | null }>>`
      SELECT "productId", "storeId", "amount", "dropFrom", "droppedAt" FROM "Price"
      WHERE ("productId", "storeId") IN (${Prisma.join(pairs)})`;
    for (const p of prices) current.set(key(p.productId, p.storeId), p);
  }
  for (const c of changes) {
    const k = key(c.productId, c.storeId);
    out.set(k, nextDropState(current.get(k) ?? null, history.get(k) ?? [], c.amount, at));
  }
  return out;
}

/** Stores the drop state on the price rows and adds the new prices to the history. */
export async function writePriceHistory(changes: PriceChange[], states: Map<string, DropState>, at: Date, source: 'import' | 'admin'): Promise<void> {
  for (const part of chunk(changes, 1000)) {
    await prisma.priceHistory.createMany({
      data: part.map((c) => ({ id: `ph_${randomUUID().replace(/-/g, '').slice(0, 22)}`, productId: c.productId, storeId: c.storeId, amount: c.amount, startedAt: at, source })),
    });
    const values = part.map((c) => {
      const s = states.get(key(c.productId, c.storeId)) ?? { dropFrom: null, droppedAt: null };
      return Prisma.sql`(${c.productId}, ${c.storeId}, ${s.dropFrom}::int, ${s.droppedAt}::timestamp)`;
    });
    await prisma.$executeRaw`
      UPDATE "Price" AS p SET "dropFrom" = v.drop_from, "droppedAt" = v.dropped_at
      FROM (VALUES ${Prisma.join(values)}) AS v(product_id, store_id, drop_from, dropped_at)
      WHERE p."productId" = v.product_id AND p."storeId" = v.store_id`;
  }
}

export { key as priceKey };
