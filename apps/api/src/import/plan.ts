import { randomUUID } from 'node:crypto';
import { Prisma, type ProductCategory } from '@prisma/client';
import {
  MatchIndex,
  buildProductNameForms,
  buildSearchKey,
  checkImportSafety,
  classifyProduct,
  cleanProductName,
  fixShopSpelling,
  guessKnownCategory,
  importKey,
  isJunkPrice,
  junkPriceReason,
  parseSavedMapping,
  productCategoryLabel,
  unconfirmedBlockers,
  type ImportLineDto,
  type ImportOptionsDto,
  type ImportPlanDto,
  type ImportResultDto,
  type ImportRowDto,
  type ProductCategoryId,
} from '@arzonbor/shared';
import { prisma } from '../db.js';
import { planNewRows, type AutoRow, type FamilyPlan } from './autoPlan.js';
import { loadMergedCodes } from './mergedCodes.js';
import { loadNameContext, refreshOutdatedNames } from '../names/pipeline.js';
import { planChangeStates, priceKey, writePriceHistory, type PriceChange } from '../pricing/history.js';

/** A price that moves more than this share is held back as a likely typo in the file. */
const SUSPICIOUS_CHANGE = 0.5;

const isWeight = (unit?: string | null) => !!unit && /^(кг|kg|кгр|килограмм|kilogramm?)\.?$/i.test(unit.trim());

/** App section → the master base's section name (for products a file adds to the base). */
export const MASTER_SECTION: Record<ProductCategoryId, string> = {
  MEVA_SABZAVOT: 'Meva va sabzavot',
  SUT_TUXUM: 'Sut va tuxum',
  NON: 'Non va qandolat',
  YORMA_DON: 'Yorma, un va makaron',
  ICHIMLIK: 'Ichimliklar',
  MAISHIY_KIMYO: 'Maishiy kimyo va tozalash',
  GOSHT_KOLBASA: "Go'sht va baliq",
  SHIRINLIK_GAZAK: 'Shirinliklar',
  GIGIYENA: "Gigiyena va go'zallik",
  BOLALAR: 'Bolalar mahsulotlari',
  UY_BUYUMLARI: 'Boshqa tovarlar',
  HAYVONLAR: 'Hayvonlar uchun',
  OYINCHOQLAR: 'Boshqa tovarlar',
  KANSTOVARLAR: 'Boshqa tovarlar',
  ELEKTRONIKA: 'Boshqa tovarlar',
  ANIQLANMAGAN: 'Aniqlanmagan',
};
/** The master base's section → app section (for a master product the app doesn't show yet). */
const APP_SECTION: Record<string, ProductCategoryId> = {
  ...Object.fromEntries(Object.entries(MASTER_SECTION).map(([k, v]) => [v, k as ProductCategoryId])),
  'Choy va kofe': 'ICHIMLIK',
  'Gazaklar va quruq mevalar': 'SHIRINLIK_GAZAK',
  "Yog', sous va ziravor": 'YORMA_DON',
  'Konserva va tez tayyor ovqat': 'YORMA_DON',
  // Three app sections share this master section; new products default to household goods.
  'Boshqa tovarlar': 'UY_BUYUMLARI',
};

/** The next free barcode in the owner's 200… EAN-13 series. */
export function nextBarcode(prev: string): string {
  const body = String(BigInt(prev.slice(0, 12)) + 1n).padStart(12, '0');
  let sum = 0;
  body.split('').forEach((d, i) => (sum += Number(d) * (i % 2 === 0 ? 1 : 3)));
  return body + String((10 - (sum % 10)) % 10);
}

/**
 * A row without a store code still needs a stable key, or its price could
 * never be updated by the next file: the name, folded (script, apostrophes,
 * spacing), stands in for the code.
 */
const nameCode = (name: string) => `nom:${importKey(name).replace(/\s+/g, ' ').trim()}`.slice(0, 190);

interface NewProduct {
  id: string;
  name: string;
  original: string;
  unit: string;
  category: ProductCategoryId;
  isApproximate: boolean;
  /** The master product it is (existing), or a new barcode to add to the base. */
  barcode: string;
  newMaster: { section: string; subsection: string } | null;
  /** The flavour card it stands on. */
  familyId?: string | null;
  variantLabel?: string | null;
}

interface Plan {
  dto: ImportPlanDto;
  priceUpdates: Array<{ priceId: string; productId: string; amount: number; code: string | null }>;
  linkPrices: Array<{ productId: string; amount: number; code: string | null }>;
  newProducts: Array<NewProduct & { amount: number; code: string | null }>;
  /** Store code → master barcode links to add. */
  newLinks: Array<{ storeCode: string; barcode: string }>;
  missingPriceIds: string[];
  presentPriceIds: string[];
  /** Flavour cards to open before the products. */
  families: FamilyPlan[];
}

/**
 * Works out what a store's file changes, without writing anything:
 *  - rows whose code this store already has → price update;
 *  - rows whose code the master base already maps for this store → joined to
 *    that product straight away (no name matching, nothing re-cleaned);
 *  - other new rows: non-groceries left out, unclear names held back, the rest
 *    joined to the same product of another store when there is one (and the
 *    store code added to the master base), otherwise a new product — added to
 *    the master base with the next barcode, marked "tekshirilmagan" (not checked yet, internal only);
 *    (with opts.auto these rows are settled in autoPlan.ts instead: nothing is
 *    left out for its kind, names are written in Uzbek, flavours share a card);
 *  - this store's products absent from the file → "rastada yo'q";
 *  - the safety check over all of it.
 * Stock numbers in the file are ignored: stores sell goods they never entered
 * as received, so a 0 or negative stock doesn't mean the shelf is empty.
 */
export async function planImport(storeId: string, input: ImportRowDto[], opts: ImportOptionsDto): Promise<Plan> {
  const store = await prisma.store.findUnique({ where: { id: storeId } });
  if (!store) throw Object.assign(new Error("Do'kon topilmadi"), { statusCode: 404 });

  const ctx = await loadNameContext();
  const own = await prisma.price.findMany({
    where: { storeId },
    select: { id: true, amount: true, externalCode: true, inStock: true, productId: true, product: { select: { name: true, nameOriginal: true } } },
  });
  const byCode = new Map(own.filter((p) => p.externalCode).map((p) => [p.externalCode!, p]));
  const ownProducts = new Set(own.map((p) => p.productId));
  // Every row is a code this store already has (the hourly YesPos sync sends only those):
  // such rows only change prices, so the master base and the whole catalogue are not read.
  // That catalogue is ~15 MB per read, and Neon's free plan counts every byte sent.
  const onlyKnown = !opts.auto && input.length > 0 && input.every((r) => r.code != null && byCode.has(String(r.code).trim()));

  // The master base: this store's code → barcode, and barcode ↔ app product
  // (through any store's price row whose code the base maps).
  const masterByCode = new Map((onlyKnown ? [] : await prisma.masterLink.findMany({ where: { storeId }, select: { storeCode: true, barcode: true } })).map((l) => [l.storeCode, l.barcode]));
  const barcodeProduct = onlyKnown ? [] : await prisma.$queryRaw<Array<{ barcode: string; productId: string }>>`
    SELECT DISTINCT ON (l."barcode") l."barcode", p."productId"
    FROM "MasterLink" l JOIN "Price" p ON p."storeId" = l."storeId" AND p."externalCode" = l."storeCode"
    ORDER BY l."barcode", p."productId"`;
  const productByBarcode = new Map(barcodeProduct.map((r) => [r.barcode, r.productId]));
  const barcodeByProduct = new Map<string, string>();
  for (const r of barcodeProduct) if (!barcodeByProduct.has(r.productId)) barcodeByProduct.set(r.productId, r.barcode);
  const masterNeeded = [...masterByCode.values()].filter((b) => !productByBarcode.has(b));
  const masterRows = masterNeeded.length
    ? await prisma.masterProduct.findMany({ where: { barcode: { in: masterNeeded } }, select: { barcode: true, nameLatin: true, section: true, unit: true } })
    : [];
  const masterInfo = new Map(masterRows.map((m) => [m.barcode, m]));
  const lastBarcode =
    (onlyKnown ? undefined : (await prisma.$queryRaw<Array<{ max: string | null }>>`SELECT max("barcode") AS max FROM "MasterProduct" WHERE "barcode" ~ '^200[0-9]{10}$'`)[0]?.max) ?? '2000000000008';
  let barcodeCursor = lastBarcode;

  // Every priced product: what new rows may join (another store's), or
  // already have under another code (this store's — then the row is a repeat).
  const catalogue = onlyKnown ? [] : await prisma.product.findMany({
    where: { prices: { some: {} } },
    select: {
      id: true,
      name: true,
      nameOriginal: true,
      nameLatin: true,
      nameCyrillic: true,
      nameRu: true,
      category: true,
      familyId: true,
      variantLabel: true,
      unit: true,
      prices: { select: { amount: true, storeId: true } },
    },
  });
  // every form of the name takes part: a store writing "Qahva qora karta" meets "КОФЕ ЧЕРНАЯ КАРТА"
  const index = new MatchIndex(
    (opts.auto ? [] : catalogue).map((c) => ({
      id: c.id,
      name: c.name,
      names: [c.nameOriginal, c.nameLatin, c.nameCyrillic, c.nameRu].filter((n): n is string => !!n),
      prices: c.prices.map((p) => p.amount),
      category: c.category,
    })),
  );
  const catalogueName = new Map(catalogue.map((c) => [c.id, c.name]));
  const otherPrice = new Map(catalogue.map((c) => [c.id, c.prices.find((p) => p.storeId !== storeId)?.amount]));

  // Codes this store listed twice that were merged into one card (reason 'instore', see dedupe.ts):
  // such a code in the file is that card again, never a new product (followed through later merges).
  const mergedCodes = onlyKnown ? new Map<string, string>() : await loadMergedCodes(storeId);
  const choices = opts.reviewChoices ?? {};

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
    review: [],
    skipped: 0,
    safety: [],
  };
  const plan: Plan = { dto, priceUpdates: [], linkPrices: [], newProducts: [], newLinks: [], missingPriceIds: [], presentPriceIds: [], families: [] };

  const seenCodes = new Set<string>();
  const seenNames = new Set<string>(own.map((p) => p.product.name.toLowerCase()));
  // the store's own wording too: a part sent twice, or a name repeated in a later part, is not new
  if (opts.auto) for (const p of own) if (p.product.nameOriginal) seenNames.add(cleanProductName(fixShopSpelling(p.product.nameOriginal), ctx.brands).toLowerCase());
  const joined = new Set<string>();
  /** Rows nobody has seen yet, settled after the loop (autoPlan.ts). */
  const fresh: AutoRow[] = [];
  const pending: number[] = [];
  for (const [at, raw] of input.entries()) {
    const name = String(raw.name ?? '').trim();
    const fileCode = raw.code != null && String(raw.code).trim() ? String(raw.code).trim() : null;
    const price = typeof raw.price === 'number' && Number.isFinite(raw.price) ? Math.round(raw.price) : null;
    const code = fileCode ?? (name ? nameCode(name) : null);
    if (!name || !price || price <= 0 || (code && seenCodes.has(code))) {
      dto.skipped += 1;
      continue;
    }
    if (code) seenCodes.add(code);

    const existing = code ? byCode.get(code) : undefined;
    // A placeholder price (999 999, 86 so'm...) never becomes the live price:
    // the product keeps the price it had (and stays in stock), a new row is not added.
    if (isJunkPrice(price)) {
      if (existing) plan.presentPriceIds.push(existing.id);
      (dto.held ??= []).push({ code, name, price, label: junkPriceReason(price)!, ...(existing ? { productId: existing.productId, productName: existing.product.name, oldPrice: existing.amount } : {}) });
      continue;
    }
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
      plan.priceUpdates.push({ priceId: existing.id, productId: existing.productId, amount: price, code });
      continue;
    }

    // A second code of a card this store already has (merged earlier): count it, open nothing.
    // When the store no longer prices that card, the code's price goes back onto it.
    const mergedInto = code ? mergedCodes.get(code) : undefined;
    if (mergedInto) {
      if (ownProducts.has(mergedInto) || joined.has(mergedInto)) {
        dto.skipped += 1;
        continue;
      }
      joined.add(mergedInto);
      dto.linked.push({ code, name, price, productId: mergedInto, productName: catalogueName.get(mergedInto), otherPrice: otherPrice.get(mergedInto), via: 'merged' });
      plan.linkPrices.push({ productId: mergedInto, amount: price, code });
      continue;
    }

    // Already in the master base for this store: join without matching names.
    const mapped = code ? masterByCode.get(code) : undefined;
    if (mapped) {
      const productId = productByBarcode.get(mapped);
      if (productId && (ownProducts.has(productId) || joined.has(productId))) {
        dto.skipped += 1;
        continue;
      }
      if (productId) {
        joined.add(productId);
        dto.linked.push({ code, name, price, productId, productName: catalogueName.get(productId), otherPrice: otherPrice.get(productId), via: 'master', barcode: mapped });
        plan.linkPrices.push({ productId, amount: price, code });
        continue;
      }
      // in the base but not in the app yet: show it under the base's own name
      const m = masterInfo.get(mapped);
      if (m) {
        const category = APP_SECTION[m.section] ?? guessKnownCategory(m.nameLatin) ?? 'ANIQLANMAGAN';
        const byWeight = m.unit === 'kg' || isWeight(raw.unit);
        dto.created.push({ code, name: m.nameLatin, price, label: m.section, via: 'master', barcode: mapped });
        plan.newProducts.push({
          id: `p_${randomUUID().replace(/-/g, '').slice(0, 20)}`,
          name: m.nameLatin,
          original: name,
          unit: byWeight ? 'kg' : 'dona',
          category,
          isApproximate: byWeight && (category === 'MEVA_SABZAVOT' || category === 'GOSHT_KOLBASA'),
          barcode: mapped,
          newMaster: null,
          amount: price,
          code,
        });
        continue;
      }
    }

    if (opts.auto) {
      if (opts.part === 'known') pending.push(at);
      else fresh.push({ code, name, price, byWeight: isWeight(raw.unit) });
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

    const match = index.find([clean, name], price, undefined, cls?.section);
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
    if (match && match.verdict === 'unsure') {
      // not sure it is the same product: a person decides; until then nothing is opened
      const choice = code ? choices[code] : undefined;
      const candidate = match.productId.startsWith('new:') ? plan.newProducts[Number(match.productId.slice(4))] : undefined;
      if (choice === 'same') {
        if (candidate || ownProducts.has(match.productId) || joined.has(match.productId)) {
          dto.skipped += 1;
          continue;
        }
        joined.add(match.productId);
        const barcode = barcodeByProduct.get(match.productId);
        dto.linked.push({ code, name, price, label: cls?.label, productId: match.productId, productName: catalogueName.get(match.productId), otherPrice: otherPrice.get(match.productId), via: 'review', barcode });
        plan.linkPrices.push({ productId: match.productId, amount: price, code });
        if (barcode && code) plan.newLinks.push({ storeCode: code, barcode });
        continue;
      }
      if (choice !== 'new') {
        dto.review.push({
          code,
          name,
          price,
          label: cls?.label,
          productId: candidate ? undefined : match.productId,
          productName: candidate ? candidate.name : catalogueName.get(match.productId),
          otherPrice: candidate ? candidate.amount : otherPrice.get(match.productId),
          why: match.unsure ?? 'words',
          diff: match.diff,
        });
        continue;
      }
    }
    if (match && match.verdict === 'same') {
      joined.add(match.productId);
      const barcode = barcodeByProduct.get(match.productId);
      dto.linked.push({ code, name, price, label: cls?.label, productId: match.productId, productName: catalogueName.get(match.productId), otherPrice: otherPrice.get(match.productId), via: 'name', barcode });
      plan.linkPrices.push({ productId: match.productId, amount: price, code });
      if (barcode && code) plan.newLinks.push({ storeCode: code, barcode });
      continue;
    }

    if (!cls) {
      dto.unknown.push({ code, name, price });
      if (!opts.includeUnknown) continue;
    }
    // A name that says nothing about what it is goes to the admin-only section, not a guessed one.
    const category = cls?.section ?? guessKnownCategory(clean) ?? 'ANIQLANMAGAN';
    barcodeCursor = nextBarcode(barcodeCursor);
    if (cls) dto.created.push({ code, name, price, label: cls.label, via: 'name', barcode: barcodeCursor });
    index.add({ id: `new:${plan.newProducts.length}`, name: clean, prices: [price] });
    plan.newProducts.push({
      id: `p_${randomUUID().replace(/-/g, '').slice(0, 20)}`,
      name: clean,
      original: name,
      unit: byWeight ? 'kg' : 'dona',
      category,
      isApproximate: byWeight && (category === 'MEVA_SABZAVOT' || category === 'GOSHT_KOLBASA'),
      barcode: barcodeCursor,
      newMaster: { section: MASTER_SECTION[category] ?? 'Boshqa tovarlar', subsection: cls?.label ?? 'Tekshirilmagan' },
      amount: price,
      code,
    });
  }

  if (opts.part === 'known') dto.pending = pending;
  if (fresh.length) {
    const auto = planNewRows(dto, fresh, catalogue, {
      storeId,
      brands: ctx.brands,
      dict: ctx.dict,
      choices,
      ownProducts,
      joined,
      seenNames,
      barcodeOf: (id) => barcodeByProduct.get(id),
    });
    plan.families = auto.families;
    for (const l of auto.links) {
      plan.linkPrices.push(l);
      const barcode = barcodeByProduct.get(l.productId);
      if (barcode && l.code) plan.newLinks.push({ storeCode: l.code, barcode });
    }
    for (const p of auto.created) {
      barcodeCursor = nextBarcode(barcodeCursor);
      plan.newProducts.push({
        id: p.id,
        name: p.name,
        original: p.original,
        unit: p.byWeight ? 'kg' : 'dona',
        category: p.category,
        isApproximate: p.byWeight && (p.category === 'MEVA_SABZAVOT' || p.category === 'GOSHT_KOLBASA'),
        barcode: barcodeCursor,
        newMaster: { section: MASTER_SECTION[p.category], subsection: p.category === 'ANIQLANMAGAN' ? 'Tekshirilmagan' : productCategoryLabel(p.category) },
        familyId: p.familyId,
        variantLabel: p.label,
        amount: p.amount,
        code: p.code,
      });
    }
  }

  // the parts of a big file each hold only some rows: absence means nothing there
  const wholeFile = opts.part !== 'new';
  if (opts.markMissing !== false && wholeFile) {
    const present = new Set(plan.presentPriceIds);
    for (const p of own) {
      if (!present.has(p.id) && p.inStock) {
        dto.missing.push({ code: p.externalCode, name: p.product.name, price: p.amount, productId: p.productId });
        plan.missingPriceIds.push(p.id);
      }
    }
  }

  if (!wholeFile) return plan;
  dto.safety = checkImportSafety({
    rows: input.length,
    skipped: dto.skipped,
    knownCodes: byCode.size,
    matchedCodes: plan.presentPriceIds.length,
    updated: dto.updated.length,
    suspicious: dto.suspicious.length,
    missing: dto.missing.length,
    storeInStock: own.filter((p) => p.inStock).length,
    markMissing: opts.markMissing !== false,
    linked: dto.linked.length,
    created: dto.created.length,
    unknown: dto.unknown.length,
    lastRows: parseSavedMapping(store.importColumns)?.lastRows,
    columnChanges: opts.columnChanges,
    unsureColumns: opts.unsureColumns,
  });
  if (dto.review.length) {
    dto.safety.push({
      code: 'review_pending',
      level: 'warn',
      message: `${dto.review.length} ta qatorni bazadagi mahsulot bilan bir xilmi yoki yo'qmi aniq bilib bo'lmadi. Ular "Tekshirish kerak" bo'limida: belgilamaguningizcha ular uchun yangi kartochka ochilmaydi, narxi ham yozilmaydi.`,
    });
  }
  return plan;
}

const chunk = <T,>(list: T[], n: number) => Array.from({ length: Math.ceil(list.length / n) }, (_, i) => list.slice(i * n, i * n + n));

export class SafetyStop extends Error {
  constructor(public issues: ImportPlanDto['safety']) {
    super("Xavfsizlik tekshiruvi to'xtatdi: belgilangan muammolarni tekshirib, tasdiqlang");
  }
}

/**
 * Writes a plan — only when every safety blocker was ticked as checked.
 * New products get their Latin/Cyrillic names right after.
 */
export async function applyImport(storeId: string, input: ImportRowDto[], opts: ImportOptionsDto): Promise<ImportResultDto> {
  const plan = await planImport(storeId, input, opts);
  const open = unconfirmedBlockers(plan.dto.safety, opts.confirm);
  if (open.length) throw new SafetyStop(open);

  const at = new Date();
  // "Arzonladi / qimmatladi" compares with the price before this file, so work it out first.
  const changes: PriceChange[] = plan.priceUpdates.map((u) => ({ productId: u.productId, storeId, amount: u.amount }));
  const changeStates = await planChangeStates(changes, at);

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

  // Flavour cards first; a product that stood alone moves onto its new card.
  for (const part of chunk(plan.families, 500)) {
    await prisma.productFamily.createMany({
      data: part.map((f) => ({ id: f.id, name: f.name, nameCyrillic: buildProductNameForms(f.name).nameCyrillic })),
      skipDuplicates: true,
    });
  }
  const anchors = plan.families.flatMap((f) => (f.anchor ? [{ ...f.anchor, familyId: f.id }] : []));
  for (const part of chunk(anchors, 500)) {
    const values = part.map((a) => Prisma.sql`(${a.productId}, ${a.familyId}, ${a.label}::text)`);
    await prisma.$executeRaw`
      UPDATE "Product" AS p SET "familyId" = v.fam, "variantLabel" = COALESCE(p."variantLabel", v.label)
      FROM (VALUES ${Prisma.join(values)}) AS v(id, fam, label) WHERE p.id = v.id AND p."familyId" IS NULL`;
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
        familyId: p.familyId ?? null,
        variantLabel: p.variantLabel ?? null,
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

  // The master base: new products get their barcode, and every new store code is mapped.
  const newMasters = plan.newProducts.filter((p) => p.newMaster);
  for (const part of chunk(newMasters, 500)) {
    await prisma.masterProduct.createMany({
      data: part.map((p) => ({
        barcode: p.barcode,
        section: p.newMaster!.section,
        subsection: p.newMaster!.subsection,
        nameLatin: p.name,
        unit: p.unit,
        sectionConfidence: 'tekshirilmagan',
      })),
      skipDuplicates: true,
    });
  }
  const links = [...plan.newLinks, ...plan.newProducts.filter((p) => p.code).map((p) => ({ storeCode: p.code!, barcode: p.barcode }))];
  for (const part of chunk(links, 1000)) {
    await prisma.masterLink.createMany({ data: part.map((l) => ({ storeId, storeCode: l.storeCode, barcode: l.barcode })), skipDuplicates: true });
  }

  for (const part of chunk(plan.missingPriceIds, 1000)) {
    await prisma.price.updateMany({ where: { id: { in: part } }, data: { inStock: false } });
  }

  // Price history: every changed price, and the first price of every product new to this store.
  await writePriceHistory([...changes, ...prices.map((p) => ({ productId: p.productId, storeId, amount: p.amount }))], changeStates, at, 'import');
  const moved = changes.map((c) => ({ c, s: changeStates.get(priceKey(c.productId, c.storeId)) })).filter((x) => x.s?.prevAmount != null);
  const cheaper = moved.filter((x) => x.c.amount < x.s!.prevAmount!).length;
  const pricier = moved.filter((x) => x.c.amount > x.s!.prevAmount!).length;

  // New products start without Latin/Cyrillic names; make them now so they
  // look right straight away (anything left is finished before the next search).
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline && (await refreshOutdatedNames(1500)) > 0) {
    /* keep going */
  }

  // Every price of this store was just checked, changed or not.
  await prisma.store.update({ where: { id: storeId }, data: { pricesCheckedAt: at } });

  return {
    updated: plan.priceUpdates.length,
    linked: plan.linkPrices.length,
    created: plan.newProducts.length,
    markedMissing: plan.missingPriceIds.length,
    heldForReview: plan.dto.review.length,
    cheaper,
    pricier,
  };
}
