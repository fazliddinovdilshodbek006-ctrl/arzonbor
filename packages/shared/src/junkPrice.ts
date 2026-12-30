/**
 * Prices no store really charges: placeholders a till or a store file puts in
 * a price box when the real price is unknown (999 999 so'm for a box of
 * candies, 86 so'm for a ream of paper). Such a price must never reach a
 * shopper: it would make a product look absurdly cheap or absurdly dear.
 *
 * A price is junk when:
 *  - it is 0 or less;
 *  - it is under 100 so'm (a single chewing gum costs 100, nothing costs less);
 *  - it is over 50 million so'm (no grocery or household item costs that);
 *  - it is a row of nines from 99 999 up (99 999, 999 999, 9 999 999), or a
 *    row of nines ending in one 0 from 999 990 up (999 990, 9 999 990).
 *    99 990, 9 990 and 9 999 are ordinary shop prices and stay.
 *
 * A junk price from a file or the YesPos sync is not written: the product
 * keeps its previous price (a new product is not added) and the row is listed
 * as held back. The shopper API also hides any junk price already stored.
 */

/** Prices under this are junk. */
export const JUNK_PRICE_MIN = 100;
/** Prices over this are junk. */
export const JUNK_PRICE_MAX = 50_000_000;
/** The "row of nines" placeholders between the two limits, for database filters. */
export const PLACEHOLDER_PRICES: readonly number[] = [99_999, 999_990, 999_999, 9_999_990, 9_999_999];

/** True for a price that is a placeholder or a typo, never a real shop price (see above). */
export function isJunkPrice(price: number): boolean {
  if (!Number.isFinite(price) || price < JUNK_PRICE_MIN || price > JUNK_PRICE_MAX) return true;
  const digits = String(Math.round(price));
  return (price >= 99_999 && /^9+$/.test(digits)) || (price >= 999_990 && /^9+0$/.test(digits));
}

/** Why a price is junk, in plain Uzbek for the admin lists, or null when it is fine. */
export function junkPriceReason(price: number): string | null {
  if (!isJunkPrice(price)) return null;
  if (!Number.isFinite(price) || price <= 0) return "narxi yo'q";
  if (price < JUNK_PRICE_MIN) return `narxi juda past (${JUNK_PRICE_MIN} so'mdan kam)`;
  if (price > JUNK_PRICE_MAX) return 'narxi juda baland';
  return "narxi soxta (to'qqizlar qatori)";
}

/**
 * Prisma filter on Price.amount that keeps only real prices, e.g.
 * `prices: { where: { amount: REAL_PRICE_FILTER } }`.
 */
export const REAL_PRICE_FILTER = { gte: JUNK_PRICE_MIN, lte: JUNK_PRICE_MAX, notIn: [...PLACEHOLDER_PRICES] };
