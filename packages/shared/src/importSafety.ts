/**
 * The safety check before a store's price file is written.
 *
 * Most mistakes with a price file are silent: the wrong column taken as the
 * price (cost price, wholesale price, stock), another store's file picked by
 * mistake, a file cut short by the till export. Each of them shows up as an
 * unusual pattern in the preview — almost no codes known, half the products
 * "missing", a large share of prices jumping. Those patterns stop the upload
 * ("block") until a person ticks that they checked; milder ones are warnings.
 */

export type SafetyLevel = 'block' | 'warn';

export interface SafetyIssue {
  code: string;
  level: SafetyLevel;
  message: string;
}

export interface SafetyInput {
  /** Product rows read from the file. */
  rows: number;
  /** Rows dropped: no name, no price, repeated code. */
  skipped: number;
  /** This store's prices that carry a store code (what a file can match). */
  knownCodes: number;
  /** Of those, how many the file has. */
  matchedCodes: number;
  updated: number;
  suspicious: number;
  /** This store's products (in stock) that the file doesn't have. */
  missing: number;
  /** This store's in-stock products before the file. */
  storeInStock: number;
  /** "rastada yo'q" marking is on. */
  markMissing: boolean;
  linked: number;
  created: number;
  unknown: number;
  /** Rows the previous file had (from the store's saved columns). */
  lastRows?: number;
  /** Notes on columns that moved/changed since the store's last file. */
  columnChanges?: string[];
  /** Required columns (name, price) found only by a weak guess. */
  unsureColumns?: string[];
}

export const SAFETY_LIMITS = {
  /** Below this share of the store's known codes found, the code column or the store is probably wrong. */
  minCodeMatch: 0.5,
  /** More than this share of the store's products absent → the file is probably cut short. */
  maxMissing: 0.3,
  /** More than this share of the matched prices moving by over 50% → probably the wrong price column. */
  maxSuspicious: 0.1,
  /** A file with fewer than this share of last time's rows. */
  minRowsVsLast: 0.6,
  /** A new store's file linking less than this share to products already in the base. */
  minNewStoreLink: 0.5,
};

const pct = (x: number) => `${Math.round(x * 100)}%`;

export function checkImportSafety(i: SafetyInput, limits = SAFETY_LIMITS): SafetyIssue[] {
  const out: SafetyIssue[] = [];
  const add = (code: string, level: SafetyLevel, message: string) => out.push({ code, level, message });

  if (i.columnChanges?.length) {
    add('columns_changed', 'block', `Fayl ustunlari bu do'konning avvalgi faylidan farq qiladi: ${i.columnChanges.join(' ')} Ustunlar to'g'ri tanlanganini tekshiring.`);
  }
  if (i.unsureColumns?.length) {
    add('columns_unsure', 'block', `${i.unsureColumns.join(', ')} ustuni sarlavhasiz, faqat ichidagi ma'lumotdan taxmin qilindi. Namunaga qarab to'g'riligini tekshiring.`);
  }
  if (i.knownCodes >= 30) {
    const share = i.matchedCodes / i.knownCodes;
    if (share < limits.minCodeMatch) {
      add(
        'codes_unmatched',
        'block',
        `Bu do'konning ${i.knownCodes} ta mahsulot kodidan faqat ${i.matchedCodes} tasi (${pct(share)}) faylda topildi. Kod ustuni noto'g'ri tanlangan yoki bu boshqa do'konning fayli bo'lishi mumkin.`,
      );
    }
  }
  if (i.markMissing && i.storeInStock >= 30 && i.missing / i.storeInStock > limits.maxMissing) {
    add(
      'many_missing',
      'block',
      `Bu do'konning ${i.storeInStock} ta mahsulotidan ${i.missing} tasi (${pct(i.missing / i.storeInStock)}) faylda yo'q va "rastada yo'q" bo'lib qoladi. Fayl to'liq emasdir — to'liq faylni so'rang yoki "rastada yo'q qilish"ni o'chiring.`,
    );
  }
  const compared = i.matchedCodes;
  if (compared >= 30 && i.suspicious / compared > limits.maxSuspicious) {
    add(
      'many_suspicious',
      'block',
      `${i.suspicious} ta mahsulot narxi (${pct(i.suspicious / compared)}) 50% dan ko'p o'zgargan. Narx ustuni o'rniga tannarx, ulgurji narx yoki qoldiq tanlangan bo'lishi mumkin.`,
    );
  }
  if (i.lastRows && i.lastRows >= 50 && i.rows < i.lastRows * limits.minRowsVsLast) {
    add('rows_dropped', 'block', `Faylda ${i.rows} ta qator bor, o'tgan safar ${i.lastRows} ta edi. Fayl kesilib qolgan bo'lishi mumkin.`);
  }
  if (i.rows >= 20 && i.skipped / i.rows > 0.3) {
    add('many_skipped', 'warn', `${i.skipped} ta qator (${pct(i.skipped / i.rows)}) narxsiz yoki takror bo'lgani uchun o'tkazib yuboriladi.`);
  }
  if (i.matchedCodes >= 50 && (i.updated + i.suspicious) / i.matchedCodes > 0.6) {
    add('most_prices_changed', 'warn', `Mavjud mahsulotlarning ${pct((i.updated + i.suspicious) / i.matchedCodes)} qismida narx o'zgargan. Odatda bunchalik ko'p o'zgarmaydi — narx ustunini tekshiring.`);
  }
  const fresh = i.linked + i.created;
  if (i.knownCodes === 0 && fresh >= 50 && i.linked / fresh < limits.minNewStoreLink) {
    add('few_linked', 'warn', `Yangi do'konning ${fresh} ta mahsulotidan faqat ${i.linked} tasi (${pct(i.linked / fresh)}) asosiy bazadagi mahsulotga bog'landi. Qolgani yangi mahsulot bo'lib qo'shiladi.`);
  }
  return out;
}

/** Blockers the person hasn't ticked yet. */
export function unconfirmedBlockers(issues: SafetyIssue[], confirmed: string[] | undefined): SafetyIssue[] {
  const ok = new Set(confirmed ?? []);
  return issues.filter((x) => x.level === 'block' && !ok.has(x.code));
}
