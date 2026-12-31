/**
 * Re-checks one store's lone cards (products only this store sells) against the
 * rest of the catalogue with the import matcher (AutoMatcher, the same rules a
 * new store file goes through), and lists what it would now do. Never writes to
 * the database. Use it after a store went in with an older matcher (Best Market,
 * Dec 31 2026) or before a branch of a known store goes in.
 *
 *   cd apps/api && npx tsx --env-file=.env scripts/relink-candidates.ts --store best-market --out ../../../relink-best
 *   options: --section MEVA_SABZAVOT   only that section, on both sides (reads far less from the database)
 *            --json dump.json          read a dump instead of the database:
 *                                      [{ id, names: [..], unit, category, prices: [{ storeId, amount }] }]
 *
 * Writes into --out (keep it outside this public repo: it holds stores' prices):
 *   1_bir_xil.txt / pairs.json  same product → can go to match-products.ts migration --accepted
 *   2_tam.txt                   another flavour of a product (same card, own product)
 *   3_ehtimoliy.txt             likely the same, a word apart (grade, origin, unbranded): a person decides
 *   4_narxi_keskin.txt          one name, clearly different price: a person decides
 * Reading the whole catalogue moves ~20-30 MB from the database: on the free
 * plan's monthly transfer prefer --section, or a dump made once.
 */
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { AutoMatcher, type AutoMatch } from '@arzonbor/shared';

interface Row {
  id: string;
  names: Array<string | null>;
  unit: string | null;
  category: string;
  prices: Array<{ storeId: string; amount: number }>;
}

const args = process.argv.slice(2);
const opt = (name: string) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 ? args[i + 1] : undefined;
};

async function load(section?: string): Promise<Row[]> {
  const json = opt('json');
  if (json) {
    const rows = JSON.parse(readFileSync(json, 'utf8')) as Row[];
    return section ? rows.filter((r) => r.category === section) : rows;
  }
  const { prisma } = await import('../src/db.js');
  const rows = await prisma.product.findMany({
    where: { prices: { some: {} }, ...(section ? { category: section as never } : {}) },
    select: { id: true, name: true, nameOriginal: true, nameLatin: true, nameCyrillic: true, nameRu: true, unit: true, category: true, prices: { select: { storeId: true, amount: true } } },
  });
  await prisma.$disconnect();
  return rows.map((r) => ({
    id: r.id,
    names: [r.name, r.nameOriginal, r.nameLatin, r.nameCyrillic, r.nameRu],
    unit: r.unit,
    category: r.category,
    prices: r.prices.map((p) => ({ storeId: p.storeId, amount: Number(p.amount) })),
  }));
}

async function main() {
  const store = opt('store');
  if (!store) throw new Error('--store <storeId> is required');
  const dir = opt('out') ?? 'relink';
  const rows = await load(opt('section'));
  const byId = new Map(rows.map((r) => [r.id, r]));
  const lone = rows.filter((r) => r.prices.length > 0 && r.prices.every((p) => p.storeId === store));
  // products this store already sells are not offered: one store, one price per card
  const others = rows.filter((r) => r.prices.some((p) => p.storeId !== store) && !r.prices.some((p) => p.storeId === store));
  const matcher = new AutoMatcher(
    others.map((r) => ({
      id: r.id,
      name: r.names.find(Boolean) ?? r.id,
      names: r.names,
      prices: r.prices.map((p) => p.amount),
      byWeight: r.unit === 'kg',
      category: r.category,
    })),
  );
  const show = (r: Row, own?: boolean) =>
    `${(r.names.find(Boolean) ?? r.id).replace(/\s+/g, ' ')} [${r.prices.filter((p) => !own || p.storeId === store).map((p) => `${own ? '' : `${p.storeId}:`}${p.amount}`).join(' ')}${r.unit === 'kg' ? ' kg' : ''}]`;
  const out: Record<AutoMatch['kind'], string[]> = { same: [], flavour: [], review: [], price: [] };
  const pairs: Array<{ from: string; into: string; kind: AutoMatch['kind']; gap: number; diff?: string[] }> = [];
  const taken = new Set<string>();
  for (const r of lone) {
    const price = r.prices[0].amount;
    const names = r.names.filter((n): n is string => !!n);
    const m = matcher.find(names, price, r.unit === 'kg', (id) => taken.has(id));
    if (!m) continue;
    // a product joins at most one of this store's cards; the rest wait for a person
    if (m.kind === 'same') taken.add(m.productId);
    pairs.push({ from: r.id, into: m.productId, kind: m.kind, gap: Math.round(m.gap * 100) / 100, ...(m.diff?.length ? { diff: m.diff } : {}) });
    out[m.kind].push(`${r.id} | ${show(r, true)} → ${m.productId} | ${show(byId.get(m.productId)!)} | x${m.gap.toFixed(2)}${m.diff?.length ? ` | farq: ${m.diff.join(' ')}` : ''}`);
  }
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, 'pairs.json'), JSON.stringify(pairs, null, 1));
  writeFileSync(join(dir, '1_bir_xil.txt'), out.same.join('\n') + '\n');
  writeFileSync(join(dir, '2_tam.txt'), out.flavour.join('\n') + '\n');
  writeFileSync(join(dir, '3_ehtimoliy.txt'), out.review.join('\n') + '\n');
  writeFileSync(join(dir, '4_narxi_keskin.txt'), out.price.join('\n') + '\n');
  console.log({ store, loneCards: lone.length, same: out.same.length, flavour: out.flavour.length, review: out.review.length, price: out.price.length, out: dir });
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
