/**
 * The price-change mark: "Arzonladi" or "Qimmatladi".
 *
 * David, 16 Dec 2026: no 30-day window and no lower limit. When a store's
 * price for a product changes (mostly when its price file is updated), the
 * new price is compared with the price it had just before, and the app shows
 * the change both ways: against which day's price, by how many so'm and by
 * what percent. A product whose price did not change keeps whatever it showed
 * before; a product that never changed shows nothing.
 *
 * The mark stays until the next change (it names the day it is compared
 * with, so it never claims to be newer than it is).
 */

export interface PriceChangeState {
  /** The price before the latest change; null = the price never changed. */
  prevAmount: number | null;
  /** When that earlier price started. */
  prevSince: Date | null;
  /** When the latest change happened. */
  changedAt: Date | null;
}

export interface PriceChange {
  direction: 'down' | 'up';
  /** The earlier price. */
  from: number;
  to: number;
  /** How many so'm the price moved (always positive). */
  amount: number;
  /** Percent moved (always positive), to one decimal; two when below 0.1. */
  percent: number;
  /** ISO date the earlier price started (the day it is compared with), or null if unknown. */
  since: string | null;
  /** ISO date of the change, or null if unknown. */
  changedAt: string | null;
}

/** Percent moved from `from` to `to`, positive, one decimal; two decimals when below 0.1%. */
export function changePercent(from: number, to: number): number {
  const p = (Math.abs(from - to) / from) * 100;
  const one = Math.round(p * 10) / 10;
  return one > 0 ? one : Math.round(p * 100) / 100;
}

const iso = (d: Date | string | null | undefined) => (d == null ? null : typeof d === 'string' ? new Date(d).toISOString() : d.toISOString());

/**
 * The state to store when a price moves from `current` to `amount` at `at`.
 * `current.since` is when the current price started. Returns null when there
 * is nothing to change: the price is the same, or the store had no price yet.
 */
export function nextChangeState(current: { amount: number; since: Date | null } | null, amount: number, at: Date): PriceChangeState | null {
  if (!current || current.amount === amount) return null;
  return { prevAmount: current.amount, prevSince: current.since, changedAt: at };
}

/** The mark for a price row as stored (Price.prevAmount / prevSince / changedAt), or null. */
export function shownPriceChange(price: {
  amount: number;
  prevAmount?: number | null;
  prevSince?: Date | string | null;
  changedAt?: Date | string | null;
}): PriceChange | null {
  const from = price.prevAmount;
  if (!from || from <= 0 || from === price.amount) return null;
  return {
    direction: price.amount < from ? 'down' : 'up',
    from,
    to: price.amount,
    amount: Math.abs(from - price.amount),
    percent: changePercent(from, price.amount),
    since: iso(price.prevSince),
    changedAt: iso(price.changedAt),
  };
}
