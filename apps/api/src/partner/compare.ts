import { productCategoryLabel, searchTokens, type ProductCategoryId } from '@arzonbor/shared';
import { prisma } from '../db.js';

/**
 * Partner panel, "Narxlar" screen: one of the partner's stores against the
 * competitors (every store the partner does not own). Only the same product
 * (one Product row) with a price and stock on both sides is compared.
 *   difference = our price − cheapest competitor price (so'm and %).
 */

export type Status = 'cheaper' | 'same' | 'pricier';
export type Sort = 'pct_desc' | 'pct_asc' | 'name' | 'price_desc';

interface Row {
  id: string;
  name: string;
  category: ProductCategoryId;
  size: string | null;
  imageUrl: string | null;
  key: string;
  mine: number;
  others: { storeId: string; amount: number }[];
}

interface Data {
  storeId: string;
  storeName: string;
  rows: Row[];
  competitors: { id: string; name: string; updatedAt: string | null }[];
}

const cache = new Map<string, { at: number; data: Promise<Data> }>();
const TTL = 2 * 60_000;

const sizeLabel = (p: { sizeValue: number | null; sizeUnit: string | null }) =>
  p.sizeValue == null || !p.sizeUnit ? null : `${Number(p.sizeValue.toFixed(3))} ${p.sizeUnit}`;

async function load(storeId: string, ownIds: string[]): Promise<Data> {
  const [store, competitors, stamps, products] = await Promise.all([
    prisma.store.findUnique({ where: { id: storeId }, select: { name: true } }),
    prisma.store.findMany({ where: { id: { notIn: ownIds } }, select: { id: true, name: true } }),
    prisma.price.groupBy({ by: ['storeId'], where: { storeId: { notIn: ownIds } }, _max: { updatedAt: true } }),
    prisma.product.findMany({
      where: { prices: { some: { storeId, inStock: true, amount: { gt: 0 } } } },
      select: {
        id: true, name: true, category: true, imageUrl: true, searchKey: true, sizeValue: true, sizeUnit: true,
        prices: {
          where: { inStock: true, amount: { gt: 0 }, OR: [{ storeId }, { storeId: { notIn: ownIds } }] },
          select: { storeId: true, amount: true },
        },
      },
    }),
  ]);
  const stamp = new Map(stamps.map((s) => [s.storeId, s._max.updatedAt]));
  const rows: Row[] = [];
  for (const p of products) {
    const mine = p.prices.find((x) => x.storeId === storeId)?.amount;
    if (mine == null) continue;
    rows.push({
      id: p.id,
      name: p.name,
      category: p.category as ProductCategoryId,
      size: sizeLabel(p),
      imageUrl: p.imageUrl,
      key: p.searchKey,
      mine,
      others: p.prices.filter((x) => x.storeId !== storeId),
    });
  }
  return {
    storeId,
    storeName: store?.name ?? storeId,
    rows,
    competitors: competitors
      .map((c) => ({ id: c.id, name: c.name, updatedAt: stamp.get(c.id)?.toISOString() ?? null }))
      .filter((c) => c.updatedAt),
  };
}

function getData(storeId: string, ownIds: string[]) {
  const key = `${storeId}|${ownIds.join(',')}`;
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < TTL) return hit.data;
  const data = load(storeId, ownIds);
  cache.set(key, { at: Date.now(), data });
  data.catch(() => cache.delete(key));
  return data;
}

const SUSPECT_RATIO = 1.8;
const statusOf = (mine: number, min: number): Status => (mine < min ? 'cheaper' : mine > min ? 'pricier' : 'same');
const round1 = (n: number) => Math.round(n * 10) / 10;
function median(v: number[]) {
  if (!v.length) return null;
  const s = [...v].sort((a, b) => a - b);
  const m = s.length >> 1;
  return round1(s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2);
}

/** Rows compared with `vs` ("min" = every competitor, else one store id). */
function compared(rows: Row[], vs: string) {
  const out: { row: Row; others: Row['others']; min: number; minStore: string; diff: number; pct: number; status: Status }[] = [];
  for (const row of rows) {
    const others = vs === 'min' ? row.others : row.others.filter((o) => o.storeId === vs);
    if (!others.length) continue;
    let best = others[0];
    for (const o of others) if (o.amount < best.amount) best = o;
    const diff = row.mine - best.amount;
    out.push({ row, others, min: best.amount, minStore: best.storeId, diff, pct: round1((diff / best.amount) * 100), status: statusOf(row.mine, best.amount) });
  }
  return out;
}

const count = (list: { status: Status }[]) => ({
  cheaper: list.filter((x) => x.status === 'cheaper').length,
  same: list.filter((x) => x.status === 'same').length,
  pricier: list.filter((x) => x.status === 'pricier').length,
});

export async function compareSummary(storeId: string, ownIds: string[]) {
  const d = await getData(storeId, ownIds);
  const all = compared(d.rows, 'min');
  const cats = new Map<string, number>();
  for (const x of all) cats.set(x.row.category, (cats.get(x.row.category) ?? 0) + 1);
  return {
    storeId,
    storeName: d.storeName,
    myProducts: d.rows.length,
    shared: all.length,
    onlyHere: d.rows.length - all.length,
    counts: count(all),
    competitors: d.competitors.map((c) => {
      const list = compared(d.rows, c.id);
      return {
        ...c,
        shared: list.length,
        ...count(list),
        // Typical gap inside each group (a median over all products is 0 whenever half are equal).
        cheaperPct: median(list.filter((x) => x.status === 'cheaper').map((x) => x.pct)),
        pricierPct: median(list.filter((x) => x.status === 'pricier').map((x) => x.pct)),
      };
    }),
    categories: [...cats]
      .map(([id, n]) => ({ id, label: productCategoryLabel(id as ProductCategoryId), count: n }))
      .sort((a, b) => b.count - a.count),
  };
}

export interface ItemsQuery {
  vs: string;
  status?: Status;
  category?: string;
  q?: string;
  sort: Sort;
  skip: number;
  take: number;
}

export async function compareItems(storeId: string, ownIds: string[], f: ItemsQuery) {
  const d = await getData(storeId, ownIds);
  const vs = f.vs === 'min' || d.competitors.some((c) => c.id === f.vs) ? f.vs : 'min';
  const tokens = searchTokens(f.q ?? '');
  const base = compared(
    d.rows.filter((r) => (!f.category || r.category === f.category) && tokens.every((t) => r.key.includes(t))),
    vs,
  );
  const list = f.status ? base.filter((x) => x.status === f.status) : base;
  const by: Record<Sort, (a: (typeof list)[number], b: (typeof list)[number]) => number> = {
    pct_desc: (a, b) => b.pct - a.pct || a.row.name.localeCompare(b.row.name),
    pct_asc: (a, b) => a.pct - b.pct || a.row.name.localeCompare(b.row.name),
    name: (a, b) => a.row.name.localeCompare(b.row.name),
    price_desc: (a, b) => b.row.mine - a.row.mine || a.row.name.localeCompare(b.row.name),
  };
  list.sort(by[f.sort]);
  return {
    total: list.length,
    counts: { all: base.length, ...count(base) },
    items: list.slice(f.skip, f.skip + f.take).map((x) => ({
      id: x.row.id,
      name: x.row.name,
      size: x.row.size,
      imageUrl: x.row.imageUrl,
      category: x.row.category,
      mine: x.row.mine,
      min: x.min,
      minStore: x.minStore,
      diff: x.diff,
      pct: x.pct,
      status: x.status,
      // A gap this big is more often two different pack sizes/types on one card than a real price gap.
      suspect: x.status !== 'same' && Math.max(x.row.mine, x.min) >= SUSPECT_RATIO * Math.min(x.row.mine, x.min),
      others: [...x.others].sort((a, b) => a.amount - b.amount),
    })),
  };
}
