/**
 * Cross-store product matching, in two steps.
 *
 * 1) find — list candidate twins for the cards one store sells alone:
 *      npx tsx --env-file=.env scripts/match-products.ts find --store vodiy-market --out match/
 *    (reads the database in DATABASE_URL; `--json dump.json` reads a dump instead:
 *     [{ id, names: [..], brand, prices: [{ storeId, amount }], hasImage }])
 *    Writes match/candidates.json and match/candidates.txt, one line per pair:
 *      idx | tier | from name [stores price] || into name [stores price] | brand/size/flavour | notes
 *    A person checks the list (auto lines too) and writes the accepted pairs to
 *    accepted.json as [{ "from": id, "into": id }] (or ["from", "into"] pairs).
 *
 * 2) migration — turn the accepted pairs into a migration:
 *      npx tsx --env-file=.env scripts/match-products.ts migration --accepted accepted.json \
 *        --prefix mgx7_ --out prisma/migrations/<stamp>_name/migration.sql [--json dump.json]
 *    Pairs are folded into clusters so no store ends up with two prices on one
 *    card; the target is the card with a photo, then the one with more stores.
 *    A second card of a store that already joined the target is folded in-store
 *    (its price kept in ProductMerge for undo). Every merge is logged in
 *    ProductMerge and can be split back from the admin page.
 */
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, join } from 'node:path';
import { findCrossStoreMatches, type StoreProduct } from '../src/match/crossStore.js';

const args = process.argv.slice(2);
const cmd = args[0];
const opt = (name: string) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 ? args[i + 1] : undefined;
};

async function load(): Promise<StoreProduct[]> {
  const json = opt('json');
  if (json) return JSON.parse(readFileSync(json, 'utf8'));
  const { prisma } = await import('../src/db.js');
  const rows = await prisma.product.findMany({
    select: {
      id: true, name: true, nameOriginal: true, nameLatin: true, nameCyrillic: true, nameRu: true, brand: true, imageUrl: true,
      prices: { select: { storeId: true, amount: true } },
    },
  });
  await prisma.$disconnect();
  return rows.map((r) => ({
    id: r.id,
    names: [r.name, r.nameOriginal, r.nameLatin, r.nameCyrillic, r.nameRu],
    brand: r.brand,
    prices: r.prices.map((p) => ({ storeId: p.storeId, amount: Number(p.amount) })),
    hasImage: !!r.imageUrl,
  }));
}

const fmt = (p: StoreProduct) =>
  `${(p.names.find(Boolean) ?? p.id).replace(/\s+/g, ' ')} [${p.prices.map((x) => `${x.storeId}:${Math.round(x.amount / 100) / 10}k`).join(' ')}]${p.hasImage ? ' *' : ''}`;

async function find() {
  const store = opt('store');
  if (!store) throw new Error('--store <storeId> is required');
  const dir = opt('out') ?? 'match';
  const products = await load();
  const byId = new Map(products.map((p) => [p.id, p]));
  const list = findCrossStoreMatches(products, {
    isSource: (p) => p.prices.length > 0 && p.prices.every((x) => x.storeId === store),
    perSource: Number(opt('per') ?? 2),
  });
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, 'candidates.json'), JSON.stringify(list, null, 1));
  const lines = list.map((c, i) =>
    [
      i,
      c.tier,
      `${fmt(byId.get(c.fromId)!)} || ${fmt(byId.get(c.intoId)!)}`,
      `b:${c.brand} s:${c.size} t:${c.flavor} x${c.ratio ?? '?'}${c.importVerdict ? ` imp:${c.importVerdict}` : ''}`,
      [...c.notes, c.onlyFrom.length || c.onlyInto.length ? `-${c.onlyFrom.join(',')} +${c.onlyInto.join(',')}` : ''].filter(Boolean).join('; '),
    ].join(' | '),
  );
  writeFileSync(join(dir, 'candidates.txt'), lines.join('\n') + '\n');
  const sources = new Set(list.map((c) => c.fromId)).size;
  console.log(`${list.length} candidates for ${sources} cards (${list.filter((c) => c.tier === 'auto').length} auto)`);
}

async function migration() {
  const file = opt('accepted');
  const out = opt('out');
  const prefix = opt('prefix');
  if (!file || !out || !prefix) throw new Error('--accepted, --out and --prefix are required');
  const raw: Array<{ from: string; into: string } | [string, string]> = JSON.parse(readFileSync(file, 'utf8'));
  const pairs = raw.map((x) => (Array.isArray(x) ? { from: x[0], into: x[1] } : x));
  // dedupe.ts opens the database client, so it loads only here
  const { instoreMergeSql, mergeSql } = await import('../src/import/dedupe.js');
  const products = await load();
  const byId = new Map(products.map((p) => [p.id, p]));

  // clusters (union-find), then one target per cluster
  const parent = new Map<string, string>();
  const root = (x: string): string => {
    const p = parent.get(x) ?? x;
    if (p === x) return x;
    const r = root(p);
    parent.set(x, r);
    return r;
  };
  for (const { from, into } of pairs) if (byId.has(from) && byId.has(into)) parent.set(root(from), root(into));
  const clusters = new Map<string, string[]>();
  for (const id of new Set(pairs.flatMap((p) => [p.from, p.into]))) {
    if (!byId.has(id)) continue;
    const r = root(id);
    clusters.set(r, [...(clusters.get(r) ?? []), id]);
  }
  const rank = (id: string) => {
    const p = byId.get(id)!;
    return (p.hasImage ? 1000 : 0) + p.prices.length;
  };
  const sql: string[] = [];
  let cross = 0;
  let instore = 0;
  let skipped = 0;
  for (const ids of clusters.values()) {
    ids.sort((a, b) => rank(b) - rank(a) || a.localeCompare(b));
    const target = byId.get(ids[0])!;
    const stores = new Set(target.prices.map((x) => x.storeId));
    for (const id of ids.slice(1)) {
      const p = byId.get(id)!;
      const own = p.prices.map((x) => x.storeId);
      const name = (q: StoreProduct) => (q.names.find(Boolean) ?? q.id).replace(/\s+/g, ' ').slice(0, 90);
      if (!own.some((s) => stores.has(s))) {
        sql.push(`-- ${name(p)} → ${name(target)}`);
        sql.push(...mergeSql({ reason: 'detail', from: { id, name: name(p), stores: own }, into: { id: target.id, name: name(target), stores: [...stores] } }, `${prefix}${id}`), '');
        for (const s of own) stores.add(s);
        cross++;
      } else if (own.length === 1) {
        // the store already sells the target: its second card of the same product folds in-store
        sql.push(`-- in-store ${own[0]}: ${name(p)} → ${name(target)}`);
        sql.push(...instoreMergeSql(id, target.id, own[0], `${prefix}i_${id}`), '');
        instore++;
      } else skipped++;
    }
  }
  const head = [
    `-- Generated by apps/api/scripts/match-products.ts from ${basename(file)}: ${cross} cross-store merges, ${instore} in-store.`,
    '-- Pairs were found by src/match/crossStore.ts and checked by hand (same brand, flavour, size; price close).',
    '-- Each merge is logged in "ProductMerge" (admin "Birlashtirilganlar" page can split it again).',
    '',
  ];
  mkdirSync(join(out, '..'), { recursive: true });
  writeFileSync(out, [...head, ...sql].join('\n'));
  console.log(`${cross} cross, ${instore} in-store, ${skipped} skipped (a store would repeat)`);
}

if (cmd === 'find') await find();
else if (cmd === 'migration') await migration();
else console.log('usage: match-products.ts find --store <id> [--json dump.json] [--out dir] | migration --accepted f --prefix p --out file [--json dump.json]');
