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

/** One price a store had, from `startedAt` until the next step. */
export interface PriceStep {
  amount: number;
  /** ISO date this price started. */
  startedAt: string;
  /** How it moved against the step before it; null for the first step. */
  change: { direction: 'down' | 'up'; amount: number; percent: number } | null;
}

/**
 * A store's price over time for the price chart (David, 16 Dec 2026: on the
 * big product card, show by date how each new price moved against the one
 * before it). `history` is the raw PriceHistory rows in any order; rows that
 * repeat the price before them are folded in, so each step is a real change.
 * `current` is the price shown today: when the history does not end on it
 * (older data), it is added as the last step. Only the last `limit` steps
 * are returned; the first returned step still carries its change when there
 * was an earlier one.
 */
export function priceSteps(
  history: Array<{ amount: number; startedAt: Date | string }>,
  current: { amount: number; since: Date | string | null } | null,
  limit = 12,
): PriceStep[] {
  const rows = history
    .filter((r) => r.amount > 0)
    .map((r) => ({ amount: r.amount, at: new Date(r.startedAt) }))
    .sort((a, b) => a.at.getTime() - b.at.getTime());
  const runs: Array<{ amount: number; at: Date }> = [];
  for (const r of rows) if (!runs.length || runs[runs.length - 1].amount !== r.amount) runs.push(r);
  if (current && current.amount > 0 && (!runs.length || runs[runs.length - 1].amount !== current.amount)) {
    const at = current.since ? new Date(current.since) : new Date();
    const last = runs[runs.length - 1];
    runs.push({ amount: current.amount, at: last && at < last.at ? last.at : at });
  }
  const steps: PriceStep[] = runs.map((r, i) => {
    const prev = runs[i - 1];
    return {
      amount: r.amount,
      startedAt: r.at.toISOString(),
      change: prev
        ? { direction: r.amount < prev.amount ? 'down' : 'up', amount: Math.abs(prev.amount - r.amount), percent: changePercent(prev.amount, r.amount) }
        : null,
    };
  });
  return steps.slice(-limit);
}

/**
 * The average price across stores over time (David, 16 Dec 2026: the history
 * should also show an average, so the app is a true record of prices). Each
 * store contributes the price it had at each moment; a store counts from its
 * first price on. The average is rounded to whole so'm, and moments where it
 * stays the same are folded in. Returns the same steps as priceSteps.
 */
export function averagePriceSteps(stores: Array<Array<{ amount: number; startedAt: Date | string }>>, limit = 12): PriceStep[] {
  const series = stores
    .map((steps) => steps.map((s) => ({ amount: s.amount, at: new Date(s.startedAt).getTime() })).sort((a, b) => a.at - b.at))
    .filter((s) => s.length > 0);
  const times = [...new Set(series.flatMap((s) => s.map((p) => p.at)))].sort((a, b) => a - b);
  const points: Array<{ amount: number; startedAt: string }> = [];
  for (const t of times) {
    const live = series
      .map((s) => s.filter((p) => p.at <= t))
      .filter((s) => s.length > 0)
      .map((s) => s[s.length - 1]);
    if (!live.length) continue;
    const avg = Math.round(live.reduce((sum, p) => sum + p.amount, 0) / live.length);
    points.push({ amount: avg, startedAt: new Date(t).toISOString() });
  }
  return priceSteps(points, null, limit);
}
