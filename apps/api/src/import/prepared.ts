import { createHash } from 'node:crypto';
import { ProductCategory } from '@prisma/client';
import { buildSearchKey, buildProductNameForms, isJunkPrice, realBarcode, type PreparedResultDto, type PreparedRowDto, type PreparedStoreDto, type ProductCategoryId } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { loadExceptions, refreshOutdatedNames } from '../names/pipeline.js';
import { writePriceHistory } from '../pricing/history.js';
import { loadMergedCodes } from './mergedCodes.js';
import { MASTER_SECTION, nextBarcode } from './plan.js';

/** The admin page sends the file in parts: a Vercel request can carry 4.5 MB and run 60 seconds. */
export const PREPARED_PART = 1000;

const hash = (s: string, n: number) => createHash('md5').update(s).digest('hex').slice(0, n);
/** Ids come from the store and its code, so sending a part again never makes a second product. */
export const preparedProductId = (storeId: string, code: string) => `p_${hash(`${storeId}|${code}`, 20)}`;
export const preparedFamilyId = (storeId: string, familyKey: string) => `fam_${hash(`${storeId}|${familyKey}`, 32)}`;

const fail = (message: string) => Object.assign(new Error(message), { statusCode: 400 });
const isText = (v: unknown): v is string => typeof v === 'string' && v.trim() !== '';

/** The checked Russian name of the file (null: there is none); an older file has only the store's own text. */
export const russianName = (r: Pick<PreparedRowDto, 'nameRu' | 'original'>): string | null =>
  r.nameRu !== undefined ? r.nameRu?.trim() || null : /\p{Script=Cyrillic}/u.test(r.original) ? r.original.replace(/\s+/g, ' ').trim() : null;

/** Rejects a part with anything unclear in it, before a single row is written. */
export function checkPreparedPart(store: PreparedStoreDto, rows: PreparedRowDto[]): void {
  if (!store || !/^[a-z0-9-]{3,60}$/.test(store.id ?? '')) throw fail("Do'kon ID noto'g'ri");
  if (![store.name, store.address, store.regionId, store.workingHoursStart, store.workingHoursEnd].every(isText)) throw fail("Do'kon ma'lumoti to'liq emas");
  if (!Number.isFinite(store.lat) || !Number.isFinite(store.lng)) throw fail("Do'kon joylashuvi noto'g'ri");
  if (!Array.isArray(rows) || rows.length === 0 || rows.length > PREPARED_PART) throw fail(`Bir bo'lakda 1–${PREPARED_PART} qator bo'lishi kerak`);
  const codes = new Set<string>();
  const same = new Set<string>();
  for (const r of rows) {
    const at = `${r.code}: `;
    if (!isText(r.code) || !isText(r.original)) throw fail(`${at}kodi yoki nomi yo'q`);
    if (codes.has(r.code)) throw fail(`${at}kod takrorlangan`);
    codes.add(r.code);
    if (!Number.isInteger(r.price) || r.price < 50 || r.price > 100_000_000) throw fail(`${at}narxi noto'g'ri`);
    if (r.unit !== 'dona' && r.unit !== 'kg') throw fail(`${at}birligi noto'g'ri`);
    if (r.barcode != null && realBarcode(r.barcode) !== r.barcode) throw fail(`${at}shtrix-kodi noto'g'ri`);
    if (r.sameAs) {
      if (same.has(r.sameAs)) throw fail(`${at}bitta mahsulotga ikki narx`);
      same.add(r.sameAs);
    } else {
      if (!isText(r.name)) throw fail(`${at}ilovadagi nomi yo'q`);
      if (r.nameCyrillic != null && !isText(r.nameCyrillic)) throw fail(`${at}kirillcha nomi noto'g'ri`);
      if (r.nameRu != null && typeof r.nameRu !== 'string') throw fail(`${at}ruscha nomi noto'g'ri`);
      if (!r.category || !(r.category in ProductCategory)) throw fail(`${at}bo'limi noto'g'ri`);
      if ((r.flavourOf || r.familyKey) && !isText(r.familyName)) throw fail(`${at}umumiy kartochka nomi yo'q`);
    }
  }
}

/**
 * Writes one part of a prepared store file, all or nothing. Existing products
 * only get this store's price; new ones are added with the given name and
 * section, joined to their flavour card, and entered in the master base.
 */
export async function applyPreparedPart(store: PreparedStoreDto, input: PreparedRowDto[]): Promise<PreparedResultDto> {
  checkPreparedPart(store, input);
  const storeId = store.id;
  const at = new Date();
  // A code this store listed twice, whose second price was dropped (ProductMerge 'instore'): that card
  // again, followed through later merges. Already priced by this store → nothing to add; otherwise the
  // price goes back onto that card, never onto a product made again from the file (the removed one).
  const mergedCodes = await loadMergedCodes(storeId);
  const rows = input.map((r): PreparedRowDto => {
    const into = mergedCodes.get(r.code);
    return into ? { ...r, sameAs: into, flavourOf: undefined, familyKey: undefined } : r;
  });

  const targets = [...new Set(rows.flatMap((r) => [r.sameAs, r.flavourOf]).filter((x): x is string => !!x))];
  const known = new Map(
    (await prisma.product.findMany({ where: { id: { in: targets } }, select: { id: true, familyId: true, variantLabel: true } })).map((p) => [p.id, p]),
  );
  const lost = targets.filter((id) => !known.has(id));
  if (lost.length) throw fail(`Bazada topilmagan mahsulotlar bor (${lost.length} ta, masalan ${lost[0]}). Fayl eskirgan, hech narsa yozilmadi.`);

  // A part sent twice, or cut off and repeated, adds nothing the second time.
  const own = await prisma.price.findMany({ where: { storeId }, select: { externalCode: true, productId: true } });
  const ownCodes = new Set(own.map((p) => p.externalCode));
  const ownProducts = new Set(own.map((p) => p.productId));
  // A placeholder price (999 999, 999 990, 86 so'm...) is not written: the row is left out and counted.
  const junk = rows.filter((r) => isJunkPrice(r.price));
  const linked = new Set<string>();
  const fresh = rows.filter((r) => {
    if (isJunkPrice(r.price) || ownCodes.has(r.code) || (r.sameAs && ownProducts.has(r.sameAs))) return false;
    // one store, one price per card: a second row for the same card in this part adds nothing
    if (r.sameAs) {
      if (linked.has(r.sameAs)) return false;
      linked.add(r.sameAs);
    }
    return true;
  });
  const productIdOf = (r: PreparedRowDto) => r.sameAs ?? preparedProductId(storeId, r.code);
  const added = fresh.filter((r) => !r.sameAs);
  const exceptions = await loadExceptions();
  const forms = (name: string) => buildProductNameForms(name, exceptions);

  await prisma.$transaction(
    async (tx) => {
      // one part at a time: two would hand out the same barcodes
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext('prepared-store-upload'))`;
      await tx.store.createMany({
        data: [{ ...pickStore(store), brand: store.name, status: 'ACTIVE' as const }],
        skipDuplicates: true,
      });

      // Flavour cards: a product that already has one keeps it, others get a new card.
      const familyOf = new Map<string, string>();
      const families = new Map<string, string>();
      const anchors = new Map<string, { familyId: string; label: string | null }>();
      for (const r of added) {
        const existing = r.flavourOf ? (known.get(r.flavourOf)!.familyId ?? anchors.get(r.flavourOf)?.familyId) : undefined;
        const key = r.familyKey ?? r.flavourOf;
        if (!existing && !key) continue;
        const id = existing ?? preparedFamilyId(storeId, key!);
        familyOf.set(r.code, id);
        if (existing) continue;
        families.set(id, r.familyName!);
        if (r.flavourOf) anchors.set(r.flavourOf, { familyId: id, label: r.otherLabel ?? null });
      }
      if (families.size) {
        await tx.productFamily.createMany({
          data: [...families].map(([id, name]) => ({ id, name, nameCyrillic: forms(name).nameCyrillic })),
          skipDuplicates: true,
        });
      }
      for (const [id, a] of anchors) {
        await tx.product.updateMany({ where: { id, familyId: null }, data: { familyId: a.familyId, variantLabel: a.label } });
      }

      // Real barcodes: kept on new products, filled in on known ones that had
      // none. A code some product already has is never given to a second one.
      const codes = fresh.flatMap((r) => (r.barcode ? [r.barcode] : []));
      const taken = new Set(
        codes.length ? (await tx.product.findMany({ where: { barcode: { in: codes } }, select: { barcode: true } })).map((p) => p.barcode) : [],
      );
      const barcodeFor = new Map<string, string>();
      for (const r of fresh) {
        if (!r.barcode || taken.has(r.barcode)) continue;
        taken.add(r.barcode);
        barcodeFor.set(r.code, r.barcode);
      }
      for (const r of fresh) {
        const barcode = r.sameAs ? barcodeFor.get(r.code) : undefined;
        if (barcode) await tx.product.updateMany({ where: { id: r.sameAs, barcode: null }, data: { barcode, barcodeSource: `${storeId}:file` } });
      }

      if (added.length) {
        await tx.product.createMany({
          data: added.map((r) => {
            const category = r.category as ProductCategoryId;
            const name = r.name!.trim();
            return {
              id: productIdOf(r),
              name,
              nameOriginal: r.original,
              nameLatin: name,
              nameCyrillic: r.nameCyrillic?.trim() || forms(name).nameCyrillic,
              // checked by hand before the upload: the automatic name step must not redo it
              nameLocked: true,
              nameRu: russianName(r),
              unit: r.unit,
              category: category as ProductCategory,
              isApproximate: r.unit === 'kg' && (category === 'MEVA_SABZAVOT' || category === 'GOSHT_KOLBASA'),
              searchKey: buildSearchKey([name, r.original, r.nameRu ?? '']),
              searchExtra: r.original.toLowerCase(),
              barcode: barcodeFor.get(r.code) ?? null,
              barcodeSource: barcodeFor.has(r.code) ? `${storeId}:file` : null,
              familyId: familyOf.get(r.code) ?? null,
              variantLabel: familyOf.has(r.code) ? (r.label ?? null) : null,
            };
          }),
          skipDuplicates: true,
        });
      }

      await tx.price.createMany({
        data: fresh.map((r) => ({ productId: productIdOf(r), storeId, amount: r.price, currency: 'UZS', inStock: true, externalCode: r.code })),
        skipDuplicates: true,
      });

      // The master base: known products keep their barcode, new ones get the next.
      const linkedIds = fresh.filter((r) => r.sameAs).map((r) => r.sameAs!);
      const barcodes = linkedIds.length
        ? await tx.$queryRaw<Array<{ productId: string; barcode: string }>>`
            SELECT DISTINCT ON (p."productId") p."productId", l."barcode"
            FROM "Price" p JOIN "MasterLink" l ON l."storeId" = p."storeId" AND l."storeCode" = p."externalCode"
            WHERE p."productId" = ANY(${linkedIds}) ORDER BY p."productId", l."barcode"`
        : [];
      const barcodeOf = new Map(barcodes.map((b) => [b.productId, b.barcode]));
      let cursor =
        (await tx.$queryRaw<Array<{ max: string | null }>>`SELECT max("barcode") AS max FROM "MasterProduct" WHERE "barcode" ~ '^200[0-9]{10}$'`)[0]?.max ?? '2000000000008';
      const masters = added.map((r) => {
        cursor = nextBarcode(cursor);
        barcodeOf.set(productIdOf(r), cursor);
        return {
          barcode: cursor,
          section: MASTER_SECTION[r.category as ProductCategoryId] ?? 'Boshqa tovarlar',
          subsection: 'Tekshirilgan fayldan',
          nameLatin: r.name!.trim(),
          unit: r.unit,
          sectionConfidence: 'aniq',
        };
      });
      if (masters.length) await tx.masterProduct.createMany({ data: masters });
      await tx.masterLink.createMany({
        data: fresh.flatMap((r) => {
          const barcode = barcodeOf.get(productIdOf(r));
          return barcode ? [{ storeId, storeCode: r.code, barcode }] : [];
        }),
        skipDuplicates: true,
      });
      await tx.store.update({ where: { id: storeId }, data: { pricesCheckedAt: at } });
    },
    { maxWait: 10_000, timeout: 45_000 },
  );

  await writePriceHistory(fresh.map((r) => ({ productId: productIdOf(r), storeId, amount: r.price })), new Map(), at, 'import');
  // Search words for the new names now; anything left is finished before the next search.
  await refreshOutdatedNames(PREPARED_PART).catch(() => 0);

  return {
    already: rows.length - fresh.length - junk.length,
    junk: junk.length,
    linked: fresh.length - added.length,
    flavours: added.filter((r) => r.flavourOf).length,
    created: added.filter((r) => !r.flavourOf).length,
  };
}

const pickStore = (s: PreparedStoreDto) => ({
  id: s.id,
  name: s.name,
  address: s.address,
  regionId: s.regionId,
  workingHoursStart: s.workingHoursStart,
  workingHoursEnd: s.workingHoursEnd,
  lat: s.lat,
  lng: s.lng,
});
