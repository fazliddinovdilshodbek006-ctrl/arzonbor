import { MatchIndex } from '@arzonbor/shared';
import { prisma } from '../db.js';

export interface MergePair {
  reason: 'equal' | 'description' | 'detail' | 'main' | 'size' | 'partner';
  /** Removed: its prices move to `into`. */
  from: { id: string; name: string; stores: string[] };
  into: { id: string; name: string; stores: string[] };
}

/**
 * Finds the same product listed twice — once per store, e.g. "Pepsi 1,5 л" from
 * one store and "PEPSI 1.5L" from another — using the same rules as the file
 * import. Two products are merged only when no store prices both (a store
 * never sells the same thing twice on purpose), and the newer one moves into
 * the older one, so photos and checked names on the older one stay.
 */
export async function findMerges(): Promise<MergePair[]> {
  const products = await prisma.product.findMany({
    where: { prices: { some: {} } },
    select: { id: true, name: true, nameOriginal: true, createdAt: true, prices: { select: { storeId: true, amount: true } } },
    orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
  });
  const byId = new Map(products.map((p, i) => [p.id, { ...p, order: i, stores: new Set(p.prices.map((x) => x.storeId)) }]));
  const index = new MatchIndex(products.map((p) => ({ id: p.id, name: p.name, prices: p.prices.map((x) => x.amount) })));

  const gone = new Set<string>();
  const pairs: MergePair[] = [];
  // Newest first: each one looks for an older twin.
  for (const p of [...byId.values()].reverse()) {
    if (gone.has(p.id)) continue;
    const price = p.prices[0]?.amount ?? null;
    const m = index.find([p.name, p.nameOriginal ?? p.name], price, (id) => {
      const q = byId.get(id);
      return !q || id === p.id || gone.has(id) || q.order > p.order || [...p.stores].some((s) => q.stores.has(s));
    });
    if (!m || m.verdict !== 'same') continue;
    const q = byId.get(m.productId)!;
    pairs.push({
      reason: m.reason ?? 'detail',
      from: { id: p.id, name: p.name, stores: [...p.stores] },
      into: { id: q.id, name: q.name, stores: [...q.stores] },
    });
    gone.add(p.id);
    for (const s of p.stores) q.stores.add(s);
  }
  return pairs;
}

const lit = (v: string) => `'${v.replace(/'/g, "''")}'`;

/**
 * SQL that folds one product into another. Every statement is guarded, so a
 * pair that no longer applies (product gone, the target already has a price
 * from the same store) changes nothing. Used both by the admin button and by
 * migrations generated from findMerges().
 */
export function mergeSql(pair: MergePair, mergeId: string): string[] {
  const A = lit(pair.from.id);
  const B = lit(pair.into.id);
  const M = lit(mergeId);
  return [
    `INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT ${M}, a."id", b."id", a."name", b."name", ${lit(pair.reason)}, row_to_json(a)::text,
  COALESCE((SELECT string_agg(pr."id", ',') FROM "Price" pr WHERE pr."productId" = a."id"), ''), NOW()
FROM "Product" a, "Product" b
WHERE a."id" = ${A} AND b."id" = ${B}
  AND NOT EXISTS (SELECT 1 FROM "Price" x JOIN "Price" y ON x."storeId" = y."storeId" WHERE x."productId" = ${A} AND y."productId" = ${B}) ON CONFLICT ("id") DO NOTHING;`,
    `UPDATE "Price" SET "productId" = ${B} WHERE "productId" = ${A} AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M});`,
    // each store's price history goes with its price, so the history stays whole
    `UPDATE "PriceHistory" SET "productId" = ${B} WHERE "productId" = ${A} AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M});`,
    // shoppers' interest in the removed product counts for the one that stays
    `INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT ${B}, i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = ${A} AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M})
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";`,
    `DELETE FROM "CartItem" c WHERE c."productId" = ${A} AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M}) AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = ${B});`,
    `UPDATE "CartItem" SET "productId" = ${B} WHERE "productId" = ${A} AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M});`,
    `UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = ${B} AND a."id" = ${A} AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M});`,
    `DELETE FROM "Product" WHERE "id" = ${A} AND EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M});`,
  ];
}

/**
 * One store listed the same product twice under two codes ("Dadu muzqaymoq 110 g" and
 * "Dadu 110 g muzqaymoq"). A store cannot have two prices on one card, so the second
 * card's price and its own price history are saved in ProductMerge (for undo) and
 * removed; the card that stays keeps that store's other price and history.
 * Runs only when `from` has exactly one price, from `storeId`, and `into` has a
 * price from the same store.
 */
export function instoreMergeSql(fromId: string, intoId: string, storeId: string, mergeId: string): string[] {
  const A = lit(fromId);
  const B = lit(intoId);
  const S = lit(storeId);
  const M = lit(mergeId);
  const done = `EXISTS (SELECT 1 FROM "ProductMerge" WHERE "id" = ${M})`;
  return [
    `INSERT INTO "ProductMerge" ("id","fromId","intoId","fromName","intoName","reason","product","priceIds","createdAt")
SELECT ${M}, a."id", b."id", a."name", b."name", 'instore',
  json_build_object('product', row_to_json(a),
    'price', (SELECT row_to_json(pr) FROM "Price" pr WHERE pr."productId" = a."id"),
    'history', COALESCE((SELECT json_agg(h) FROM "PriceHistory" h WHERE h."productId" = a."id"), '[]'::json))::text,
  '', NOW()
FROM "Product" a, "Product" b
WHERE a."id" = ${A} AND b."id" = ${B}
  AND (SELECT count(*) FROM "Price" WHERE "productId" = ${A}) = 1
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = ${A} AND "storeId" = ${S})
  AND EXISTS (SELECT 1 FROM "Price" WHERE "productId" = ${B} AND "storeId" = ${S}) ON CONFLICT ("id") DO NOTHING;`,
    `DELETE FROM "PriceHistory" WHERE "productId" = ${A} AND ${done};`,
    `DELETE FROM "Price" WHERE "productId" = ${A} AND ${done};`,
    `INSERT INTO "ProductInterest" ("productId","day","points","opens","searches","carts")
SELECT ${B}, i."day", i."points", i."opens", i."searches", i."carts" FROM "ProductInterest" i
WHERE i."productId" = ${A} AND ${done}
ON CONFLICT ("productId","day") DO UPDATE SET "points" = "ProductInterest"."points" + EXCLUDED."points", "opens" = "ProductInterest"."opens" + EXCLUDED."opens",
  "searches" = "ProductInterest"."searches" + EXCLUDED."searches", "carts" = "ProductInterest"."carts" + EXCLUDED."carts";`,
    `DELETE FROM "CartItem" c WHERE c."productId" = ${A} AND ${done} AND EXISTS (SELECT 1 FROM "CartItem" d WHERE d."userId" = c."userId" AND d."productId" = ${B});`,
    `UPDATE "CartItem" SET "productId" = ${B} WHERE "productId" = ${A} AND ${done};`,
    `UPDATE "Product" b SET "imageUrl" = a."imageUrl" FROM "Product" a WHERE b."id" = ${B} AND a."id" = ${A} AND b."imageUrl" IS NULL AND a."imageUrl" IS NOT NULL AND ${done};`,
    `DELETE FROM "Product" WHERE "id" = ${A} AND ${done};`,
  ];
}

export async function applyMerges(pairs: MergePair[]): Promise<number> {
  let done = 0;
  for (const pair of pairs) {
    const id = `mg_${pair.from.id}_${Date.now().toString(36)}`;
    await prisma.$transaction(mergeSql(pair, id).map((sql) => prisma.$executeRawUnsafe(sql)));
    if (await prisma.productMerge.findUnique({ where: { id } })) done += 1;
  }
  return done;
}

/** Splits a merge: the removed product comes back with the prices it had and their history. */
export async function undoMerge(mergeId: string): Promise<boolean> {
  const m = await prisma.productMerge.findUnique({ where: { id: mergeId } });
  if (!m) return false;
  if (m.reason === 'instore') {
    // one store listed the product twice: the second card comes back with that
    // store's price and its own price history, exactly as they were saved
    await prisma.$transaction([
      prisma.$executeRaw`INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", (${m.product}::json)->'product') ON CONFLICT ("id") DO NOTHING`,
      prisma.$executeRaw`INSERT INTO "Price" SELECT * FROM json_populate_record(NULL::"Price", (${m.product}::json)->'price') ON CONFLICT DO NOTHING`,
      prisma.$executeRaw`INSERT INTO "PriceHistory" SELECT * FROM json_populate_recordset(NULL::"PriceHistory", (${m.product}::json)->'history') ON CONFLICT ("id") DO NOTHING`,
      prisma.productMerge.delete({ where: { id: m.id } }),
    ]);
    return true;
  }
  const ids = m.priceIds.split(',').filter(Boolean);
  // the stores whose prices go back take their price history back too
  const stores = ids.length ? (await prisma.price.findMany({ where: { id: { in: ids }, productId: m.intoId }, select: { storeId: true } })).map((p) => p.storeId) : [];
  await prisma.$transaction([
    prisma.$executeRaw`INSERT INTO "Product" SELECT * FROM json_populate_record(NULL::"Product", ${m.product}::json) ON CONFLICT ("id") DO NOTHING`,
    prisma.price.updateMany({ where: { id: { in: ids }, productId: m.intoId }, data: { productId: m.fromId } }),
    prisma.priceHistory.updateMany({ where: { productId: m.intoId, storeId: { in: stores } }, data: { productId: m.fromId } }),
    prisma.productMerge.delete({ where: { id: m.id } }),
  ]);
  return true;
}
