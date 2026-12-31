/**
 * Splits a catalogue name such as "7 Утра, 82,5%, каширланган фольга 200 g"
 * into the part people look for first (brand / main name), the pack size and
 * the remaining details, so cards can show them at different sizes.
 * Names that don't follow that pattern come back whole as `title`.
 */
export interface ProductNameParts {
  title: string;
  /** "200 g", "1,5 l", "10 dona" — empty when the name carries no size. */
  size: string;
  /** "82,5%, каширланган фольга" — empty when there is nothing extra. */
  details: string;
}

const SIZE_AT_END = /[\s,]+(\d+(?:[.,]\d+)?\s?(?:kg|gr|g|ml|litr|l|dona|sht|кг|гр|г|мл|л|шт|дона)\.?)$/i;

const UNIT_ONLY = /^(?:kg|кг|dona|дона|шт|sht|litr|литр|l|л)\.?$/i;

export function splitProductName(name: string): ProductNameParts {
  let rest = name.trim();
  let size = '';
  const sizeMatch = rest.match(SIZE_AT_END);
  if (sizeMatch) {
    size = sizeMatch[1];
    rest = rest.slice(0, sizeMatch.index).trim();
  }
  const comma = rest.indexOf(', ');
  if (comma <= 0) return { title: rest, size, details: '' };
  const details = rest.slice(comma + 2).trim();
  // "Snickers assorti, kg": a bare unit says nothing the price ("so'm / kg")
  // doesn't, and showed as a lonely "kg" line under the name.
  if (UNIT_ONLY.test(details)) return { title: rest.slice(0, comma).trim(), size, details: '' };
  return { title: rest.slice(0, comma).trim(), size, details };
}
