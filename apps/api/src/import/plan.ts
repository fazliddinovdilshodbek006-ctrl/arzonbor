import { randomUUID } from 'node:crypto';
import { Prisma, type ProductCategory } from '@prisma/client';
import {
  MatchIndex,
  buildSearchKey,
  classifyProduct,
  cleanProductName,
  guessProductCategory,
  type ImportLineDto,
  type ImportOptionsDto,
  type ImportPlanDto,
  type ImportResultDto,
  type ImportRowDto,
  type ProductCategoryId,
} from '@arzonbor/shared';
import { prisma } from '../db.js';
import { loadNameContext, refreshOutdatedNames } from '../names/pipeline.js';

/** A price that moves more than this share is held back as a likely typo in the file. */
const SUSPICIOUS_CHANGE = 0.5;

const isWeight = (unit?: string | null) => !!unit && /^(кг|kg|кгр|килограмм|kilogramm?)\.?$/i.test(unit.trim());

interface NewProduct {
  id: string;
  name: string;
  original: string;
  unit: string;
  category: ProductCategoryId;
  isApproximate: boolean;
}

interface Plan {
  dto: ImportPlanDto;
  priceUpdates: Array<{ priceId: string; amount: number; code: string | null }>;
  linkPrices: Array<{ productId: string; amount: number; code: string | null }>;
  newProducts: Array<NewProduct & { amount: number; code: string | null }>;
  missingPriceIds: string[];
  presentPriceIds: string[];
}

/**
 * Works out what a store's file changes, without writing anything:
 *  - rows whose code this store already has → price update;
 *  - new rows: non-groceries left out, unclear names held back, the rest
 *    joined to the same product of another store when there is one,
 *    otherwise a new product;
 *  - this store's products absent from the file → "rastada yo'q".
 * Stock numbers in the file are ignored: stores sell goods they never entered
 * as received, so a 0 or negative stock doesn't mean the shelf is empty.
 */
export async function planImport(storeId: string, input: ImportRowDto[], opts: ImportOptionsDto): Promise<Plan> {
  const store = await prisma.store.findUnique({ where: { id: storeId } });
  if (!store) throw Object.assign(new Error("Do'kon topilmadi"), { statusCode: 404 });

  const ctx = await loadNameContext();
  const own = await prisma.price.findMany({
    where: { storeId },
    select: { id: true, amount: true, externalCode: true, inStock: true, productId: true, product: { select: { name: true } } },
  });
  const byCode = new Map(own.filter((p) => p.externalCode).map((p) => [p.externalCode!, p]));
  const ownProducts = new Set(own.map((p) => p.productId));

  // Every priced product: what new rows may join (another store's), or
  // already have under another code (this store's — then the row is a repeat).
  const catalogue = await prisma.product.findMany({
    where: { prices: { some: {} } },
    select: { id: true, name: true, nameOriginal: true, prices: { select: { amount: true, storeId: true } } },
  });
  const index = new MatchIndex(catalogue.map((c) => ({ id: c.id, name: c.name, prices: c.prices.map((p) => p.amount) })));
  const catalogueName = new Map(catalogue.map((c) => [c.id, c.name]));
  const otherPrice = new Map(catalogue.map((c) => [c.id, c.prices.find((p) => p.storeId !== storeId)?.amount]));

  const dto: ImportPlanDto = {
    storeId,
    rows: input.length,
    updated: [],
    unchanged: 0,
    suspicious: [],
    linked: [],
    created: [],
    excluded: [],
    unknown: [],
    missing: [],
    skipped: 0,
  };
  const plan: Plan = { dto, priceUpdates: [], linkPrices: [], newProducts: [], missingPriceIds: [], presentPriceIds: [] };

  const seenCodes = new Set<string>();
  const seenNames = new Set<string>(own.map((p) => p.product.name.toLowerCase()));
  const joined = new Set<string>();
  for (const raw of input) {
    const name = String(raw.name ?? '').trim();
    const code = raw.code != null && String(raw.code).trim() ? String(raw.code).trim() : null;
    const price = typeof raw.price === 'number' && Number.isFinite(raw.price) ? Math.round(raw.price) : null;
    if (!name || !price || price <= 0 || (code && seenCodes.has(code))) {
      dto.skipped += 1;
      continue;
    }
    if (code) seenCodes.add(code);

    const existing = code ? byCode.get(code) : undefined;
    if (existing) {
      plan.presentPriceIds.push(existing.id);
      if (existing.amount === price) {
        dto.unchanged += 1;
        continue;
      }
      const line: ImportLineDto = { code, name, price, productId: existing.productId, productName: existing.product.name, oldPrice: existing.amount };
      const change = Math.abs(price - existing.amount) / existing.amount;
      if (change > SUSPICIOUS_CHANGE) {
        dto.suspicious.push(line);
        if (!opts.applySuspicious) continue;
      } else dto.updated.push(line);
      plan.priceUpdates.push({ priceId: existing.id, amount: price, code });
      continue;
    }

    const clean = cleanProductName(name, ctx.brands);
    const nameKey = clean.toLowerCase();
    if (seenNames.has(nameKey)) {
      dto.skipped += 1;
      continue;
    }
    seenNames.add(nameKey);
    const byWeight = isWeight(raw.unit);
    const cls = classifyProduct(clean, byWeight);
    if (cls && cls.group === 'excluded') {
      dto.excluded.push({ code, name, price, label: cls.label });
      continue;
    }

    const match = index.find([clean, name], price);
    if (match && match.verdict === 'same' && ownProducts.has(match.productId)) {
      // the store lists the same product twice (another code): keep the one it has
      dto.skipped += 1;
      continue;
    }
    if (match && match.verdict === 'same' && (joined.has(match.productId) || match.productId.startsWith('new:'))) {
      // another row of this file is already the same product (written in other words)
      dto.skipped += 1;
      continue;
    }
    if (match && match.verdict === 'same') {
      joined.add(match.productId);
      dto.linked.push({ code, name, price, label: cls?.label, productId: match.productId, productName: catalogueName.get(match.productId), otherPrice: otherPrice.get(match.productId) });
      plan.linkPrices.push({ productId: match.productId, amount: price, code });
      continue;
    }

    if (!cls) {
      dto.unknown.push({ code, name, price });
      if (!opts.includeUnknown) continue;
    } else dto.created.push({ code, name, price, label: cls.label });
    const category = cls?.section ?? guessProductCategory(clean);
    index.add({ id: `new:${plan.newProducts.length}`, name: clean, prices: [price] });
    plan.newProducts.push({
      id: `p_${randomUUID().replace(/-/g, '').slice(0, 20)}`,
      name: clean,
      original: name,
      unit: byWeight ? 'kg' : 'dona',
      category,
      isApproximate: byWeight && (category === 'MEVA_SABZAVOT' || category === 'GOSHT_KOLBASA'),
      amount: price,
      code,
    });
  }

  if (opts.markMissing !== false) {
    const present = new Set(plan.presentPriceIds);
    for (const p of own) {
      if (!present.has(p.id) && p.inStock) {
        dto.missing.push({ code: p.externalCode, name: p.product.name, price: p.amount, productId: p.productId });
        plan.missingPriceIds.push(p.id);
      }
    }
  }
  return plan;
}

const chunk = <T,>(list: T[], n: number) => Array.from({ length: Math.ceil(list.length / n) }, (_, i) => list.slice(i * n, i * n + n));

/** Writes a plan. New products get their Latin/Cyrillic names right after. */
export async function applyImport(storeId: string, input: ImportRowDto[], opts: ImportOptionsDto): Promise<ImportResultDto> {
  const plan = await planImport(storeId, input, opts);

  for (const part of chunk(plan.priceUpdates, 500)) {
    const values = part.map((u) => Prisma.sql`(${u.priceId}, ${u.amount}::int)`);
    await prisma.$executeRaw`
      UPDATE "Price" AS p SET "amount" = v.amount, "inStock" = true, "updatedAt" = NOW()
      FROM (VALUES ${Prisma.join(values)}) AS v(id, amount) WHERE p.id = v.id`;
  }
  // Products that are in the file again are on the shelf.
  for (const part of chunk(plan.presentPriceIds, 1000)) {
    await prisma.price.updateMany({ where: { id: { in: part }, inStock: false }, data: { inStock: true } });
  }

  for (const part of chunk(plan.newProducts, 500)) {
    await prisma.product.createMany({
      data: part.map((p) => ({
        id: p.id,
        name: p.name,
        nameOriginal: p.original,
        unit: p.unit,
        category: p.category as ProductCategory,
        isApproximate: p.isApproximate,
        searchKey: buildSearchKey([p.name, p.original]),
        searchExtra: p.original === p.name ? '' : p.original.toLowerCase(),
      })),
      skipDuplicates: true,
    });
  }

  const prices = [
    ...plan.linkPrices.map((l) => ({ productId: l.productId, amount: l.amount, code: l.code })),
    ...plan.newProducts.map((p) => ({ productId: p.id, amount: p.amount, code: p.code })),
  ];
  for (const part of chunk(prices, 1000)) {
    await prisma.price.createMany({
      data: part.map((p) => ({ productId: p.productId, storeId, amount: p.amount, currency: 'UZS', inStock: true, externalCode: p.code })),
      skipDuplicates: true,
    });
  }

  for (const part of chunk(plan.missingPriceIds, 1000)) {
    await prisma.price.updateMany({ where: { id: { in: part } }, data: { inStock: false } });
  }

  // New products start without Latin/Cyrillic names; make them now so they
  // look right straight away (anything left is finished before the next search).
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline && (await refreshOutdatedNames(1500)) > 0) {
    /* keep going */
  }

  return {
    updated: plan.priceUpdates.length,
    linked: plan.linkPrices.length,
    created: plan.newProducts.length,
    markedMissing: plan.missingPriceIds.length,
  };
}
