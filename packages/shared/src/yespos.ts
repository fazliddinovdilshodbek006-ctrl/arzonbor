import type { ImportRowDto } from './types.js';

/**
 * YesPos (the POS most partner stores use) as a price source. Their read API
 * gives a catalogue (id, name, the store's own code "sku", IKPU) and, per
 * branch, price + stock. No barcode, unit or promo price: YesPos says what is
 * not in their docs does not exist on their side.
 */
export interface YesposProduct {
  id: number;
  name: string;
  sku: string;
  classcode?: string;
  category?: number;
}
export interface YesposInfo {
  product_id: number;
  price: number;
  stock: number;
  low_stock?: number;
}

/** One store's YesPos link, from the YESPOS_STORES setting (JSON array). */
export interface YesposStoreConfig {
  /** ArzonBor Store.id. */
  storeId: string;
  /** Name of the env var that holds this store's API key (the key itself never sits in config). */
  keyEnv: string;
  /** YesPos branch id (from /branch/list). */
  branch: number;
  /**
   * Which YesPos field is the code in this store's price files: 'sku' when
   * the files were exported from YesPos (then the existing code → barcode
   * links carry over), 'id' otherwise (codes become "yp:<id>").
   */
  code: 'sku' | 'id';
  /** 'dry' = only report what would change; 'apply' = write prices. */
  mode: 'dry' | 'apply';
}

/**
 * YESPOS_STORES (JSON array) as store configs. `applyRaw` is YESPOS_APPLY: a
 * comma list of store ids switched to writing prices, so a store can be turned
 * on or off without retyping the (sensitive) YESPOS_STORES value.
 */
export function parseYesposStores(raw: string | undefined, applyRaw?: string): YesposStoreConfig[] {
  if (!raw?.trim()) return [];
  const apply = new Set((applyRaw ?? '').split(',').map((s) => s.trim()).filter(Boolean));
  const list = JSON.parse(raw) as unknown;
  if (!Array.isArray(list)) throw new Error('YESPOS_STORES must be a JSON array');
  return list.map((x, i) => {
    const c = x as Partial<YesposStoreConfig>;
    if (!c.storeId || !c.keyEnv || !Number.isInteger(c.branch)) throw new Error(`YESPOS_STORES[${i}]: storeId, keyEnv and branch are required`);
    return { storeId: c.storeId, keyEnv: c.keyEnv, branch: c.branch!, code: c.code === 'id' ? 'id' : 'sku', mode: c.mode === 'apply' || apply.has(c.storeId) ? 'apply' : 'dry' };
  });
}

export function yesposCode(p: YesposProduct, code: 'sku' | 'id'): string | null {
  if (code === 'id') return `yp:${p.id}`;
  const sku = (p.sku ?? '').trim();
  return sku || null;
}

/**
 * The catalogue and one branch's prices, as the rows of a price file, so the
 * normal import (matching, safety check, "Arzonladi", price history) handles
 * them. Products with no price for this branch (0 = missing or deleted) are
 * left out, so the import marks them "rastada yo'q". Stock is passed along
 * but the import ignores it (stores sell goods never entered as received).
 */
export function yesposRows(products: YesposProduct[], info: YesposInfo[], code: 'sku' | 'id'): { rows: ImportRowDto[]; noPrice: number; noCode: number; duplicateCodes: number } {
  const byId = new Map(info.map((i) => [i.product_id, i]));
  const seen = new Set<string>();
  const rows: ImportRowDto[] = [];
  let noPrice = 0, noCode = 0, duplicateCodes = 0;
  for (const p of products) {
    const i = byId.get(p.id);
    if (!i || !(i.price > 0)) { noPrice++; continue; }
    const c = yesposCode(p, code);
    if (!c) { noCode++; continue; }
    if (seen.has(c)) { duplicateCodes++; continue; }
    seen.add(c);
    rows.push({ code: c, name: (p.name ?? '').trim(), price: Math.round(i.price), stock: i.stock, unit: null, barcode: null });
  }
  return { rows, noPrice, noCode, duplicateCodes };
}
