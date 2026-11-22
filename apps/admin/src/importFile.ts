import { unzipSync, strFromU8 } from 'fflate';
import type { ImportRowDto } from '@arzonbor/shared';

export type Field = 'name' | 'code' | 'price' | 'stock' | 'unit' | 'barcode';
export const FIELDS: Array<{ id: Field; label: string; required?: boolean }> = [
  { id: 'name', label: 'Mahsulot nomi', required: true },
  { id: 'price', label: 'Sotuv narxi', required: true },
  { id: 'code', label: 'Kod (artikul)' },
  { id: 'unit', label: "O'lchov birligi" },
  { id: 'stock', label: 'Qoldiq' },
  { id: 'barcode', label: 'Shtrix-kod' },
];

/** Column header words per field, in Russian, Uzbek (both scripts) and English. */
const HEADER_WORDS: Record<Field, RegExp> = {
  name: /(товар|наименован|номенклатур|название|mahsulot|nomi|номи|маҳсулот|^name|product)/i,
  price: /(цена|narx|нарх|price|стоимость продаж|розн)/i,
  code: /(артикул|^код|kod|code|sku)/i,
  unit: /(ед\.?\s*изм|единиц|birlik|бирлик|unit|^ед)/i,
  stock: /(остат|qoldiq|қолдиқ|stock|количеств|кол-во)/i,
  barcode: /(штрих|barcode|shtrix|^шк$|ean)/i,
};
/** Columns that look like a price but are the store's cost. */
const NOT_PRICE = /(себестоим|закуп|cost|tannarx|таннарх|входн|приход)/i;

export interface SheetData {
  headerRow: number;
  headers: string[];
  rows: unknown[][];
}

/**
 * Minimal .xlsx reader: the first sheet's cells, row by row. Written by hand
 * because till exports often carry a wrong sheet size ("A1"), which makes
 * ready-made readers return an empty sheet.
 */
export function readXlsx(buf: ArrayBuffer): unknown[][] {
  const files = unzipSync(new Uint8Array(buf));
  const xml = (name: string) => {
    const key = Object.keys(files).find((k) => k.replace(/^\//, '').toLowerCase() === name.toLowerCase());
    return key ? new DOMParser().parseFromString(strFromU8(files[key]), 'application/xml') : null;
  };
  // the first sheet listed in the workbook
  const wb = xml('xl/workbook.xml');
  const rels = xml('xl/_rels/workbook.xml.rels');
  const firstRid = wb?.getElementsByTagName('sheet')[0]?.getAttribute('r:id');
  let target = 'worksheets/sheet1.xml';
  for (const r of Array.from(rels?.getElementsByTagName('Relationship') ?? [])) {
    if (r.getAttribute('Id') === firstRid) target = r.getAttribute('Target') ?? target;
  }
  const sheetPath = target.startsWith('/') ? target.slice(1) : `xl/${target}`;
  const sheet = xml(sheetPath);
  if (!sheet) throw new Error('sheet not found');
  const shared = Array.from(xml('xl/sharedStrings.xml')?.getElementsByTagName('si') ?? []).map((si) =>
    Array.from(si.getElementsByTagName('t')).map((t) => t.textContent ?? '').join(''),
  );
  const colIndex = (ref: string) => {
    let n = 0;
    for (const ch of ref.replace(/\d+$/, '')) n = n * 26 + (ch.charCodeAt(0) - 64);
    return n - 1;
  };
  const out: unknown[][] = [];
  for (const row of Array.from(sheet.getElementsByTagName('row'))) {
    const r = Number(row.getAttribute('r') ?? out.length + 1) - 1;
    const cells: unknown[] = [];
    let next = 0;
    for (const c of Array.from(row.getElementsByTagName('c'))) {
      const ref = c.getAttribute('r');
      const i = ref ? colIndex(ref) : next;
      next = i + 1;
      const t = c.getAttribute('t');
      const v = c.getElementsByTagName('v')[0]?.textContent ?? null;
      let val: unknown = v;
      if (t === 's') val = v == null ? null : shared[Number(v)];
      else if (t === 'inlineStr') val = Array.from(c.getElementsByTagName('t')).map((x) => x.textContent ?? '').join('');
      else if (t === 'b') val = v === '1';
      else if (t !== 'str' && v != null && v !== '' && !Number.isNaN(Number(v))) val = Number(v);
      cells[i] = val;
    }
    out[r] = cells;
  }
  return Array.from(out, (r) => r ?? []);
}

const text = (v: unknown) => (v == null ? '' : String(v).trim());

/** Reads .xlsx or .csv; finds the header row (the first one naming a product and a price column). */
export async function readSheet(file: File): Promise<SheetData> {
  let all: unknown[][];
  if (/\.csv$/i.test(file.name)) {
    const body = await file.text();
    const sep = (body.split('\n')[0].match(/;/g)?.length ?? 0) > (body.split('\n')[0].match(/,/g)?.length ?? 0) ? ';' : ',';
    all = body.split(/\r?\n/).map((line) => line.split(sep).map((c) => c.replace(/^"|"$/g, '')));
  } else {
    all = readXlsx(await file.arrayBuffer());
  }
  let headerRow = 0;
  for (let i = 0; i < Math.min(all.length, 30); i++) {
    const cells = all[i].map(text);
    if (cells.some((c) => HEADER_WORDS.name.test(c)) && cells.some((c) => HEADER_WORDS.price.test(c) && !NOT_PRICE.test(c))) {
      headerRow = i;
      break;
    }
  }
  const headers = all[headerRow].map(text);
  return { headerRow, headers, rows: all.slice(headerRow + 1) };
}

/** Column index per field: the store's saved choice first, otherwise guessed from the headers. */
export function guessColumns(headers: string[], saved?: Partial<Record<Field, string>>): Partial<Record<Field, number>> {
  const out: Partial<Record<Field, number>> = {};
  const used = new Set<number>();
  for (const f of FIELDS) {
    const want = saved?.[f.id];
    let idx = want != null ? headers.findIndex((h) => h === want) : -1;
    if (idx < 0) {
      idx = headers.findIndex(
        (h, i) =>
          !used.has(i) &&
          h &&
          HEADER_WORDS[f.id].test(h) &&
          !(f.id === 'price' && NOT_PRICE.test(h)) &&
          // "Артикул*ШК" is neither a plain code nor a barcode
          !(f.id !== 'name' && h.includes('*')),
      );
    }
    if (idx >= 0) {
      out[f.id] = idx;
      used.add(idx);
    }
  }
  return out;
}

const num = (v: unknown): number | null => {
  if (typeof v === 'number') return Number.isFinite(v) ? v : null;
  const s = text(v).replace(/\s/g, '').replace(',', '.');
  if (!s) return null;
  const n = Number(s);
  return Number.isFinite(n) ? n : null;
};

export function toRows(sheet: SheetData, cols: Partial<Record<Field, number>>): ImportRowDto[] {
  const get = (r: unknown[], f: Field) => (cols[f] != null ? r[cols[f]!] : null);
  return sheet.rows
    .map((r) => ({
      name: text(get(r, 'name')),
      price: num(get(r, 'price')),
      code: text(get(r, 'code')) || null,
      unit: text(get(r, 'unit')) || null,
      stock: num(get(r, 'stock')),
      barcode: text(get(r, 'barcode')) || null,
    }))
    .filter((r) => r.name);
}

/** CSV for the store to fill in: what each unclear product is. */
export function unknownCsv(lines: Array<{ code: string | null; name: string; price: number | null }>): string {
  const esc = (v: unknown) => `"${String(v ?? '').replace(/"/g, '""')}"`;
  return ['Kod;Nomi;Narx;Bu nima? (masalan: konfet, sut, o\'yinchoq)', ...lines.map((l) => [l.code, l.name, l.price, ''].map(esc).join(';'))].join('\n');
}
