import { JUNK_PRICE_MAX, JUNK_PRICE_MIN, PLACEHOLDER_PRICES } from '@arzonbor/shared';
import { prisma } from './db.js';

/**
 * Home screen "Ommabop" row: products shoppers look for most.
 *
 * Every time someone opens a product from search, adds it to the cart or
 * opens it elsewhere, the product gets points for today. The Home row is the
 * products with the most points over the last two weeks (yesterday counts a
 * bit less than today, last week about half), with a photo and in stock.
 * Whatever is left of the row is filled with the owner's picks (isFeatured).
 */

export type InterestSource = 'search' | 'cart' | 'open';

const POINTS: Record<InterestSource, number> = { search: 3, cart: 2, open: 1 };

/** How many products the Home row shows. */
export const HOME_SIZE = 24;
/** Days of history that count. */
const WINDOW_DAYS = 14;
/** A product needs at least this many points to take a Home spot by itself. */
const MIN_POINTS = 3;

// One person opening the same product again and again counts once a day
// (per server instance — good enough to stop accidental double counting).
const seen = new Map<string, number>();
function firstTimeToday(key: string): boolean {
  const today = Math.floor(Date.now() / 86_400_000);
  if (seen.size > 50_000) seen.clear();
  if (seen.get(key) === today) return false;
  seen.set(key, today);
  return true;
}

export async function recordInterest(productId: string, source: InterestSource, who: string): Promise<boolean> {
  if (!firstTimeToday(`${who}|${productId}|${source}`)) return false;
  const points = POINTS[source];
  const col = source === 'search' ? 'searches' : source === 'cart' ? 'carts' : 'opens';
  try {
    await prisma.$executeRawUnsafe(
      `INSERT INTO "ProductInterest" ("productId", "day", "points", "${col}") VALUES ($1, CURRENT_DATE, $2, 1)
       ON CONFLICT ("productId", "day") DO UPDATE SET "points" = "ProductInterest"."points" + $2, "${col}" = "ProductInterest"."${col}" + 1`,
      productId,
      points,
    );
    homeCache = null;
    return true;
  } catch {
    // Unknown product id (foreign key) — nothing to count.
    return false;
  }
}

/** Product ids ordered by recent popularity, best first. */
export async function popularProductIds(limit: number): Promise<string[]> {
  const rows = await prisma.$queryRawUnsafe<{ productId: string; score: number }[]>(
    `SELECT i."productId", SUM(i."points" / (1 + (CURRENT_DATE - i."day") / 7.0))::float AS score
       FROM "ProductInterest" i
       JOIN "Product" p ON p."id" = i."productId"
      WHERE i."day" > CURRENT_DATE - ${WINDOW_DAYS}
        AND p."imageUrl" IS NOT NULL
        AND EXISTS (SELECT 1 FROM "Price" pr WHERE pr."productId" = p."id" AND pr."inStock"
                    AND pr."amount" BETWEEN ${JUNK_PRICE_MIN} AND ${JUNK_PRICE_MAX} AND pr."amount" <> ALL(ARRAY[${PLACEHOLDER_PRICES.join(',')}]))
      GROUP BY i."productId"
     HAVING SUM(i."points") >= ${MIN_POINTS}
      ORDER BY score DESC, i."productId"
      LIMIT ${Math.max(1, Math.min(200, limit))}`,
  );
  return rows.map((r) => r.productId);
}

// The Home row is the same for everyone, so it is kept for a minute.
let homeCache: { ids: string[]; at: number } | null = null;

/** Ids for the Home row: popular first, then the owner's picks (photo + in stock only). */
export async function homeProductIds(): Promise<string[]> {
  if (homeCache && Date.now() - homeCache.at < 60_000) return homeCache.ids;
  const popular = await popularProductIds(HOME_SIZE);
  // The owner's picks, the ones sold in the most stores first.
  const picks = await prisma.$queryRawUnsafe<{ id: string }[]>(
    `SELECT p."id"
       FROM "Product" p
       JOIN "Price" pr ON pr."productId" = p."id" AND pr."inStock"
        AND pr."amount" BETWEEN ${JUNK_PRICE_MIN} AND ${JUNK_PRICE_MAX} AND pr."amount" <> ALL(ARRAY[${PLACEHOLDER_PRICES.join(',')}])
      WHERE p."isFeatured" AND p."imageUrl" IS NOT NULL
      GROUP BY p."id"
      ORDER BY count(DISTINCT pr."storeId") DESC, p."id"`,
  );
  const shown = new Set(popular);
  const ids = [...popular, ...picks.map((p) => p.id).filter((id) => !shown.has(id))].slice(0, HOME_SIZE);
  homeCache = { ids, at: Date.now() };
  return ids;
}
