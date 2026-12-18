import type { ProductPriceDto, StoreDto } from '@arzonbor/shared';
import type { Coords } from './state/LocationContext.js';
import { distanceKm } from './state/LocationContext.js';
import type { CartLine } from './cartCompare.js';

/**
 * Ranking weight only — never shown to the user. Each km of round trip
 * counts as this many so'm when deciding which plan to recommend first, so a
 * far store must be noticeably cheaper to win. Straight-line distance is
 * multiplied by ROAD_FACTOR because roads are never straight.
 */
const TRAVEL_WEIGHT_PER_KM = 2000;
const ROAD_FACTOR = 1.3;
/** When we don't know distances, each extra store must save at least this much to be worth the trip. */
const EXTRA_STORE_PENALTY = 5000;
/** Most stores one plan may combine. */
const MAX_STOPS = 3;
/** Cap on candidate stores so the number of combinations stays small. */
const MAX_CANDIDATE_STORES = 12;

export interface PlanItem {
  productId: string;
  name: string;
  quantity: number;
  unitPrice: number;
}

export interface PlanStop {
  storeId: string;
  storeName: string;
  items: PlanItem[];
  subtotal: number;
}

export interface ShoppingPlan {
  stops: PlanStop[];
  productsTotal: number;
  /** Round trip home → stores → home, in km. null when location or store coordinates are unknown. */
  travelKm: number | null;
  travelCost: number;
  total: number;
  missingProductIds: string[];
  /** Used only for ranking (includes the extra-store penalty when distances are unknown). */
  score: number;
}

export interface PlanResult {
  recommended: ShoppingPlan;
  /** Cheapest plan that uses a single store, if it differs from the recommendation. */
  singleStore: ShoppingPlan | null;
  /** Plan with the lowest product prices ignoring travel, if it differs from the recommendation. */
  cheapestProducts: ShoppingPlan | null;
  travelKnown: boolean;
}

function combinations<T>(list: T[], size: number): T[][] {
  if (size === 0) return [[]];
  const out: T[][] = [];
  list.forEach((item, i) => {
    for (const rest of combinations(list.slice(i + 1), size - 1)) out.push([item, ...rest]);
  });
  return out;
}

/** Visits the nearest unvisited store each time, then returns home. */
function routeKm(home: Coords, points: Coords[]): number {
  let km = 0;
  let here = home;
  const left = [...points];
  while (left.length) {
    let best = 0;
    for (let i = 1; i < left.length; i++) {
      if (distanceKm(here, left[i]) < distanceKm(here, left[best])) best = i;
    }
    km += distanceKm(here, left[best]);
    here = left[best];
    left.splice(best, 1);
  }
  km += distanceKm(here, home);
  return km * ROAD_FACTOR;
}

const sameStores = (a: ShoppingPlan, b: ShoppingPlan) =>
  a.stops.map((s) => s.storeId).sort().join() === b.stops.map((s) => s.storeId).sort().join();

/**
 * Works out where to buy the cart: everything from one store, or split
 * across 2–3 stores — counting travel, since driving across town can eat
 * the savings. Plans that cover more of the cart always win; among equal
 * coverage the lowest (products + travel) wins.
 */
export function computeShoppingPlan(
  lines: CartLine[],
  pricesByProduct: Record<string, ProductPriceDto[]>,
  stores: StoreDto[],
  home: Coords | null,
  productName: (line: CartLine) => string,
): PlanResult | null {
  const priced = lines.filter((l) => (pricesByProduct[l.product.id] ?? []).length > 0);
  const unpricedIds = lines.filter((l) => !priced.includes(l)).map((l) => l.product.id);
  if (priced.length === 0) return null;

  const storeById = new Map(stores.map((s) => [s.id, s]));
  const priceAt = (line: CartLine, storeId: string) =>
    pricesByProduct[line.product.id].find((p) => p.storeId === storeId) ?? null;

  // Candidate stores: active ones that carry something, best coverage first.
  const coverage = new Map<string, { count: number; sum: number; name: string }>();
  for (const line of priced) {
    for (const p of pricesByProduct[line.product.id]) {
      const store = storeById.get(p.storeId);
      if (store && store.status !== 'ACTIVE') continue;
      const c = coverage.get(p.storeId) ?? { count: 0, sum: 0, name: p.storeName };
      c.count += 1;
      c.sum += p.amount * line.quantity;
      coverage.set(p.storeId, c);
    }
  }
  const candidates = [...coverage.entries()]
    .sort(([, a], [, b]) => b.count - a.count || a.sum - b.sum)
    .slice(0, MAX_CANDIDATE_STORES)
    .map(([id]) => id);
  if (candidates.length === 0) return null;

  const plans: ShoppingPlan[] = [];
  for (let size = 1; size <= Math.min(MAX_STOPS, candidates.length); size++) {
    for (const subset of combinations(candidates, size)) {
      const stops = new Map<string, PlanStop>();
      const missing: string[] = [...unpricedIds];
      for (const line of priced) {
        let best: { storeId: string; storeName: string; amount: number } | null = null;
        for (const storeId of subset) {
          const p = priceAt(line, storeId);
          if (p && (!best || p.amount < best.amount)) best = p;
        }
        if (!best) {
          missing.push(line.product.id);
          continue;
        }
        const stop = stops.get(best.storeId) ?? { storeId: best.storeId, storeName: best.storeName, items: [], subtotal: 0 };
        stop.items.push({ productId: line.product.id, name: productName(line), quantity: line.quantity, unitPrice: best.amount });
        stop.subtotal += best.amount * line.quantity;
        stops.set(best.storeId, stop);
      }
      // A store that ends up with nothing to buy makes the plan redundant.
      if (stops.size !== subset.length) continue;

      const stopList = [...stops.values()];
      const productsTotal = stopList.reduce((sum, s) => sum + s.subtotal, 0);
      const points = stopList.map((s) => storeById.get(s.storeId));
      const travelKm =
        home && points.every((p) => p?.lat != null && p?.lng != null)
          ? routeKm(home, points.map((p) => ({ lat: p!.lat!, lng: p!.lng! })))
          : null;
      const travelCost = travelKm != null ? Math.round((travelKm * TRAVEL_WEIGHT_PER_KM) / 100) * 100 : 0;
      const score = productsTotal + (travelKm != null ? travelCost : (stopList.length - 1) * EXTRA_STORE_PENALTY);
      plans.push({ stops: stopList, productsTotal, travelKm, travelCost, total: productsTotal + travelCost, missingProductIds: missing, score });
    }
  }
  if (plans.length === 0) return null;

  const byCoverage = (a: ShoppingPlan, b: ShoppingPlan) => a.missingProductIds.length - b.missingProductIds.length;
  const ranked = [...plans].sort((a, b) => byCoverage(a, b) || a.score - b.score);
  const recommended = ranked[0];

  const singles = plans.filter((p) => p.stops.length === 1).sort((a, b) => byCoverage(a, b) || a.score - b.score);
  const singleStore = singles[0] && !sameStores(singles[0], recommended) ? singles[0] : null;

  const cheapest = [...plans].sort((a, b) => byCoverage(a, b) || a.productsTotal - b.productsTotal)[0];
  const cheapestProducts =
    !sameStores(cheapest, recommended) && cheapest.productsTotal < recommended.productsTotal ? cheapest : null;

  return { recommended, singleStore, cheapestProducts, travelKnown: recommended.travelKm != null };
}

/**
 * One product's stores in the order the big product card lists them (David,
 * 16 Dec 2026: the store should be both the nearest and the cheapest). With
 * the shopper's location, stores in stock come first, ordered by price plus
 * the trip there and back, with the same weights as the cart plan, so a far
 * store has to be noticeably cheaper to come first. Stores without map
 * coordinates follow, by price. Without location: in stock first, cheapest
 * first. `bestForYouId` is the top store when the order used distances and
 * more than one store has it in stock.
 */
export function rankProductStores<T extends { storeId: string; amount: number; inStock: boolean }>(
  rows: T[],
  stores: Pick<StoreDto, 'id' | 'lat' | 'lng'>[],
  home: Coords | null,
): { rows: T[]; bestForYouId: string | null } {
  const byId = new Map(stores.map((s) => [s.id, s]));
  const trip = (r: T): number | null => {
    const s = byId.get(r.storeId);
    if (!home || s?.lat == null || s?.lng == null) return null;
    return Math.round((routeKm(home, [{ lat: s.lat, lng: s.lng }]) * TRAVEL_WEIGHT_PER_KM) / 100) * 100;
  };
  const scored = rows.map((row) => ({ row, trip: trip(row) }));
  scored.sort(
    (a, b) =>
      Number(b.row.inStock) - Number(a.row.inStock) ||
      Number(a.trip == null) - Number(b.trip == null) ||
      a.row.amount + (a.trip ?? 0) - (b.row.amount + (b.trip ?? 0)) ||
      a.row.amount - b.row.amount,
  );
  const inStockKnown = scored.filter((s) => s.row.inStock && s.trip != null);
  return {
    rows: scored.map((s) => s.row),
    bestForYouId: inStockKnown.length >= 2 && scored[0].trip != null ? scored[0].row.storeId : null,
  };
}
