import { Prisma, type Product } from '@prisma/client';
import {
  NAMES_VERSION,
  BUILTIN_BRANDS,
  buildProductNameForms,
  cleanProductName,
  toUzbekLatin,
  buildSearchKey,
  compileDictionary,
  translateProductName,
  fixGreenWord,
  type BrandEntry,
  type CompiledDictionary,
  type ExceptionList,
  type GlossaryEntry,
  type ReviewReason,
} from '@arzonbor/shared';
import { prisma } from '../db.js';

/**
 * The automatic name step every product goes through — new products from the
 * admin panel, store imports (rows inserted by SQL start at namesVersion 0)
 * and old products after the rules or the dictionary change.
 *
 *  - `nameOriginal` is filled once and never overwritten;
 *  - Uzbek Latin / Cyrillic names: Russian words are translated with the
 *    dictionary (stage 2); when a word is missing, the stage-1 script form is
 *    used and the product goes to the review list;
 *  - `nameRu`: made from the dictionary, brand in Cyrillic — unless a person
 *    wrote one (`nameRuLocked`);
 *  - a person's corrections (`nameLocked`, `nameRuLocked`) are never overwritten;
 *  - the search key gets every name plus the dictionary words of both
 *    languages, so "масло" finds sariyog' and "pishloq" finds "Сыр …".
 */

type NameSource = Pick<
  Product,
  | 'name'
  | 'nameOriginal'
  | 'nameRu'
  | 'nameEn'
  | 'searchExtra'
  | 'nameLatin'
  | 'nameCyrillic'
  | 'nameLocked'
  | 'nameRuLocked'
  | 'needsReview'
>;

export type NameFields = Pick<
  Product,
  | 'nameOriginal'
  | 'nameLatin'
  | 'nameCyrillic'
  | 'nameRu'
  | 'nameLanguage'
  | 'needsReview'
  | 'reviewReasons'
  | 'sizeValue'
  | 'sizeUnit'
  | 'searchKey'
  | 'namesVersion'
  | 'brand'
  | 'translationIssues'
>;

export interface NameContext {
  exceptions: ExceptionList;
  dict: CompiledDictionary;
  /** Built-in brands plus the owner's, for tidying brand spellings. */
  brands: BrandEntry[];
}

/** Search key from every name a product has. The Latin name comes first: it is the product's "own" name. */
export function searchKeyFor(
  p: Pick<Product, 'name' | 'nameRu' | 'nameEn' | 'searchExtra' | 'nameLatin' | 'nameCyrillic'>,
  dictionaryWords: string[] = [],
): string {
  return buildSearchKey([p.nameLatin ?? p.name, p.name, p.nameCyrillic, p.nameRu, p.nameEn, p.searchExtra, dictionaryWords.join(' ')]);
}

export async function loadExceptions(): Promise<ExceptionList> {
  const rows = await prisma.nameException.findMany({ select: { latin: true, cyrillic: true } });
  return rows.map((r) => [r.latin, r.cyrillic] as const);
}

const splitList = (s: string) =>
  s
    .split(/[,;\n]/)
    .map((x) => x.trim())
    .filter(Boolean);

/** Built-in dictionary and brands plus the owner's additions from the database. */
export async function loadNameContext(): Promise<NameContext> {
  const [exceptions, terms, brands] = await Promise.all([
    loadExceptions(),
    prisma.glossaryTerm.findMany(),
    prisma.brand.findMany(),
  ]);
  const approved: GlossaryEntry[] = terms
    .filter((t) => t.status === 'approved')
    .map((t) => ({
      ru: t.ru,
      uz: t.uz,
      ...(t.gender ? { g: t.gender as GlossaryEntry['g'] } : {}),
      ...(t.isAdj ? { adj: true } : {}),
      ...(t.gen ? { gen: t.gen } : {}),
      ...(t.ins ? { ins: t.ins } : {}),
      ...(t.uzAlt ? { uzAlt: splitList(t.uzAlt) } : {}),
    }));
  const ownerBrands: BrandEntry[] = brands
    .filter((b) => b.status === 'approved')
    .map((b) => ({ latin: b.latin, cyrillic: b.cyrillic, aliases: splitList(b.aliases) }));
  const dict = compileDictionary({
    terms: approved,
    brands: ownerBrands,
    disabledRu: terms.filter((t) => t.status === 'disabled').map((t) => t.ru),
    disabledBrands: brands.filter((b) => b.status === 'rejected').map((b) => b.latin),
    exceptions,
  });
  return { exceptions, dict, brands: [...BUILTIN_BRANDS, ...ownerBrands] };
}

/** All name columns for one product. Approving a product in the admin panel locks it, so approvals survive rebuilds. */
export function computeNameFields(p: NameSource, ctx: NameContext): NameFields {
  // Store names are tidied first (extra prefixes, ALL CAPS, glued units,
  // common misspellings, brand spellings); the store's text stays in nameOriginal.
  // an earlier name may say ko'kat (greens) in a tea or colour name: it means green there
  const name = fixGreenWord(cleanProductName(p.name, ctx.brands));
  const forms = buildProductNameForms(name, ctx.exceptions);
  const tr = translateProductName(name, ctx.dict);

  // When the dictionary can't translate the whole name, the letter-by-letter
  // form still gets the brand's own Latin spelling ("Хаггис" → Huggies, not Xaggis).
  let fallbackLatin = forms.nameLatin;
  if (tr.brand) {
    const auto = toUzbekLatin(tr.brand.cyrillic, ctx.exceptions);
    if (auto && auto !== tr.brand.latin) fallbackLatin = fallbackLatin.split(auto).join(tr.brand.latin);
  }
  const nameLatin = p.nameLocked && p.nameLatin ? p.nameLatin : tr.uzLatin ?? fallbackLatin;
  const nameCyrillic = p.nameLocked && p.nameCyrillic ? p.nameCyrillic : tr.uzCyrillic ?? forms.nameCyrillic;
  // A dictionary translation replaces an earlier automatic one; when the dictionary can't
  // make one yet, whatever was there (e.g. an AI translation) stays.
  const nameRu = p.nameRuLocked ? p.nameRu : tr.ru ?? p.nameRu;

  // Review reasons: stage-1 script doubts, minus "Russian name" when the
  // dictionary translated it; plus words the dictionary is missing.
  const reasons = new Set<ReviewReason>(forms.reviewReasons);
  if (tr.uzLatin) {
    reasons.delete('russian');
    reasons.delete('mixed_language');
  } else {
    if (tr.issues.some((i) => i.reason === 'missing_ru')) reasons.add('translation_missing');
    if (tr.issues.some((i) => i.reason === 'ambiguous')) reasons.add('ambiguous_term');
  }

  return {
    nameOriginal: p.nameOriginal ?? p.name,
    nameLatin,
    nameCyrillic,
    nameRu,
    nameLanguage: forms.language,
    needsReview: p.nameLocked ? false : reasons.size > 0,
    reviewReasons: p.nameLocked ? '' : [...reasons].join(','),
    sizeValue: forms.size?.value ?? null,
    sizeUnit: forms.size?.unit ?? null,
    searchKey: searchKeyFor({ ...p, nameLatin, nameCyrillic, nameRu }, tr.searchWords),
    namesVersion: NAMES_VERSION,
    brand: tr.brand?.latin ?? null,
    translationIssues: tr.issues.map((i) => `${i.reason}:${i.word}`).join('|'),
  };
}

const SELECT = {
  id: true, name: true, nameOriginal: true, nameRu: true, nameEn: true, searchExtra: true,
  nameLatin: true, nameCyrillic: true, nameLocked: true, nameRuLocked: true, needsReview: true,
} as const;

/** Writes name fields for many products in one statement per 500 rows. */
async function bulkWrite(rows: Array<{ id: string } & NameFields>) {
  for (let i = 0; i < rows.length; i += 500) {
    const part = rows.slice(i, i + 500);
    const values = part.map(
      (r) =>
        Prisma.sql`(${r.id}, ${r.nameOriginal}, ${r.nameLatin}, ${r.nameCyrillic}, ${r.nameRu}, ${r.nameLanguage}, ${r.needsReview}, ${r.reviewReasons}, ${r.sizeValue}::double precision, ${r.sizeUnit}, ${r.searchKey}, ${r.namesVersion}::int, ${r.brand}, ${r.translationIssues})`,
    );
    await prisma.$executeRaw`
      UPDATE "Product" AS p SET
        "nameOriginal" = COALESCE(p."nameOriginal", v.orig),
        "nameLatin" = v.lat,
        "nameCyrillic" = v.cyr,
        "nameRu" = CASE WHEN p."nameRuLocked" THEN p."nameRu" ELSE v.ru END,
        "nameLanguage" = v.lang,
        "needsReview" = v.review,
        "reviewReasons" = v.reasons,
        "sizeValue" = v.size,
        "sizeUnit" = v.unit,
        "searchKey" = v.key,
        "namesVersion" = v.ver,
        "brand" = v.brand,
        "translationIssues" = v.issues
      FROM (VALUES ${Prisma.join(values)}) AS v(id, orig, lat, cyr, ru, lang, review, reasons, size, unit, key, ver, brand, issues)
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
  const ctx = await loadNameContext();
  await bulkWrite(outdated.map((p) => ({ id: p.id, ...computeNameFields(p as NameSource, ctx) })));
  return outdated.length;
}

/** Rebuilds every product (after the exceptions list or the dictionary changed). Locked names stay as the person wrote them. */
export async function rebuildAllNames(): Promise<number> {
  await prisma.product.updateMany({ data: { namesVersion: 0 } });
  let total = 0;
  for (;;) {
    const n = await refreshOutdatedNames(2000);
    total += n;
    if (n === 0) return total;
  }
}
