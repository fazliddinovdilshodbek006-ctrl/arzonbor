import { Prisma, type Product } from '@prisma/client';
import { NAMES_VERSION, buildProductNameForms, buildSearchKey, type ExceptionList } from '@arzonbor/shared';
import { prisma } from '../db.js';

/**
 * The automatic name step every product goes through — new products from the
 * admin panel, store imports (rows inserted by SQL start at namesVersion 0)
 * and old products after the rules change (NAMES_VERSION goes up).
 *
 *  - `nameOriginal` is filled once and never overwritten;
 *  - Latin / Cyrillic forms, language, pack size and review reasons are made
 *    from `name`, unless a person locked the forms (`nameLocked`);
 *  - the search key is always rebuilt from all of them.
 */

type NameSource = Pick<
  Product,
  'name' | 'nameOriginal' | 'nameRu' | 'nameEn' | 'searchExtra' | 'nameLatin' | 'nameCyrillic' | 'nameLocked' | 'needsReview'
>;

export type NameFields = Pick<
  Product,
  | 'nameOriginal'
  | 'nameLatin'
  | 'nameCyrillic'
  | 'nameLanguage'
  | 'needsReview'
  | 'reviewReasons'
  | 'sizeValue'
  | 'sizeUnit'
  | 'searchKey'
  | 'namesVersion'
>;

/** Search key from every name a product has. The Latin name comes first: it is the product's "own" name. */
export function searchKeyFor(p: Pick<Product, 'name' | 'nameRu' | 'nameEn' | 'searchExtra' | 'nameLatin' | 'nameCyrillic'>): string {
  return buildSearchKey([p.nameLatin ?? p.name, p.name, p.nameCyrillic, p.nameRu, p.nameEn, p.searchExtra]);
}

export async function loadExceptions(): Promise<ExceptionList> {
  const rows = await prisma.nameException.findMany({ select: { latin: true, cyrillic: true } });
  return rows.map((r) => [r.latin, r.cyrillic] as const);
}

/** All name columns for one product. Approving a product in the admin panel locks it, so approvals survive rebuilds. */
export function computeNameFields(p: NameSource, exceptions: ExceptionList): NameFields {
  const forms = buildProductNameForms(p.name, exceptions);
  const nameLatin = p.nameLocked && p.nameLatin ? p.nameLatin : forms.nameLatin;
  const nameCyrillic = p.nameLocked && p.nameCyrillic ? p.nameCyrillic : forms.nameCyrillic;
  return {
    nameOriginal: p.nameOriginal ?? p.name,
    nameLatin,
    nameCyrillic,
    nameLanguage: forms.language,
    needsReview: p.nameLocked ? false : forms.reviewReasons.length > 0,
    reviewReasons: p.nameLocked ? '' : forms.reviewReasons.join(','),
    sizeValue: forms.size?.value ?? null,
    sizeUnit: forms.size?.unit ?? null,
    searchKey: searchKeyFor({ ...p, nameLatin, nameCyrillic }),
    namesVersion: NAMES_VERSION,
  };
}

const SELECT = {
  id: true, name: true, nameOriginal: true, nameRu: true, nameEn: true, searchExtra: true,
  nameLatin: true, nameCyrillic: true, nameLocked: true, needsReview: true,
} as const;

/** Writes name fields for many products in one statement per 500 rows. */
async function bulkWrite(rows: Array<{ id: string } & NameFields>) {
  for (let i = 0; i < rows.length; i += 500) {
    const part = rows.slice(i, i + 500);
    const values = part.map(
      (r) =>
        Prisma.sql`(${r.id}, ${r.nameOriginal}, ${r.nameLatin}, ${r.nameCyrillic}, ${r.nameLanguage}, ${r.needsReview}, ${r.reviewReasons}, ${r.sizeValue}::double precision, ${r.sizeUnit}, ${r.searchKey}, ${r.namesVersion}::int)`,
    );
    await prisma.$executeRaw`
      UPDATE "Product" AS p SET
        "nameOriginal" = COALESCE(p."nameOriginal", v.orig),
        "nameLatin" = v.lat,
        "nameCyrillic" = v.cyr,
        "nameLanguage" = v.lang,
        "needsReview" = v.review,
        "reviewReasons" = v.reasons,
        "sizeValue" = v.size,
        "sizeUnit" = v.unit,
        "searchKey" = v.key,
        "namesVersion" = v.ver
      FROM (VALUES ${Prisma.join(values)}) AS v(id, orig, lat, cyr, lang, review, reasons, size, unit, key, ver)
      WHERE p.id = v.id`;
  }
}

/**
 * Brings up to `limit` products with outdated (or missing) name forms up to
 * date. Cheap when there is nothing to do, so it is called before searches.
 * Returns how many were updated.
 */
export async function refreshOutdatedNames(limit = 1000): Promise<number> {
  const outdated = await prisma.product.findMany({
    where: { namesVersion: { lt: NAMES_VERSION } },
    select: SELECT,
    take: limit,
  });
  if (outdated.length === 0) return 0;
  const exceptions = await loadExceptions();
  await bulkWrite(outdated.map((p) => ({ id: p.id, ...computeNameFields(p as NameSource, exceptions) })));
  return outdated.length;
}

/** Rebuilds every product (after the exceptions list changed). Locked names stay as the person wrote them. */
export async function rebuildAllNames(): Promise<number> {
  await prisma.product.updateMany({ data: { namesVersion: 0 } });
  let total = 0;
  for (;;) {
    const n = await refreshOutdatedNames(2000);
    total += n;
    if (n === 0) return total;
  }
}
