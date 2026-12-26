import { classifyProduct, productCategoryLabel, PRODUCT_CATEGORIES, type ProductCategoryId } from '@arzonbor/shared';
import { prisma } from '../db.js';

/**
 * Store-owner panel: how the owner's stores compare with each other, and which
 * products need a person's eye (possible same product not linked, big price
 * gaps between branches, unclear name). Everything is worked out
 * from the live Price/Product tables, so a new price file shows up on its own.
 */

export type ProblemKind = 'pair' | 'price' | 'unclear';

export interface PanelPrice {
  storeId: string;
  amount: number;
}

export interface PanelProduct {
  id: string;
  name: string;
  category: ProductCategoryId;
  size: string | null;
  imageUrl: string | null;
  prices: PanelPrice[];
}

export interface Problem {
  kind: ProblemKind;
  product: PanelProduct;
  /** pair: the product in another branch that looks like the same thing */
  candidate?: PanelProduct;
  /** price: highest ÷ lowest; pair: name similarity 0–1 */
  ratio?: number;
  /** short Uzbek explanation shown under the item */
  why: string;
}

export interface Analysis {
  generatedAt: string;
  stores: {
    id: string;
    name: string;
    products: number;
    shared: number;
    onlyHere: number;
    /** average price vs. the middle price of the same product across branches, in % (100 = same) */
    priceIndex: number | null;
    cheapestShare: number | null;
    priciestShare: number | null;
  }[];
  overlap: { a: string; b: string; count: number }[];
  categories: { id: ProductCategoryId; label: string; perStore: Record<string, { products: number; index: number | null }> }[];
  gapBuckets: { label: string; count: number }[];
  recommendations: { kind: 'pricier' | 'missing'; storeId: string; title: string; detail: string; items: PanelProduct[] }[];
  problems: Problem[];
}

const PRICE_GAP = 1.5;

function sizeLabel(p: { sizeValue: number | null; sizeUnit: string | null }) {
  if (p.sizeValue == null || !p.sizeUnit) return null;
  return `${Number(p.sizeValue.toFixed(3))} ${p.sizeUnit}`;
}

/** Words that say what the product is (no pack sizes, numbers or filler). */
function words(searchKey: string): Set<string> {
  const first = searchKey.split('|')[0] ?? '';
  return new Set(
    first
      .split(/\s+/)
      .filter((w) => w.length >= 3 && !/\d/.test(w) && !FILLER.has(w)),
  );
}
const FILLER = new Set(['va', 'bilan', 'tamli', 'dona', 'pet', 'butilka', 'paket', 'shisha', 'idishda', 'butilkada', 'qadoqda']);

function median(values: number[]) {
  const s = [...values].sort((a, b) => a - b);
  const m = s.length >> 1;
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
}

const round = (n: number, d = 1) => Math.round(n * 10 ** d) / 10 ** d;

export async function analyseStores(storeIds: string[]): Promise<Analysis> {
  const [stores, rows] = await Promise.all([
    prisma.store.findMany({ where: { id: { in: storeIds } }, select: { id: true, name: true } }),
    prisma.product.findMany({
      where: { prices: { some: { storeId: { in: storeIds }, amount: { gt: 0 } } } },
      select: {
        id: true, name: true, category: true, imageUrl: true, searchKey: true, sizeValue: true, sizeUnit: true, isApproximate: true,
        prices: { where: { storeId: { in: storeIds }, amount: { gt: 0 } }, select: { storeId: true, amount: true } },
      },
    }),
  ]);
  stores.sort((a, b) => storeIds.indexOf(a.id) - storeIds.indexOf(b.id));

  const products = rows.map((r) => ({
    ...r,
    dto: {
      id: r.id,
      name: r.name,
      category: r.category as ProductCategoryId,
      size: sizeLabel(r),
      imageUrl: r.imageUrl,
      prices: r.prices.sort((a, b) => storeIds.indexOf(a.storeId) - storeIds.indexOf(b.storeId)),
    } satisfies PanelProduct,
  }));

  // ── Store comparison ──
  const stat = new Map(stores.map((s) => [s.id, { products: 0, shared: 0, ratios: [] as number[], cheapest: 0, priciest: 0 }]));
  const catStat = new Map<string, { products: number; ratios: number[] }>();
  const overlap = new Map<string, number>();
  const gaps: number[] = [];
  const pricier = new Map<string, { p: PanelProduct; ratio: number }[]>(stores.map((s) => [s.id, []]));

  for (const { dto } of products) {
    const prices = dto.prices;
    for (const pr of prices) {
      const st = stat.get(pr.storeId)!;
      st.products++;
      const ck = `${dto.category}:${pr.storeId}`;
      if (!catStat.has(ck)) catStat.set(ck, { products: 0, ratios: [] });
      catStat.get(ck)!.products++;
    }
    if (prices.length < 2) continue;
    const amounts = prices.map((p) => p.amount);
    const med = median(amounts);
    const lo = Math.min(...amounts);
    const hi = Math.max(...amounts);
    gaps.push(hi / lo);
    for (const pr of prices) {
      const st = stat.get(pr.storeId)!;
      st.shared++;
      st.ratios.push(pr.amount / med);
      catStat.get(`${dto.category}:${pr.storeId}`)!.ratios.push(pr.amount / med);
      if (hi > lo && pr.amount === lo) st.cheapest++;
      if (hi > lo && pr.amount === hi) st.priciest++;
      // 15%+ above the cheapest branch (but not a likely wrong link)
      if (pr.amount >= lo * 1.15 && hi / lo < PRICE_GAP) pricier.get(pr.storeId)!.push({ p: dto, ratio: pr.amount / lo });
    }
    for (let i = 0; i < prices.length; i++) {
      for (let j = i + 1; j < prices.length; j++) {
        const k = [prices[i].storeId, prices[j].storeId].sort().join('|');
        overlap.set(k, (overlap.get(k) ?? 0) + 1);
      }
    }
  }

  const avg = (xs: number[]) => (xs.length ? xs.reduce((a, b) => a + b, 0) / xs.length : null);
  const storeRows = stores.map((s) => {
    const st = stat.get(s.id)!;
    const a = avg(st.ratios);
    return {
      id: s.id,
      name: s.name,
      products: st.products,
      shared: st.shared,
      onlyHere: st.products - st.shared,
      priceIndex: a == null ? null : round(a * 100),
      cheapestShare: st.shared ? round((st.cheapest / st.shared) * 100) : null,
      priciestShare: st.shared ? round((st.priciest / st.shared) * 100) : null,
    };
  });

  const categories = PRODUCT_CATEGORIES.map((c) => ({
    id: c.id,
    label: productCategoryLabel(c.id),
    perStore: Object.fromEntries(
      stores.map((s) => {
        const cs = catStat.get(`${c.id}:${s.id}`);
        const a = cs ? avg(cs.ratios) : null;
        return [s.id, { products: cs?.products ?? 0, index: a == null || cs!.ratios.length < 5 ? null : round(a * 100) }];
      }),
    ),
  })).filter((c) => Object.values(c.perStore).some((v) => v.products > 0));

  const bucket = (lo: number, hi: number) => gaps.filter((g) => g >= lo && g < hi).length;
  const gapBuckets = [
    { label: 'Bir xil narx', count: gaps.filter((g) => g < 1.0001).length },
    { label: '10% gacha farq', count: bucket(1.0001, 1.1) },
    { label: '10–30% farq', count: bucket(1.1, 1.3) },
    { label: '30–50% farq', count: bucket(1.3, 1.5) },
    { label: '50%+ farq', count: gaps.filter((g) => g >= 1.5).length },
  ];

  // ── Recommendations ──
  const recommendations: Analysis['recommendations'] = [];
  const nameOf = (id: string) => stores.find((s) => s.id === id)?.name ?? id;
  for (const s of stores) {
    const list = pricier.get(s.id)!.sort((a, b) => b.ratio - a.ratio);
    if (list.length >= 5) {
      recommendations.push({
        kind: 'pricier',
        storeId: s.id,
        title: `${nameOf(s.id)}: ${list.length} ta mahsulot boshqa filialdan 15%+ qimmat`,
        detail: "Xaridor ilovada arzonroq filialni ko'radi. Narxni tenglashtirish yoki bu farqni ataylab qoldirishni ko'rib chiqing.",
        items: list.slice(0, 20).map((x) => x.p),
      });
    }
  }
  if (stores.length >= 3) {
    for (const s of stores) {
      const missing = products
        .filter(({ dto }) => dto.prices.length === stores.length - 1 && !dto.prices.some((p) => p.storeId === s.id))
        .map((x) => x.dto);
      if (missing.length >= 5) {
        recommendations.push({
          kind: 'missing',
          storeId: s.id,
          title: `${nameOf(s.id)}: ${missing.length} ta mahsulot yo'q, qolgan ${stores.length - 1} filialda esa bor`,
          detail: "Boshqa barcha filiallaringizda sotiladigan mahsulotlar. Bu filialga qo'shish yoki nomi boshqacha yozilganini tekshirish kerak.",
          items: missing.slice(0, 20),
        });
      }
    }
  }

  // ── Problems ──
  const problems: Problem[] = [];

  // Big gap between branches: often two different things linked, or a typo in a price.
  for (const { dto } of products) {
    if (dto.prices.length < 2) continue;
    const amounts = dto.prices.map((p) => p.amount);
    const ratio = Math.max(...amounts) / Math.min(...amounts);
    if (ratio >= PRICE_GAP) {
      problems.push({
        kind: 'price',
        product: dto,
        ratio: round(ratio, 2),
        why: `Filiallar orasida narx ${round(ratio, 1)} barobar farq qiladi. Yo narxda xato bor, yo boshqa-boshqa mahsulotlar bir-biriga bog'lanib qolgan.`,
      });
    }
  }

  // Name doesn't say what it is: no known product type, no pack size, very few words.
  for (const p of products) {
    if (p.isApproximate) continue;
    const w = words(p.searchKey);
    if (!classifyProduct(p.name) && p.sizeValue == null && w.size <= 2) {
      problems.push({
        kind: 'unclear',
        product: p.dto,
        // one store: the ones even we could not place in a section come first
        ...(stores.length < 2 ? { ratio: p.category === 'ANIQLANMAGAN' ? 1 : 0 } : {}),
        why: "Nomidan nimaligi va hajmi tushunarsiz. Mahsulot turini va o'lchamini yozib qo'ying (masalan: \"pechenye 200 g\").",
      });
    }
  }

  // Only in one branch, but another branch has something with nearly the same name and size.
  const multi = products.filter((p) => p.prices.length >= 1);
  const index = new Map<string, typeof multi>();
  for (const p of multi) {
    for (const w of words(p.searchKey)) {
      if (!index.has(w)) index.set(w, []);
      index.get(w)!.push(p);
    }
  }
  const pairsSeen = new Set<string>();
  for (const p of products) {
    if (p.prices.length !== 1) continue;
    const own = p.prices[0];
    const pw = words(p.searchKey);
    if (pw.size === 0) continue;
    const seen = new Set<string>();
    let best: { c: (typeof multi)[number]; score: number } | null = null;
    for (const w of pw) {
      const list = index.get(w);
      if (!list || list.length > 400) continue; // very common word, says nothing
      for (const c of list) {
        if (c.id === p.id || seen.has(c.id)) continue;
        seen.add(c.id);
        if (c.prices.some((x) => x.storeId === own.storeId)) continue;
        if ((c.sizeValue ?? -1) !== (p.sizeValue ?? -1) || (c.sizeUnit ?? '') !== (p.sizeUnit ?? '')) continue;
        const cw = words(c.searchKey);
        let common = 0;
        for (const x of pw) if (cw.has(x)) common++;
        const score = common / (pw.size + cw.size - common);
        const cMin = Math.min(...c.prices.map((x) => x.amount));
        const priceClose = own.amount / cMin < 1.6 && cMin / own.amount < 1.6;
        if (score >= 0.6 && priceClose && (!best || score > best.score)) best = { c, score };
      }
    }
    // A pair of two single-branch products is listed once.
    if (best && !(best.c.prices.length === 1 && pairsSeen.has(`${best.c.id}|${p.id}`))) {
      pairsSeen.add(`${p.id}|${best.c.id}`);
      problems.push({
        kind: 'pair',
        product: p.dto,
        candidate: best.c.dto,
        ratio: round(best.score, 2),
        why: "Faqat bitta filialda turibdi, lekin boshqa filialda nomi va o'lchami juda o'xshash mahsulot bor. Bir xil bo'lsa, ikkalasi bitta mahsulot sifatida solishtiriladi.",
      });
    }
  }

  problems.sort((a, b) => (b.ratio ?? 0) - (a.ratio ?? 0));

  return {
    generatedAt: new Date().toISOString(),
    stores: storeRows,
    overlap: [...overlap].map(([k, count]) => {
      const [a, b] = k.split('|');
      return { a, b, count };
    }),
    categories,
    gapBuckets,
    recommendations,
    problems,
  };
}

const cache = new Map<string, { at: number; data: Promise<Analysis> }>();
/** Same answer for 30 minutes (the numbers only change when a price file is imported). */
export function getAnalysis(storeIds: string[], fresh = false): Promise<Analysis> {
  const key = storeIds.join(',');
  const hit = cache.get(key);
  if (!fresh && hit && Date.now() - hit.at < 30 * 60_000) return hit.data;
  const data = analyseStores(storeIds);
  cache.set(key, { at: Date.now(), data });
  data.catch(() => cache.delete(key));
  return data;
}

/**
 * After the owner merged two products: drop problems about the removed one
 * from the cached answer, instead of working everything out again (which
 * made each "Ha" take seconds).
 */
export function forgetProducts(storeIds: string[], productIds: string[]) {
  const hit = cache.get(storeIds.join(','));
  if (!hit) return;
  const gone = new Set(productIds);
  hit.data = hit.data.then((a) => ({
    ...a,
    problems: a.problems.filter((p) => !gone.has(p.product.id) && !(p.candidate && gone.has(p.candidate.id))),
  }));
}
