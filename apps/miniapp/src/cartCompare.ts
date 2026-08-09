import type { ProductPriceDto, ProductWithFromPriceDto } from '@arzonbor/shared';

export interface CartLine {
  product: ProductWithFromPriceDto;
  quantity: number;
}

export interface SplitBreakdownItem {
  productId: string;
  productName: string;
  storeId: string;
  storeName: string;
  amount: number;
  quantity: number;
}

export interface StoreTotal {
  storeId: string;
  storeName: string;
  total: number;
}

export interface CartComparison {
  splitTotal: number;
  splitBreakdown: SplitBreakdownItem[];
  splitStoreCount: number;
  bestSingleStore: StoreTotal | null;
  /** true when the cheapest single store already matches the optimal per-item split. */
  sameAsSplit: boolean;
}

/**
 * Given cart lines and each product's per-store prices (cheapest first, as
 * returned by GET /products/:id/prices), works out whether buying everything
 * from one store or splitting across stores is actually cheaper.
 */
export function computeCartComparison(
  items: CartLine[],
  pricesByProduct: Record<string, ProductPriceDto[]>,
): CartComparison | null {
  const withPrices = items.filter((i) => (pricesByProduct[i.product.id] ?? []).length > 0);
  if (withPrices.length === 0) return null;

  const splitBreakdown: SplitBreakdownItem[] = withPrices.map((i) => {
    const cheapest = pricesByProduct[i.product.id][0];
    return {
      productId: i.product.id,
      productName: i.product.name,
      storeId: cheapest.storeId,
      storeName: cheapest.storeName,
      amount: cheapest.amount,
      quantity: i.quantity,
    };
  });
  const splitTotal = splitBreakdown.reduce((sum, b) => sum + b.amount * b.quantity, 0);
  const splitStoreIds = new Set(splitBreakdown.map((b) => b.storeId));

  const allStoreIds = new Set<string>();
  withPrices.forEach((i) => pricesByProduct[i.product.id].forEach((p) => allStoreIds.add(p.storeId)));

  let bestSingleStore: StoreTotal | null = null;
  for (const storeId of allStoreIds) {
    let total = 0;
    let coversAll = true;
    let storeName = '';
    for (const i of withPrices) {
      const match = pricesByProduct[i.product.id].find((p) => p.storeId === storeId);
      if (!match) {
        coversAll = false;
        break;
      }
      storeName = match.storeName;
      total += match.amount * i.quantity;
    }
    if (coversAll && (!bestSingleStore || total < bestSingleStore.total)) {
      bestSingleStore = { storeId, storeName, total };
    }
  }

  const sameAsSplit =
    !!bestSingleStore && bestSingleStore.total === splitTotal && splitStoreIds.size === 1 && splitStoreIds.has(bestSingleStore.storeId);

  return { splitTotal, splitBreakdown, splitStoreCount: splitStoreIds.size, bestSingleStore, sameAsSplit };
}

export interface StoreGroup {
  storeId: string;
  storeName: string;
  items: SplitBreakdownItem[];
  subtotal: number;
}

/** Groups the optimal per-item split by store, for a "go here for X, there for Y" view. */
export function groupSplitByStore(breakdown: SplitBreakdownItem[]): StoreGroup[] {
  const byStore = new Map<string, StoreGroup>();
  for (const item of breakdown) {
    const group = byStore.get(item.storeId) ?? { storeId: item.storeId, storeName: item.storeName, items: [], subtotal: 0 };
    group.items.push(item);
    group.subtotal += item.amount * item.quantity;
    byStore.set(item.storeId, group);
  }
  return [...byStore.values()];
}

export interface StoreOption {
  storeId: string;
  storeName: string;
  items: SplitBreakdownItem[];
  total: number;
}

/**
 * Every store that carries the whole cart, each with what the whole cart
 * would cost there — for a "pick one store and buy it all there" picker
 * (as opposed to computeCartComparison's optimal per-item split).
 */
export function computeStoreOptions(
  items: CartLine[],
  pricesByProduct: Record<string, ProductPriceDto[]>,
): StoreOption[] {
  const withPrices = items.filter((i) => (pricesByProduct[i.product.id] ?? []).length > 0);
  if (withPrices.length === 0) return [];

  const allStoreIds = new Set<string>();
  withPrices.forEach((i) => pricesByProduct[i.product.id].forEach((p) => allStoreIds.add(p.storeId)));

  const options: StoreOption[] = [];
  for (const storeId of allStoreIds) {
    const lineItems: SplitBreakdownItem[] = [];
    let total = 0;
    let coversAll = true;
    let storeName = '';
    for (const i of withPrices) {
      const match = pricesByProduct[i.product.id].find((p) => p.storeId === storeId);
      if (!match) {
        coversAll = false;
        break;
      }
      storeName = match.storeName;
      total += match.amount * i.quantity;
      lineItems.push({ productId: i.product.id, productName: i.product.name, storeId, storeName: match.storeName, amount: match.amount, quantity: i.quantity });
    }
    if (coversAll) options.push({ storeId, storeName, items: lineItems, total });
  }
  return options;
}
