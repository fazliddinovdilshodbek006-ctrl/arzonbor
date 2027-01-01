import type { ProductCategoryId } from './categories.js';

/**
 * Whether a product shows the "i" mark ("price and quality may differ by
 * grade and weight"). David, 31 Dec 2026: every unbranded product whose
 * contents, size or quality can differ from store to store gets it, not only
 * the ones sold by the kilo.
 *
 * Decided by what the product is, not by the stored brand (brands are found
 * for only part of the catalogue, so "no brand" alone would mark Activia):
 * - fresh fruit, vegetables, greens and berries: always;
 * - eggs (hen, quail): size and grade differ by farm;
 * - raw meat, poultry and fish without a fixed pack size;
 * - bread, patir, somsa baked in the shop, without a fixed pack size;
 * - loose staples weighed out by the kilo (rice, beans, flour by weight);
 * - and anything the database already marks (isApproximate: sold by the kilo).
 */
export interface VariesInput {
  isApproximate?: boolean;
  category: ProductCategoryId | string;
  name: string;
  nameLatin?: string | null;
  unit?: string;
}

const PACK_SIZE = /\d+([.,]\d+)?\s*(g|gr|kg|ml|l|litr|lt)\b/i;
const EGG = /\btuxum/i;
const NOT_EGG = /shokolad|syurpriz|kinder|mayonez|shampun|o'yinchoq/i;
const RAW_MEAT_FIRST = /^(go'sht|gosht|mol|qo'y|qo'zi|buzoq|tovuq|qiyma|jigar|kurka|baliq|file|qanot|son|bedana|o'rdak|g'oz|sazan|laqqa|forel)\b/i;
const NOT_RAW_MEAT = /konserva|kolbasa|sosiska|sardelka|rulet|dudlangan|qazi|tandir|tushonka|kotlet|pelmen|chuchvara|tefteli|stik|ozuqa/i;
const BAKED_FIRST = /^(non|patir|lochira|somsa|so'msa|obi non|tandir non)\b/i;

export function variesByStore(p: VariesInput): boolean {
  if (p.isApproximate) return true;
  const name = (p.nameLatin ?? p.name).trim().replace(/[ʻʼ`‘’]/g, "'");
  switch (p.category) {
    case 'MEVA_SABZAVOT':
      return true;
    case 'SUT_TUXUM':
      return EGG.test(name) && !NOT_EGG.test(name);
    case 'GOSHT_KOLBASA':
      return RAW_MEAT_FIRST.test(name) && !NOT_RAW_MEAT.test(name) && !PACK_SIZE.test(name);
    case 'YORMA_DON':
      return /^kg$/i.test(p.unit ?? '') && !PACK_SIZE.test(name);
    case 'NON':
      return BAKED_FIRST.test(name) && !PACK_SIZE.test(name);
    default:
      return false;
  }
}
