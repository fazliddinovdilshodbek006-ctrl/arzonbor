/**
 * Reading a store's price file when its columns move around.
 *
 * Stores send a fresh Excel/CSV every few days, and the till program may add,
 * drop, rename or reorder columns between files. Each column is recognised
 * two ways:
 *  - by its header ("Наименование", "Narx", "Штрих-код" …), and
 *  - by what is inside it (a price column is mostly whole positive numbers in
 *    the hundreds-to-millions; stock has zeros, negatives and fractions; a
 *    barcode column is 8/13-digit numbers with a valid check digit …).
 * The store's choice from its first file is remembered (header + position +
 * what the column looked like), so later files go straight through — and
 * when a remembered column is gone, renamed or now holds something else, the
 * change is reported so a person confirms it before anything is written.
 *
 * Pure functions: used by the admin page (in the browser) and by the tests.
 */

export type PriceField = 'name' | 'price' | 'code' | 'unit' | 'stock' | 'barcode';

export const PRICE_FIELDS: Array<{ id: PriceField; label: string; required?: boolean }> = [
  { id: 'name', label: 'Mahsulot nomi', required: true },
  { id: 'price', label: 'Sotuv narxi', required: true },
  { id: 'code', label: 'Kod (artikul)' },
  { id: 'unit', label: "O'lchov birligi" },
  { id: 'stock', label: 'Qoldiq' },
  { id: 'barcode', label: 'Shtrix-kod' },
];

/** Column header words per field, in Russian, Uzbek (both scripts) and English. */
const HEADER_WORDS: Record<PriceField, RegExp> = {
  name: /(товар|наименован|номенклатур|название|mahsulot|nomi|номи|маҳсулот|^name|product|tovar)/i,
  price: /(цена|narx|нарх|price|стоимость продаж|розн|sotuv)/i,
  code: /(артикул|^код|kod|code|sku|^id$)/i,
  unit: /(ед\.?\s*изм|единиц|birlik|бирлик|unit|^ед|o'lchov|ўлчов)/i,
  stock: /(остат|qoldiq|қолдиқ|stock|количеств|кол-во|soni)/i,
  barcode: /(штрих|barcode|shtrix|^шк$|ean)/i,
};
/** Columns that look like a price but are the store's cost or a wholesale price. */
const NOT_PRICE = /(себестоим|закуп|cost|tannarx|таннарх|входн|приход|оптов|ulgurji|улгуржи|kirim|сумма|summa|итого|jami)/i;
/** Words that make a price column the selling (retail) price for sure. */
const RETAIL_PRICE = /(продаж|розн|sotuv|сотув|retail)/i;
const UNIT_WORDS = /^(шт|штук|штука|кг|kg|г|гр|gr|g|л|l|литр|мл|ml|dona|дона|ta|упак|уп|пач|пачка|бут|бутылка|блок|кор|коробка|m|м|метр|пар|пара|набор|kilogramm|litr)\.?$/i;

const text = (v: unknown) => (v == null ? '' : String(v).trim());
const normHeader = (h: string) => h.toLowerCase().replace(/[\s_.:*()\-]+/g, ' ').trim();

export function cellNumber(v: unknown): number | null {
  if (typeof v === 'number') return Number.isFinite(v) ? v : null;
  const s = text(v).replace(/[\s ]/g, '').replace(/(so'm|сум|сўм|uzs)$/i, '').replace(',', '.');
  if (!s || !/^-?\d+(\.\d+)?$/.test(s)) return null;
  return Number(s);
}

/** True for an EAN-8/UPC-A/EAN-13/GTIN-14 number with a correct check digit. */
export function isValidBarcode(v: unknown): boolean {
  const s = typeof v === 'number' ? String(Math.round(v)) : text(v);
  if (!/^\d{8}$|^\d{12,14}$/.test(s)) return false;
  const digits = s.split('').map(Number);
  const check = digits.pop()!;
  let sum = 0;
  digits.reverse().forEach((d, i) => (sum += d * (i % 2 === 0 ? 3 : 1)));
  return (10 - (sum % 10)) % 10 === check;
}

/**
 * The manufacturer's own barcode, or null. 13 digits that open with 2 are a
 * shop's own label (weighed goods, till numbers), so they name no product.
 */
export function realBarcode(v: unknown): string | null {
  const s = typeof v === 'number' ? String(Math.round(v)) : text(v);
  return /^\d{8}$|^\d{12,13}$/.test(s) && isValidBarcode(s) && !/^2\d{12}$/.test(s) && !/^0+$/.test(s) ? s : null;
}

/** What a column holds, from a sample of its cells. Shares are of the filled cells. */
export interface ColumnShape {
  /** Share of all sampled rows that have something in this column. */
  filled: number;
  numeric: number;
  negative: number;
  zero: number;
  fraction: number;
  /** Median of the numbers (null when the column isn't numeric). */
  median: number | null;
  /** Share of cells with at least 3 letters (product names, unit words). */
  wordy: number;
  /** Average length of the text. */
  length: number;
  /** Distinct values / filled cells. */
  unique: number;
  barcode: number;
  unitWord: number;
}

const SAMPLE = 400;

export function shapeOf(values: unknown[]): ColumnShape {
  const sample = values.slice(0, SAMPLE);
  const cells = sample.map(text).filter((s) => s !== '');
  const n = cells.length || 1;
  const nums = sample.filter((v) => text(v) !== '').map(cellNumber).filter((x): x is number => x != null);
  const sorted = [...nums].sort((a, b) => a - b);
  const share = (k: number) => Math.round((k / n) * 1000) / 1000;
  return {
    filled: sample.length ? Math.round((cells.length / sample.length) * 1000) / 1000 : 0,
    numeric: share(nums.length),
    negative: share(nums.filter((x) => x < 0).length),
    zero: share(nums.filter((x) => x === 0).length),
    fraction: share(nums.filter((x) => !Number.isInteger(x)).length),
    median: sorted.length ? sorted[Math.floor(sorted.length / 2)] : null,
    wordy: share(cells.filter((s) => (s.match(/\p{L}/gu)?.length ?? 0) >= 3).length),
    length: Math.round((cells.reduce((a, s) => a + s.length, 0) / n) * 10) / 10,
    unique: share(new Set(cells).size),
    barcode: share(sample.filter((v) => isValidBarcode(v)).length),
    unitWord: share(cells.filter((s) => UNIT_WORDS.test(s)).length),
  };
}

/** 0…1: how much the column's content looks like the field. */
export function contentScore(field: PriceField, s: ColumnShape): number {
  if (s.filled < 0.3) return 0;
  switch (field) {
    case 'barcode':
      return s.barcode >= 0.5 ? Math.min(1, s.barcode + 0.2) : 0;
    case 'price': {
      if (s.numeric < 0.85 || s.median == null || s.barcode > 0.3) return 0;
      // Som prices: hundreds to millions, rarely zero or negative, rarely fractional.
      let score = 1;
      if (s.median < 200 || s.median > 20_000_000) score -= 0.7;
      score -= Math.min(0.6, s.negative * 4);
      score -= Math.min(0.5, s.zero * 3);
      score -= Math.min(0.4, s.fraction);
      return Math.max(0, score);
    }
    case 'stock': {
      if (s.numeric < 0.85 || s.median == null || s.barcode > 0.3) return 0;
      let score = 0.3;
      if (s.negative > 0) score += 0.3;
      if (s.zero > 0.05) score += 0.2;
      if (s.fraction > 0.05) score += 0.2;
      if (s.median < 500) score += 0.2;
      return Math.min(1, score);
    }
    case 'name': {
      if (s.wordy < 0.8 || s.unitWord > 0.3) return 0;
      let score = 0.4;
      if (s.length >= 8) score += 0.3;
      if (s.unique >= 0.7) score += 0.3;
      return score;
    }
    case 'code': {
      if (s.barcode > 0.5 || s.length > 16 || s.length < 1) return 0;
      if (s.unique < 0.9) return 0;
      // ids are digits or short letter+digit tokens, not words
      return s.wordy > 0.5 ? 0.2 : 0.8;
    }
    case 'unit':
      return s.unitWord >= 0.5 && s.unique < 0.2 ? Math.min(1, s.unitWord + 0.1) : 0;
  }
}

/** A column chosen for this store, remembered for the next file. */
export interface SavedColumn {
  header: string;
  index: number;
  shape?: Pick<ColumnShape, 'numeric' | 'median' | 'wordy' | 'barcode'>;
}

export interface SavedMapping {
  v: 2;
  fields: Partial<Record<PriceField, SavedColumn>>;
  /** Product rows in the last file written, to notice a cut-short file. */
  lastRows?: number;
  savedAt?: string;
}

/** Reads Store.importColumns: the new format, or the old {field: header} one. */
export function parseSavedMapping(json: string | null | undefined): SavedMapping | undefined {
  if (!json) return undefined;
  try {
    const raw = JSON.parse(json);
    if (raw && raw.v === 2 && raw.fields) return raw as SavedMapping;
    if (raw && typeof raw === 'object') {
      const fields: SavedMapping['fields'] = {};
      for (const f of PRICE_FIELDS) {
        if (typeof raw[f.id] === 'string') fields[f.id] = { header: raw[f.id], index: -1 };
      }
      return Object.keys(fields).length ? { v: 2, fields } : undefined;
    }
  } catch {
    /* ignore */
  }
  return undefined;
}

export type PickSource = 'saved' | 'header' | 'content';

export interface ColumnPick {
  index: number;
  header: string;
  source: PickSource;
  /** high: header and content agree (or the saved column still looks the same); low: a guess. */
  confidence: 'high' | 'medium' | 'low';
}

export interface ColumnDetection {
  picks: Partial<Record<PriceField, ColumnPick>>;
  /** Plain-language notes on what differs from the store's remembered columns. */
  changes: string[];
  /** Fields whose column is only a weak guess. */
  unsure: PriceField[];
}

/** Order matters: the most recognisable columns are taken first. */
const ORDER: PriceField[] = ['barcode', 'price', 'name', 'stock', 'code', 'unit'];

function headerScore(field: PriceField, header: string): number {
  if (!header || !HEADER_WORDS[field].test(header)) return 0;
  if (field === 'price') {
    if (NOT_PRICE.test(header)) return 0;
    return RETAIL_PRICE.test(header) ? 1 : 0.8;
  }
  // "Артикул*ШК" is neither a plain code nor a barcode
  if (field !== 'name' && header.includes('*')) return 0;
  return 1;
}

/** The saved column still holds the same kind of data. */
function stillLooksSame(saved: SavedColumn, now: ColumnShape): boolean {
  const was = saved.shape;
  if (!was) return true;
  if (Math.abs(was.numeric - now.numeric) > 0.4) return false;
  if (Math.abs(was.wordy - now.wordy) > 0.4) return false;
  if (Math.abs(was.barcode - now.barcode) > 0.4) return false;
  if (was.median != null && now.median != null && was.median > 0 && now.median > 0) {
    const ratio = now.median / was.median;
    if (ratio > 5 || ratio < 0.2) return false;
  }
  return true;
}

const FIELD_LABEL = Object.fromEntries(PRICE_FIELDS.map((f) => [f.id, f.label])) as Record<PriceField, string>;
const colName = (headers: string[], i: number) => (headers[i] ? `"${headers[i]}"` : `${i + 1}-ustun`);

/**
 * Picks a column for each field: the store's remembered column when it is
 * still there and still looks the same, otherwise the best header + content
 * match. `rows` are the data rows under the header (a few hundred is enough).
 */
export function detectColumns(headers: string[], rows: unknown[][], saved?: SavedMapping): ColumnDetection {
  const width = Math.max(headers.length, ...rows.slice(0, SAMPLE).map((r) => r.length), 0);
  const shapes = Array.from({ length: width }, (_, i) => shapeOf(rows.map((r) => r[i])));
  const used = new Set<number>();
  const picks: ColumnDetection['picks'] = {};
  const changes: string[] = [];
  const unsure: PriceField[] = [];

  const best = (field: PriceField): ColumnPick | null => {
    let top: { i: number; score: number; h: number; c: number } | null = null;
    for (let i = 0; i < width; i++) {
      if (used.has(i)) continue;
      const h = headerScore(field, headers[i] ?? '');
      const c = contentScore(field, shapes[i]);
      // a header alone is not enough when the content clearly says otherwise
      if (h > 0 && c === 0 && shapes[i].filled >= 0.3 && field !== 'code' && field !== 'unit') continue;
      const score = h * 1.2 + c;
      if (score > 0 && (!top || score > top.score)) top = { i, score, h, c };
    }
    if (!top) return null;
    const minContent = field === 'code' || field === 'unit' ? 0.5 : 0.6;
    if (top.h === 0 && top.c < minContent) return null;
    const confidence = top.h > 0 && top.c >= 0.5 ? 'high' : top.h > 0 || top.c >= 0.8 ? 'medium' : 'low';
    return { index: top.i, header: headers[top.i] ?? '', source: top.h > 0 ? 'header' : 'content', confidence };
  };

  // 1. remembered columns that are still there and look the same
  for (const field of ORDER) {
    const s = saved?.fields[field];
    if (!s) continue;
    let idx = headers.findIndex((h, i) => !used.has(i) && h === s.header);
    if (idx < 0) idx = headers.findIndex((h, i) => !used.has(i) && h && normHeader(h) === normHeader(s.header));
    // a column without a header (or a file without headers): the same position
    if (idx < 0 && !s.header && s.index >= 0 && s.index < width && !used.has(s.index) && !headers[s.index]) idx = s.index;
    if (idx >= 0 && stillLooksSame(s, shapes[idx])) {
      picks[field] = { index: idx, header: headers[idx], source: 'saved', confidence: 'high' };
      used.add(idx);
      if (s.index >= 0 && s.index !== idx) {
        changes.push(`${FIELD_LABEL[field]} ustuni joyi o'zgargan (${s.index + 1}-ustundan ${idx + 1}-ustunga) — sarlavhasidan topildi.`);
      }
    } else if (idx >= 0) {
      changes.push(`${FIELD_LABEL[field]}: "${s.header}" ustuni bor, lekin ichidagi ma'lumot avvalgidan boshqacha — tekshiring.`);
    }
  }
  // 2. the rest by header and content
  for (const field of ORDER) {
    if (picks[field]) continue;
    const pick = best(field);
    const s = saved?.fields[field];
    if (pick) {
      picks[field] = pick;
      used.add(pick.index);
      if (pick.confidence === 'low') unsure.push(field);
      if (s) {
        changes.push(
          `${FIELD_LABEL[field]}: avvalgi "${s.header}" ustuni topilmadi, o'rniga ${colName(headers, pick.index)} olindi (${pick.source === 'header' ? 'sarlavhasidan' : 'ichidagi ma\'lumotdan'}).`,
        );
      }
    } else if (s) {
      changes.push(`${FIELD_LABEL[field]}: avvalgi "${s.header}" ustuni bu faylda yo'q.`);
    }
  }
  // The name and price columns found by content alone (no header backs them up)
  // are shown to a person before writing, however clear the content looks.
  for (const f of ['name', 'price'] as PriceField[]) {
    const p = picks[f];
    if (p && p.source === 'content' && !unsure.includes(f)) unsure.push(f);
  }
  return { picks, changes, unsure };
}

/** What to remember for this store after a file is written. */
export function buildSavedMapping(headers: string[], rows: unknown[][], cols: Partial<Record<PriceField, number>>, lastRows?: number): SavedMapping {
  const fields: SavedMapping['fields'] = {};
  for (const [field, index] of Object.entries(cols) as Array<[PriceField, number | undefined]>) {
    if (index == null) continue;
    const s = shapeOf(rows.map((r) => r[index]));
    fields[field] = { header: headers[index] ?? '', index, shape: { numeric: s.numeric, median: s.median, wordy: s.wordy, barcode: s.barcode } };
  }
  return { v: 2, fields, lastRows, savedAt: new Date().toISOString() };
}

/**
 * The header row: the first of the top 30 rows naming a product and a price
 * column. -1 when there is none (a file without headers) — then columns are
 * recognised by content alone.
 */
export function findHeaderRow(all: unknown[][]): number {
  for (let i = 0; i < Math.min(all.length, 30); i++) {
    const cells = (all[i] ?? []).map(text);
    if (cells.some((c) => HEADER_WORDS.name.test(c)) && cells.some((c) => headerScore('price', c) > 0)) return i;
  }
  // a header row with at least two recognisable words, even without both name and price
  for (let i = 0; i < Math.min(all.length, 30); i++) {
    const cells = (all[i] ?? []).map(text);
    const hits = (Object.keys(HEADER_WORDS) as PriceField[]).filter((f) => cells.some((c) => headerScore(f, c) > 0)).length;
    if (hits >= 2 && cells.every((c) => cellNumber(c) == null || c === '')) return i;
  }
  return -1;
}
