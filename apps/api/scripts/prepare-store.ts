/**
 * New store's raw file -> prepared .json for admin "Fayl yuklash", plus lists to read by hand.
 * export*.txt rows: [id, name, nameOriginal, nameLatin, nameCyrillic, nameRu, category, familyId, variantLabel, [[storeId, amount]], barcode, unit?]
 * (unit = Product.unit, optional: with it a row sold by the piece never joins a product sold by the kilo).
 * Never touches the database. Work folder: store.json, raw.json, export1.txt.., qaror.json (optional).
 *   cd apps/api && npx tsx --max-old-space-size=6000 scripts/prepare-store.ts <folder>
 * The folder holds partners' data: keep it outside this public repo.
 */
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { MatchIndex, cleanProductName, detectColumns, findHeaderRow, getDefaultDictionary, importKey, isJunkPrice, junkPriceReason, nameSizes, nameWords, realBarcode, similarity, storeNameToUzbek } from '@arzonbor/shared';
import { planNewRows, type CatalogueRow } from '../src/import/autoPlan.js';
const D = process.argv[2]; // ish papkasi: store.json, raw.json, export*.txt, qaror.json (ixtiyoriy)
const J = (f: string) => JSON.parse(readFileSync(`${D}/${f}`, 'utf8'));
const store = J('store.json');
const q = existsSync(`${D}/qaror.json`) ? J('qaror.json') : {};
// qaror.json: { same: {kod: productId}, notSame: [kod], drop: [kod], category: {kod: BOLIM}, name: {kod: nom} }
const same: Record<string, string> = q.same ?? {}; const notSame = new Set<string>(q.notSame ?? []); const drop = new Set<string>(q.drop ?? []);
const cat: CatalogueRow[] = []; const codeOf = new Map<string, string>();
// 12 va 13 xonali yozuvi bitta kod: "0" bilan boshlangani
const bc13 = (b: string) => b.padStart(13, '0'); const byBarcode = new Map<string, string>();
for (let i = 1; existsSync(`${D}/export${i}.txt`); i++) {
  let x = J(`export${i}.txt`); x = (x.data?.rows ?? x)[0].x;
  for (const r of x) if (r[10]) { codeOf.set(r[0], bc13(r[10])); byBarcode.set(bc13(r[10]), r[0]); }
  for (const r of x) cat.push({ id: r[0], name: r[1], nameOriginal: r[2], nameLatin: r[3], nameCyrillic: r[4], nameRu: r[5], category: r[6], familyId: r[7], variantLabel: r[8], prices: (r[9] ?? []).map((p: any) => ({ storeId: p[0], amount: p[1] })), unit: r[11] ?? null });
}
if (cat.some((c) => c.prices.some((p) => p.storeId === store.id))) throw new Error("Bu do'kon bazada bor: bu yo'l faqat yangi do'kon uchun");
const byId = new Map(cat.map((c) => [c.id, c]));
const show = (id: string) => { const c = byId.get(id)!; return `${c.nameLatin ?? c.name} [${c.prices.map((p) => p.amount).join(', ')}]`; };

const all = J('raw.json') as unknown[][]; const t = (v: unknown) => (v == null ? '' : String(v).trim());
const h = findHeaderRow(all); const heads = all[h].map(t); const body = all.slice(h + 1);
const picked = detectColumns(heads, body, null); const col: any = Object.fromEntries(Object.entries(picked.picks).map(([k, p]) => [k, p!.index]));
Object.assign(col, q.columns ?? {}); // ustun noto'g'ri topilsa: { "price": 8 }
console.log('ustunlar', Object.fromEntries(Object.entries(col).map(([k, i]) => [k, heads[i as number]])), 'noaniq:', picked.unsure);
const stat: Record<string, number> = { 'fayldagi qatorlar': body.length }; const add = (k: string) => { stat[k] = (stat[k] ?? 0) + 1; };
const junk: string[] = []; const seen = new Set<string>(); const input: Array<{ code: string; name: string; price: number; byWeight: boolean }> = []; const bar = new Map<string, string>(); const barSeen = new Map<string, string[]>();
for (const r of body) {
  const name = t(r[col.name]); const b = realBarcode(r[col.barcode]); const code = t(r[col.code]) || (b ?? ''); const price = Math.round(Number(t(r[col.price]).replace(/\s/g, '').replace(',', '.')));
  if (!name) { add('nomsiz'); continue; }
  if (!(price > 0)) { add('narxsiz'); continue; }
  // 999 999, 999 990, 86 so'm kabi soxta narx: qo'shilmaydi, 4_qoshilmaydi.txt ga yoziladi
  if (isJunkPrice(price)) { add('narxi soxta'); junk.push(`${t(r[col.code])} | ${name} | ${price} | ${junkPriceReason(price)}`); continue; }
  if (!code) { add('kodsiz'); continue; }
  if (seen.has(code)) { add('kod takror'); continue; }
  seen.add(code);
  if (drop.has(code)) { add("qo'lda chiqarilgan"); continue; }
  if (b) barSeen.set(b, [...(barSeen.get(b) ?? []), code]);
  input.push({ code, name, price, byWeight: /кг|kg/i.test(t(r[col.unit])) });
}
// Bitta kod ikki xil tovarda bo'lsa, unga ishonib bo'lmaydi
for (const [b, codes] of barSeen) if (codes.length === 1) bar.set(codes[0], b); else stat["kodi faylda takror (ishlatilmaydi)"] = (stat["kodi faylda takror (ishlatilmaydi)"] ?? 0) + codes.length;
stat['haqiqiy shtrix-kodli'] = bar.size;
const rowOf = new Map(input.map((r) => [r.code, r])); const clash: string[] = []; const byCode: string[] = [];
// Kodi bazadagi mahsulotniki: nomi, hajmi va narxi ham mos kelsagina o'sha mahsulot
const taken = new Set(Object.values(same));
for (const r of input) {
  const id = bar.has(r.code) ? byBarcode.get(bc13(bar.get(r.code)!)) : undefined;
  if (!id || same[r.code] || notSame.has(r.code)) continue;
  const c = byId.get(id)!; const mine = [r.name, storeNameToUzbek(r.name)].map(importKey);
  const theirs = [c.name, c.nameOriginal, c.nameLatin, c.nameRu].filter((x): x is string => !!x).map(importKey);
  const W = (k: string) => nameWords(k).filter((w) => w.length >= 3 && !/\d/.test(w));
  const word = mine.some((a) => theirs.some((b) => W(a).some((x) => W(b).some((y) => similarity(x, y) >= 80))));
  const sizes = (k: string[]) => new Set(k.map((x) => nameSizes(x).map((s) => s.v).join('|')).filter(Boolean));
  const [sa, sb] = [sizes(mine), sizes(theirs)]; const size = !sa.size || !sb.size || [...sa].some((x) => sb.has(x));
  const price = c.prices.length === 0 || c.prices.some((p) => Math.max(p.amount / r.price, r.price / p.amount) < 1.7);
  const line = `${r.code} | ${r.name} | ${r.price} → ${id} ${show(id)}`;
  if (word && size && price && !taken.has(id)) { same[r.code] = id; taken.add(id); byCode.push(line); }
  else clash.push(`${line} | ${[!word && 'nomi', !size && 'hajmi', !price && 'narxi', taken.has(id) && 'mahsulot band'].filter(Boolean).join(', ')} mos emas`);
} const rows: any[] = []; const joined = new Set<string>();
for (const [code, id] of Object.entries(same)) {
  const r = rowOf.get(code); if (!r || !byId.has(id)) throw new Error(`qaror.json same: ${code} → ${id} topilmadi`);
  if (joined.has(id)) { console.log('ikki kod bitta mahsulotga:', code, id); continue; }
  joined.add(id); rows.push({ code, original: r.name, price: r.price, unit: r.byWeight ? 'kg' : 'dona', sameAs: id });
}
const dto: any = { updated: [], suspicious: [], linked: [], created: [], unknown: [], excluded: [], review: [], held: [], missing: [], safety: [], skipped: 0, unchanged: 0 };
const res = planNewRows(dto, input.filter((r) => !same[r.code]), cat, { storeId: store.id, brands: [], dict: getDefaultDictionary(), choices: Object.fromEntries([...notSame].map((c) => [c, 'new'])), ownProducts: new Set(), joined, seenNames: new Set(), barcodeOf: () => undefined });
const extra = [] as typeof res.created;
for (const l of res.links) {
  const r = rowOf.get(l.code!)!;
  if (notSame.has(l.code!)) extra.push({ id: '', name: storeNameToUzbek(r.name), original: r.name, category: byId.get(l.productId)!.category as any, byWeight: r.byWeight, amount: r.price, code: r.code, familyId: null, label: null });
  else rows.push({ code: r.code, original: r.name, price: r.price, unit: r.byWeight ? 'kg' : 'dona', sameAs: l.productId });
}
const fam = new Map(res.families.map((f) => [f.id, f])); const inFam = new Map(cat.filter((c) => c.familyId).map((c) => [c.familyId!, c.id]));
const isNew = [...res.created, ...extra];
for (const p of isNew) {
  const f = p.familyId && !notSame.has(p.code!) ? fam.get(p.familyId) : undefined; const target = p.familyId && !notSame.has(p.code!) ? (inFam.get(p.familyId) ?? f?.anchor?.productId) : undefined;
  rows.push({ code: p.code, original: p.original, price: p.amount, unit: p.byWeight ? 'kg' : 'dona', name: q.name?.[p.code!] ?? p.name, category: q.category?.[p.code!] ?? p.category,
    ...(target ? { flavourOf: target, otherLabel: f?.anchor?.label ?? null } : f ? { familyKey: p.familyId } : {}),
    ...(target || f ? { familyName: f?.name ?? byId.get(target!)!.nameLatin ?? p.name, label: p.label } : {}) });
}
for (const r of rows) if (bar.has(r.code)) r.barcode = bar.get(r.code);
writeFileSync(`${D}/${store.name.replace(/[^\p{L}\p{N} ._-]/gu, '')}.json`, JSON.stringify({ kind: 'arzonbor-prepared-store', version: 1, store, rows }));

// O'qish uchun ro'yxatlar
const T = (f: string, L: string[]) => { writeFileSync(`${D}/${f}`, L.join('\n')); stat[f] = L.length; };
T('1_boglangan.txt', dto.linked.map((l: any) => `${l.code} | ${l.name} | ${l.price} → ${show(l.productId)}${bar.has(l.code) && codeOf.has(l.productId) && bc13(bar.get(l.code)!) !== codeOf.get(l.productId) ? ' | SHTRIX-KODI BOSHQA' : ''}`));
T('2_tam.txt', rows.filter((r) => r.flavourOf).map((r) => `${r.code} | ${r.original} | ${r.price} → ${show(r.flavourOf)} | ta'm: ${r.label ?? '-'}`));
T('3_narxi_keskin.txt', dto.review.filter((l: any) => l.why === 'price').map((l: any) => `${l.code} | ${l.name} | ${l.price} → ${l.productId ?? ''} ${l.productName} (${l.otherPrice})`));
// bir xil bo'lishi ehtimoli katta, lekin bitta so'z farq qiladi (navi, kattaligi, kelib chiqishi, brendsiz juftlik): qaror.json same/notSame
T('3b_ehtimoliy.txt', dto.review.filter((l: any) => l.why !== 'price').map((l: any) => `${l.code} | ${l.name} | ${l.price} → ${l.productId ?? ''} ${l.productName} (${l.otherPrice}) | farq: ${(l.diff ?? []).join(' ')}`));
T('4_qoshilmaydi.txt', [...junk, ...dto.held.map((l: any) => `${l.code} | ${l.name} | ${l.price} | ${l.label}`)]);
T('5_bolimi_noaniq.txt', rows.filter((r) => r.category === 'ANIQLANMAGAN').map((r) => `${r.code} | ${r.original} | ${r.price}`));
T('8_kod_boyicha.txt', byCode);
T('9_kod_ziddiyat.txt', clash);
const ix = new MatchIndex(cat.map((c) => ({ id: c.id, name: c.name, names: [c.nameOriginal, c.nameLatin, c.nameCyrillic, c.nameRu], prices: c.prices.map((p) => p.amount), byWeight: c.unit === 'kg' })));
const used = new Set(rows.map((r) => r.sameAs).filter(Boolean)); const cand: Array<[number, string]> = [];
for (const r of rows) {
  if (r.sameAs || r.flavourOf || notSame.has(r.code)) continue;
  const m = ix.find([cleanProductName(r.original), r.original, r.name], r.price, (id) => used.has(id)); if (!m || m.verdict === 'different') continue;
  cand.push([m.verdict === 'same' ? 0 : 1, `${r.code} | ${r.original} | ${r.price} → ${m.productId} ${show(m.productId)} | ${m.reason ?? ''}/${m.unsure ?? ''} farq: ${m.diff.join(' ')}`]);
}
T('6_nomzodlar.txt', cand.sort((a, b) => a[0] - b[0]).map((x) => x[1]));
T('7_yangilar_bolimi.txt', rows.filter((r) => r.category).sort((a, b) => a.category.localeCompare(b.category)).map((r) => `${r.code} | ${r.category} | ${r.original} → ${r.name}`));
console.log({ ...stat, "nomi takror (qo'shilmagan)": dto.skipped, 'faylga tushdi': rows.length, 'mavjudga narx': rows.filter((r) => r.sameAs).length, "ta'm": rows.filter((r) => r.flavourOf).length, yangi: rows.filter((r) => r.name && !r.flavourOf).length });
process.exit(0);
