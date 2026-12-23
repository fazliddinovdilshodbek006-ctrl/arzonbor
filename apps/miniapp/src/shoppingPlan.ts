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

/** How the big product card orders its stores; the shopper picks. */
export type ProductStoreSort = 'price' | 'distance';

/**
 * One product's stores as the big product card lists them (David, 18 Dec
 * 2026: show "Eng arzon" and "Eng yaqin" separately and let the shopper
 * choose; 23 Dec 2026: among stores tied at the lowest price the nearest one
 * goes on top, and when the cheapest store isn't the nearest, the nearest is
 * shown right under it).
 *
 * Stores in stock always come first. By price: every store at the lowest
 * price, nearest first; then the nearest store overall if it isn't one of
 * them; then the rest, cheapest first (nearer on a tie; without a location,
 * the fresher price). By distance: stores
 * with map coordinates first, nearest first, the cheaper one on a tie.
 *
 * `cheapestIds`: the stores at the lowest price, only when some store in
 * stock is pricier (when every store asks the same there is no "cheapest").
 * `nearestId`: set only when two or more stores in stock have a known
 * distance and one is nearer than the rest.
 */
export function orderProductStores<T extends { storeId: string; amount: number; inStock: boolean; updatedAt?: string }>(
  rows: T[],
  stores: Pick<StoreDto, 'id' | 'lat' | 'lng'>[],
  home: Coords | null,
  by: ProductStoreSort,
): { rows: T[]; cheapestIds: string[]; nearestId: string | null } {
  const byId = new Map(stores.map((s) => [s.id, s]));
  const kmOf = (r: T): number | null => {
    const s = byId.get(r.storeId);
    if (!home || s?.lat == null || s?.lng == null) return null;
    return distanceKm(home, { lat: s.lat, lng: s.lng });
  };
  const items = rows.map((row) => ({ row, km: kmOf(row) }));
  const kmCmp = (a: number | null, b: number | null) => (a == null ? (b == null ? 0 : 1) : b == null ? -1 : a - b);
  // Without the shopper's location, stores at the same price used to come in
  // whatever order the server sent: now the most recently updated price first
  // (the surest one), then by name, so the order is the same every time.
  const fresher = (a: T, b: T) =>
    (b.updatedAt ?? '').localeCompare(a.updatedAt ?? '') || a.storeId.localeCompare(b.storeId);
  items.sort((a, b) => {
    const stock = Number(b.row.inStock) - Number(a.row.inStock);
    if (stock) return stock;
    return by === 'distance'
      ? kmCmp(a.km, b.km) || a.row.amount - b.row.amount
      : a.row.amount - b.row.amount || kmCmp(a.km, b.km) || fresher(a.row, b.row);
  });

  const inStock = items.filter((i) => i.row.inStock);
  let cheapestIds: string[] = [];
  if (inStock.length > 1) {
    const low = Math.min(...inStock.map((i) => i.row.amount));
    const lows = inStock.filter((i) => i.row.amount === low);
    if (lows.length < inStock.length) cheapestIds = lows.map((i) => i.row.storeId);
  }
  let nearestId: string | null = null;
  const known = inStock.filter((i) => i.km != null);
  if (known.length > 1) {
    const near = Math.min(...known.map((i) => i.km!));
    const nears = known.filter((i) => i.km === near);
    if (nears.length === 1) nearestId = nears[0].row.storeId;
  }

  // By price, the nearest store sits right under the cheapest ones instead of
  // somewhere down the list.
  let ordered = items;
  if (by === 'price' && nearestId && cheapestIds.length > 0 && !cheapestIds.includes(nearestId)) {
    const nearest = items.find((i) => i.row.storeId === nearestId)!;
    const rest = items.filter((i) => i !== nearest);
    const groupEnd = rest.findIndex((i) => !cheapestIds.includes(i.row.storeId));
    const at = groupEnd === -1 ? rest.length : groupEnd;
    ordered = [...rest.slice(0, at), nearest, ...rest.slice(at)];
  }
  return { rows: ordered.map((i) => i.row), cheapestIds, nearestId };
}
