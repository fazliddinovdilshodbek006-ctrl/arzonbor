/**
 * Turns a store's sorted product list (exported from the "Saralangan ro'yxat"
 * sheet as JSON) into a Prisma migration that inserts the store, its products
 * and prices. Migrations run once on the next API deploy.
 *
 * NOTE: the output contains the store's names and prices — partners' private
 * data. Don't commit it; a direct admin-panel upload is planned instead.
 * Each product's store name is saved untouched in "nameOriginal"; Latin /
 * Cyrillic names, pack size and the review flag are filled in by the API
 * (src/names/pipeline.ts) automatically, because new rows start at
 * namesVersion 0.
 *
 * Usage:
 *   npx tsx scripts/build-store-import.ts <products.json> <store.json> <out/migration.sql>
 *
 * A second branch of a chain shares many products with the first. Rows with
 * "linkTo": "<existing product id>" add only this store's price to that
 * product, so the app compares the two stores on one card. Rows with
 * "skip": true (another row of the same product) are left out. A row whose
 * category is "Aniqlanmagan …" (the store still has to say what it is) gets
 * a section guessed from its name; fix it in the admin panel later.
 *
 * store.json: { id, name, brand, address, regionId, workingHoursStart,
 *               workingHoursEnd, lat, lng, idPrefix, featured: string[],
 *               ignoreStock?: boolean }
 * ignoreStock: the store doesn't record goods received, so its stock column
 * is mostly 0 even for goods on the shelf — every priced product is shown as
 * in stock.
 */
import { readFileSync, writeFileSync } from 'node:fs';
import { buildSearchKey, cleanSearchExtra, guessProductCategory, type ProductCategoryId } from '../packages/shared/src/index.js';

interface Row {
  category: string;
  name: string;
  original: string;
  code: string;
  unit: string;
  stock: number | null;
  price: number | null;
  typeUz: string | null;
  typeUzCyr: string | null;
  typeRu: string | null;
  typeEn: string | null;
  nameCyr: string | null;
  keywords: string | null;
  linkTo?: string;
  skip?: boolean;
}

interface StoreConfig {
  id: string;
  name: string;
  brand: string;
  address: string;
  regionId: string;
  workingHoursStart: string;
  workingHoursEnd: string;
  lat: number | null;
  lng: number | null;
  idPrefix: string;
  featured: string[];
  ignoreStock?: boolean;
}

/** The sorted file's detailed categories → the app's 8 sections. */
const CATEGORY_MAP: Record<string, ProductCategoryId> = {
  'Sut mahsulotlari': 'SUT_TUXUM',
  "Sariyog' va margarin": 'SUT_TUXUM',
  Tuxum: 'SUT_TUXUM',
  "Go'sht va parranda": 'GOSHT_KOLBASA',
  'Kolbasa va sosiskalar': 'GOSHT_KOLBASA',
  'Yarim tayyor mahsulotlar (chuchvara, xamir va b.)': 'GOSHT_KOLBASA',
  'Non va non mahsulotlari': 'NON',
  "Sabzavot, meva va ko'katlar": 'MEVA_SABZAVOT',
  'Quruq mevalar': 'MEVA_SABZAVOT',
  'Choy': 'ICHIMLIK',
  'Qahva va kakao': 'ICHIMLIK',
  'Energetik ichimliklar': 'ICHIMLIK',
  'Gazli ichimliklar va limonadlar': 'ICHIMLIK',
  'Sharbat va nektarlar': 'ICHIMLIK',
  'Suv va mineral suvlar': 'ICHIMLIK',
  "Gazaklar (chips, suxari, semichka, qurt, yong'oq)": 'SHIRINLIK_GAZAK',
  'Murabbo, asal va quyultirilgan sut': 'SHIRINLIK_GAZAK',
  'Muzqaymoq': 'SHIRINLIK_GAZAK',
  'Pechenye, vafli va krekerlar': 'SHIRINLIK_GAZAK',
  'Shokolad, konfet va shirinliklar': 'SHIRINLIK_GAZAK',
  'Shokoladli pastalar (Nutella va b.)': 'SHIRINLIK_GAZAK',
  'Tortlar va pishiriqlar': 'SHIRINLIK_GAZAK',
  'Un, yorma, guruch va dukkaklilar': 'YORMA_DON',
  'Makaron mahsulotlari': 'YORMA_DON',
  'Tez tayyorlanadigan lapsha': 'YORMA_DON',
  'Tayyor nonushtalar (xlopya)': 'YORMA_DON',
  'Konservalar va marinadlar': 'YORMA_DON',
  'Sous, ketchup va mayonez': 'YORMA_DON',
  'Ziravorlar, tuz, shakar va pishiriq uchun': 'YORMA_DON',
  "O'simlik yog'i": 'YORMA_DON',
  'Bolalar ovqati': 'YORMA_DON',
  'Bolalar uchun gigiyena va aksessuarlar': 'MAISHIY_KIMYO',
  'Kir yuvish vositalari': 'MAISHIY_KIMYO',
  'Oshxona uchun sarflanadigan (folga, plyonka)': 'MAISHIY_KIMYO',
  "Qog'oz mahsulotlari va salfetkalar": 'MAISHIY_KIMYO',
  'Shaxsiy gigiyena': 'MAISHIY_KIMYO',
  'Tagliklar (pampers)': 'MAISHIY_KIMYO',
  'Uy hayvonlari uchun ozuqa': 'MAISHIY_KIMYO',
  'Uy tozalash vositalari': 'MAISHIY_KIMYO',
};

const q = (v: string | null) => (v == null ? 'NULL' : `'${v.replace(/'/g, "''")}'`);
const num = (v: number | null) => (v == null ? 'NULL' : String(v));

const [productsPath, storePath, outPath] = process.argv.slice(2);
// (Region rows above are Namangan-only; extend when other cities are added.)
const rows = JSON.parse(readFileSync(productsPath, 'utf8')) as Row[];
const store = JSON.parse(readFileSync(storePath, 'utf8')) as StoreConfig;

// Same name listed under several store codes → one product. Keep the row
// that is in stock with a price (largest stock wins).
const score = (r: Row) => (r.price ? 1e9 : 0) + (r.stock ?? 0);
const byName = new Map<string, Row>();
const linked: Row[] = [];
for (const r of rows) {
  if (r.skip) continue;
  if (r.linkTo) {
    linked.push(r);
    continue;
  }
  const key = r.name.trim().toLowerCase();
  const prev = byName.get(key);
  if (!prev || score(r) > score(prev)) byName.set(key, r);
}

const unknown = new Set<string>();
const featured = new Set(store.featured.map((n) => n.toLowerCase()));
const lines: string[] = [
  `-- Generated by scripts/build-store-import.ts — ${store.name}: ${byName.size} products`,
  // Make sure the store's region exists (normally seeded already) so this
  // migration can never fail on it.
  `INSERT INTO "Region" ("id","name","parentId") VALUES ('namangan-viloyati','Namangan viloyati',NULL) ON CONFLICT ("id") DO NOTHING;`,
  `INSERT INTO "Region" ("id","name","parentId") VALUES ('namangan-viloyati--namangan-shahri','Namangan shahri','namangan-viloyati') ON CONFLICT ("id") DO NOTHING;`,
  `INSERT INTO "Store" ("id","name","brand","address","regionId","workingHoursStart","workingHoursEnd","status","lat","lng","priceSource")`,
  `VALUES (${q(store.id)},${q(store.name)},${q(store.brand)},${q(store.address)},${q(store.regionId)},${q(store.workingHoursStart)},${q(store.workingHoursEnd)},'ACTIVE',${num(store.lat)},${num(store.lng)},'MANUAL');`,
  '',
];

const products: string[] = [];
const prices: string[] = [];
let featuredCount = 0;
for (const r of byName.values()) {
  const category = r.category.startsWith('Aniqlanmagan') ? guessProductCategory(r.name) : CATEGORY_MAP[r.category];
  if (!category) unknown.add(r.category);
  const id = `${store.idPrefix}_${r.code}`;
  const extraWords = [r.nameCyr, r.typeUz, r.typeUzCyr, r.typeRu, r.typeEn, r.keywords, r.original].filter(Boolean).join(' ').split(/\s+/);
  // a kind's keyword list may name other products ("укроп кинза" on every greens card): keep only this product's
  const extra = cleanSearchExtra([...new Set(extraWords.map((w) => w.toLowerCase()))].join(' '), [r.name, r.original, r.nameCyr]);
  const isFeatured = featured.has(r.name.trim().toLowerCase());
  if (isFeatured) featuredCount += 1;
  // Loose produce/meat sold by weight: price and quality vary by batch.
  const isApproximate = r.unit === 'kg' && (category === 'MEVA_SABZAVOT' || category === 'GOSHT_KOLBASA');
  products.push(
    `(${q(id)},${q(r.name.trim())},${q(r.original?.trim() || r.name.trim())},${q(r.unit)},${isApproximate},${q(category ?? 'YORMA_DON')}::"ProductCategory",${isFeatured},${q(buildSearchKey([r.name, extra]))},${q(extra)})`,
  );
  if (r.price) {
    // Only an exact 0 (or an empty cell) means "none left". Negative stock is
    // a till bookkeeping artefact (sold more than was recorded as received),
    // so the item is on the shelf.
    const inStock = store.ignoreStock || (r.stock != null && r.stock !== 0);
    prices.push(`(${q(`${store.idPrefix}p_${r.code}`)},${q(id)},${q(store.id)},${Math.round(r.price)},'UZS',${inStock},${q(r.code)},NOW())`);
  }
}

// Same product already in the catalogue (first branch): price only. Guarded so
// a product deleted meanwhile is skipped instead of failing the migration.
const linkedPrices: string[] = [];
for (const r of linked) {
  if (!r.price) continue;
  const inStock = store.ignoreStock || (r.stock != null && r.stock !== 0);
  linkedPrices.push(
    `SELECT ${q(`${store.idPrefix}p_${r.code}`)},${q(r.linkTo!)},${q(store.id)},${Math.round(r.price)},'UZS',${inStock},${q(r.code)},NOW() WHERE EXISTS (SELECT 1 FROM "Product" WHERE "id" = ${q(r.linkTo!)})`,
  );
}

if (unknown.size) throw new Error(`Unmapped categories: ${[...unknown].join(', ')}`);

const chunk = <T,>(list: T[], n: number) => Array.from({ length: Math.ceil(list.length / n) }, (_, i) => list.slice(i * n, i * n + n));
for (const part of chunk(products, 500)) {
  lines.push(`INSERT INTO "Product" ("id","name","nameOriginal","unit","isApproximate","category","isFeatured","searchKey","searchExtra") VALUES`);
  lines.push(part.join(',\n') + ';', '');
}
for (const part of chunk(prices, 500)) {
  lines.push(`INSERT INTO "Price" ("id","productId","storeId","amount","currency","inStock","externalCode","updatedAt") VALUES`);
  lines.push(part.join(',\n') + ';', '');
}

for (const part of chunk(linkedPrices, 500)) {
  lines.push(`INSERT INTO "Price" ("id","productId","storeId","amount","currency","inStock","externalCode","updatedAt")`);
  lines.push(part.join('\nUNION ALL\n') + '\nON CONFLICT ("productId","storeId") DO NOTHING;', '');
}

writeFileSync(outPath, lines.join('\n'));
console.log(`${byName.size} products, ${prices.length} prices, ${linkedPrices.length} prices on existing products, ${featuredCount}/${store.featured.length} featured matched`);
