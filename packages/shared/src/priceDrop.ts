/**
 * The "arzonladi" (price dropped) badge.
 *
 * A store's new price counts as a drop only when it is clearly below the
 * LOWEST price that store had for the product in the previous 30 days — not
 * just below yesterday's. So "raise it for a week, then mark it down" (a fake
 * discount) doesn't earn the badge: the 30-day lowest still includes the
 * price from before the raise.
 *
 * Any drop counts, however small (David, 16 Dec 2026: no lower limit, even
 * 200 so'm is worth showing). The badge shows the exact amount in so'm and
 * the percent.
 *
 * Also required:
 *  - we have known the store's price for at least 7 days before the drop (a
 *    store that just joined has no "before" to compare with).
 * The badge then shows for 14 days while the price stays at or below the
 * dropped price; a later rise removes it.
 */

export const PRICE_DROP_RULE = {
  windowDays: 30,
  /** No lower limit: any drop of at least 1 so'm counts. */
  minPercent: 0,
  minAmount: 1,
  minHistoryDays: 7,
  showDays: 14,
};
export type PriceDropRule = typeof PRICE_DROP_RULE;

export interface PricePoint {
  amount: number;
  /** When this price started. */
  startedAt: Date | string;
}

export interface PriceDrop {
  /** The 30-day lowest price before the drop. */
  from: number;
  to: number;
  /** How many so'm cheaper (from - to). */
  amount: number;
  /** Percent cheaper, to one decimal (two when below 0.1), e.g. 12.5. */
  percent: number;
}

/** Percent cheaper, to one decimal; two decimals when the drop is below 0.1%. */
export function dropPercent(from: number, to: number): number {
  const p = ((from - to) / from) * 100;
  const one = Math.round(p * 10) / 10;
  return one > 0 ? one : Math.round(p * 100) / 100;
}

const drop = (from: number, to: number): PriceDrop => ({ from, to, amount: from - to, percent: dropPercent(from, to) });

const DAY = 86_400_000;
const ms = (d: Date | string) => (typeof d === 'string' ? Date.parse(d) : d.getTime());

/**
 * Whether `amount`, set at `at`, is a meaningful drop against the store's
 * earlier prices for the product (`history`, any order; points at or after
 * `at` are ignored).
 */
export function detectPriceDrop(history: PricePoint[], amount: number, at: Date, rule: PriceDropRule = PRICE_DROP_RULE): PriceDrop | null {
  const t = at.getTime();
  const before = history.filter((p) => ms(p.startedAt) < t).sort((a, b) => ms(a.startedAt) - ms(b.startedAt));
  if (!before.length) return null;
  if (ms(before[0].startedAt) > t - rule.minHistoryDays * DAY) return null;

  const windowStart = t - rule.windowDays * DAY;
  // prices in force at any moment of the window: the one running when the window
  // opened, plus every price that started inside it
  let running: PricePoint | null = null;
  const inWindow: number[] = [];
  for (const p of before) {
    if (ms(p.startedAt) <= windowStart) running = p;
    else inWindow.push(p.amount);
  }
  if (running) inWindow.push(running.amount);
  const lowest = Math.min(...inWindow);

  const diff = lowest - amount;
  if (diff < rule.minAmount || (diff / lowest) * 100 < rule.minPercent) return null;
  return drop(lowest, amount);
}

/** The badge for a price row as stored (Price.dropFrom / Price.droppedAt), or null. */
export function shownPriceDrop(
  price: { amount: number; dropFrom?: number | null; droppedAt?: Date | string | null },
  now: Date = new Date(),
  rule: PriceDropRule = PRICE_DROP_RULE,
): PriceDrop | null {
  if (!price.dropFrom || !price.droppedAt) return null;
  if (now.getTime() - ms(price.droppedAt) > rule.showDays * DAY) return null;
  if (price.amount >= price.dropFrom) return null;
  return drop(price.dropFrom, price.amount);
}

/**
 * What to store on a price row when its amount changes to `amount` at `at`:
 * a new drop, the drop that is still running (a further cut keeps the
 * original "from" as long as it is lower), or nothing (a rise clears it).
 */
export function nextDropState(
  current: { amount: number; dropFrom?: number | null; droppedAt?: Date | string | null } | null,
  history: PricePoint[],
  amount: number,
  at: Date,
  rule: PriceDropRule = PRICE_DROP_RULE,
): { dropFrom: number | null; droppedAt: Date | null } {
  const fresh = detectPriceDrop(history, amount, at, rule);
  const running = current ? shownPriceDrop(current, at, rule) : null;
  if (running && amount <= current!.amount) {
    // a further cut during a running drop: compare with the higher of the two references
    if (!fresh || fresh.from <= running.from) return { dropFrom: running.from, droppedAt: new Date(ms(current!.droppedAt!)) };
  }
  if (fresh) return { dropFrom: fresh.from, droppedAt: at };
  return { dropFrom: null, droppedAt: null };
}
