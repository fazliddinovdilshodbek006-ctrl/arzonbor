import type { ProductCategoryId } from './categories.js';

export type StoreStatus = 'ACTIVE' | 'PENDING';
export type PriceSourceKind = 'MANUAL' | 'POS';

export interface RegionDto {
  id: string;
  name: string;
  parentId: string | null;
}

export interface RegionNode extends RegionDto {
  children: RegionNode[];
}

export interface StoreDto {
  id: string;
  name: string;
  brand: string;
  address: string;
  regionId: string;
  regionName: string;
  workingHoursStart: string;
  workingHoursEnd: string;
  /** Shown on the store card with a call button; null until the admin fills it in. */
  phone: string | null;
  status: StoreStatus;
  lat: number | null;
  lng: number | null;
  /** Only returned to the admin (back-office); the public API leaves these out. */
  priceSource?: PriceSourceKind;
  posIp?: string | null;
}

export interface ProductDto {
  id: string;
  name: string;
  // Auto-translated from `name`; null until translation succeeds (or the
  // product predates the translation feature) — see localizedProductName().
  nameRu: string | null;
  nameEn: string | null;
  // The name in Uzbek Latin / Uzbek Cyrillic (see script.ts); null only for
  // products the API hasn't processed yet.
  nameLatin?: string | null;
  nameCyrillic?: string | null;
  unit: string;
  imageUrl: string | null;
  isApproximate: boolean;
  category: ProductCategoryId;
}

export type UzbekScript = 'latin' | 'cyrillic';

/**
 * Product name in the given app language (and, for Uzbek, script), falling
 * back to the store's name if a form isn't ready yet.
 */
export function localizedProductName(
  product: Pick<ProductDto, 'name' | 'nameRu' | 'nameEn' | 'nameLatin' | 'nameCyrillic'>,
  language: 'uz' | 'ru' | 'en',
  script: UzbekScript = 'latin',
): string {
  if (language === 'ru') return product.nameRu ?? product.name;
  if (language === 'en') return product.nameEn ?? product.name;
  return (script === 'cyrillic' ? product.nameCyrillic : product.nameLatin) ?? product.name;
}

export interface ProductPriceDto {
  storeId: string;
  storeName: string;
  amount: number;
  currency: string;
  /** false when the store has none left; the price is kept for reference. */
  inStock: boolean;
  updatedAt: string;
  /** "Arzonladi" / "Qimmatladi": the latest change of this store's price (see priceChange.ts); null if it never changed. */
  priceChange?: PriceChangeDto | null;
}

export interface PriceChangeDto {
  direction: 'down' | 'up';
  /** The earlier price. */
  from: number;
  to: number;
  /** How many so'm it moved (positive). */
  amount: number;
  /** Percent moved (positive), to one decimal (two when below 0.1). */
  percent: number;
  /** ISO date the earlier price started: the day it is compared with. */
  since: string | null;
  /** ISO date of the change. */
  changedAt: string | null;
}

/** One store's price over time, for the price chart on the big product card. */
export interface ProductPriceHistoryDto {
  storeId: string;
  storeName: string;
  inStock: boolean;
  /** Oldest first; each step is a real change (see priceSteps in priceChange.ts). */
  steps: Array<{
    amount: number;
    startedAt: string;
    change: { direction: 'down' | 'up'; amount: number; percent: number } | null;
  }>;
}

export interface ProductWithFromPriceDto extends ProductDto {
  /** Cheapest in-stock price; null when no store has it in stock. */
  fromPrice: number | null;
  currency: string;
  /** Number of stores that have it in stock. */
  storeCount: number;
  /** Every store that lists it, in stock or not (for the store filter). Missing in older API answers. */
  storeIds?: string[];
  /** The latest change of the cheapest in-stock price; null if it never changed. */
  priceChange?: PriceChangeDto | null;
  inStock: boolean;
  isFeatured: boolean;
  /** Cart refresh only: the old ids of cards that were merged into this one. */
  replacesIds?: string[];
  /** Set when this card is one flavour of a family (see GET /products/:id/variants). */
  familyId?: string | null;
  /** The flavour, when the card is one flavour of a family; null if the store wrote none. */
  variantLabel?: string | null;
  /** In lists: how many flavours this card stands for (1 for an ordinary product). */
  variantCount?: number;
}

/** One flavour of a family, with its price in every store (GET /products/:id/variants). */
export interface ProductVariantDto extends ProductWithFromPriceDto {
  prices: ProductPriceDto[];
}

/** One page of a category (GET /products?category=…&take=…). */
export interface ProductPageDto {
  items: ProductWithFromPriceDto[];
  /** How many products match the filters in total. */
  total: number;
}

export interface CartItemDto {
  id: string;
  productId: string;
  product: ProductDto;
  quantity: number;
}

export interface TelegramAuthRequest {
  initData: string;
}

export interface AuthResponse {
  token: string;
  user: {
    id: string;
    telegramId: string | null;
    firstName: string | null;
    lastName: string | null;
    phone: string | null;
    languageCode: string | null;
  };
}

export interface DashboardStatsDto {
  totalStores: number;
  storesDeltaThisMonth: number;
  totalProducts: number;
  productsDeltaThisMonth: number;
  todayPriceUpdates: number;
  asOf: string;
  activeUsers: number;
  activeUsersWeeklyDeltaPct: number;
  weeklyPriceUpdates: number[];
  recentActivity: { text: string; minutesAgo: number }[];
}

// ── Store file import (admin "Fayl yuklash") ──

/** One row of a store's product file, after the admin picked the columns. */
export interface ImportRowDto {
  code: string | null;
  name: string;
  price: number | null;
  stock?: number | null;
  /** The file's unit text ("Кг", "Штука", "kg"). */
  unit?: string | null;
  barcode?: string | null;
}

export interface ImportOptionsDto {
  /** Add rows whose name doesn't say what the product is (default: no — they wait for the store). */
  includeUnknown?: boolean;
  /** Apply price changes bigger than 50% (default: no — likely a typo in the file). */
  applySuspicious?: boolean;
  /** Mark this store's products that are missing from the file as "rastada yo'q" (default: yes). */
  markMissing?: boolean;
  /** Safety-check blockers the person ticked as checked (codes from ImportPlanDto.safety). */
  confirm?: string[];
  /** Notes from the column detection: what differs from the store's last file (see priceFile.ts). */
  columnChanges?: string[];
  /** Required columns found only by a weak guess. */
  unsureColumns?: string[];
  /**
   * Answers to ImportPlanDto.review, by row code: 'same' joins the row to the
   * product it was compared with, 'new' opens a new card. Rows without an
   * answer stay held back (no card, no price) and are asked again next time.
   */
  reviewChoices?: Record<string, 'same' | 'new'>;
  /**
   * New rows are settled without a person (the admin upload page): every kind
   * of goods goes to its section, names are written in Uzbek, the same product
   * is joined and other flavours share its card (see apps/api/src/import/autoPlan.ts).
   */
  auto?: boolean;
  /**
   * With `auto`: "known" only does the rows whose code is already known and
   * lists the rest in ImportPlanDto.pending; the page then sends those in parts
   * with "new". A request on Vercel has 60 seconds.
   */
  part?: 'known' | 'new';
}

export interface ImportLineDto {
  code: string | null;
  name: string;
  price: number | null;
  /** Detailed category ("Shirinliklar", "O'yinchoqlar"). */
  label?: string;
  /** The catalogue product it updates or joins. */
  productId?: string;
  productName?: string;
  oldPrice?: number;
  /** Another store's price for the same product. */
  otherPrice?: number;
  /**
   * How a new row was tied to a product: by the master base (store code already mapped), by its
   * name, by a person, or 'merged' (a code this store listed twice, merged into one card earlier).
   */
  via?: 'master' | 'name' | 'review' | 'merged';
  /** New products: the name it gets in the app. */
  appName?: string;
  /** New products: the card it joins as another flavour. */
  flavourOf?: string;
  /** The master-base barcode it was tied to (or gets, for a new product). */
  barcode?: string;
  /** Review rows: what leaves the doubt (price far apart, only one name gives the size, kg against litres, words differ). */
  why?: 'price' | 'size' | 'unit' | 'words';
  /** Review rows: the words only one of the two names has. */
  diff?: string[];
}

export interface ImportPlanDto {
  storeId: string;
  rows: number;
  /** Price changed for a product this store already has. */
  updated: ImportLineDto[];
  unchanged: number;
  /** Price changes over 50% — held back unless applySuspicious. */
  suspicious: ImportLineDto[];
  /** New for this store, already in the catalogue from another store: compared on one card. */
  linked: ImportLineDto[];
  /** New products. */
  created: ImportLineDto[];
  /** Not groceries (toys, electronics, stationery, dishes): left out. */
  excluded: ImportLineDto[];
  /** The name doesn't say what it is: left out unless includeUnknown. */
  unknown: ImportLineDto[];
  /** This store's products missing from the file. */
  missing: ImportLineDto[];
  /**
   * New rows that may be a product already in the catalogue (or another row of
   * this file) but the names don't settle it: held back until a person answers
   * (ImportOptionsDto.reviewChoices). productId is empty when the other one is a row of this file.
   */
  review: ImportLineDto[];
  /** Rows not added: the price can't be right, or the name can't be read. */
  held?: ImportLineDto[];
  /** With ImportOptionsDto.part "known": positions of the rows still to be settled. */
  pending?: number[];
  /** Rows without a price, or repeated codes. */
  skipped: number;
  /** The safety check: "block" issues stop writing until ticked (ImportOptionsDto.confirm). */
  safety: Array<{ code: string; level: 'block' | 'warn'; message: string }>;
}

/**
 * A new store's file that was already cleaned and matched by hand: every row
 * says exactly what to do, so nothing is matched or guessed again.
 */
export interface PreparedRowDto {
  /** The store's own product code. */
  code: string;
  /** The store's name for it, untouched. */
  original: string;
  price: number;
  unit: 'dona' | 'kg';
  /** The manufacturer's real barcode (realBarcode), when the store's file has it. */
  barcode?: string;
  /** The app product this row is the same as (only its price is added). */
  sameAs?: string;
  /** New products: the app name (Uzbek Latin) and section. */
  name?: string;
  /** Checked Uzbek Cyrillic and Russian forms of `name`; made from `name` and `original` when absent. */
  nameCyrillic?: string;
  nameRu?: string | null;
  category?: string;
  /** Another flavour of this app product: shown on its card. */
  flavourOf?: string;
  /** New products that are flavours of one another share this key. */
  familyKey?: string;
  /** Card title of the family, this row's flavour, and the flavour of the `flavourOf` product. */
  familyName?: string;
  label?: string | null;
  otherLabel?: string | null;
}

export interface PreparedStoreDto {
  /** Lowercase id, e.g. "rayhon-market". */
  id: string;
  name: string;
  address: string;
  regionId: string;
  workingHoursStart: string;
  workingHoursEnd: string;
  lat: number;
  lng: number;
}

/** The file itself (.json), as the admin page reads it. */
export interface PreparedFileDto {
  kind: 'arzonbor-prepared-store';
  version: 1;
  store: PreparedStoreDto;
  rows: PreparedRowDto[];
}

export interface PreparedResultDto {
  /** Rows of this part whose price was already there (the part was sent twice). */
  already: number;
  linked: number;
  flavours: number;
  created: number;
  /** Rows left out because their price is a placeholder (see isJunkPrice). */
  junk: number;
}

export interface ImportResultDto {
  updated: number;
  linked: number;
  created: number;
  markedMissing: number;
  /** Rows held back for a person to compare (ImportPlanDto.review). */
  heldForReview: number;
  /** Prices that went down with this file ("arzonladi"). */
  cheaper: number;
  /** Prices that went up with this file ("qimmatladi"). */
  pricier: number;
}

// ---- Test-week monitoring (admin "Foydalanuvchilar" page, /admin/monitor/*) ----

export interface MonitorCountRow {
  key: string | null;
  label: string;
  count: number;
  users: number;
}

export interface MonitorStoreRow {
  id: string;
  name: string;
  /** Users for whom this store came out nearest. */
  nearestFirst: number;
  /** Users who had it among their 3 nearest. */
  nearestTop3: number;
  selected: number;
  opened: number;
}

export interface MonitorSearchedProductRow {
  id: string;
  label: string;
  searches: number;
  stores: { id: string; name: string; amount: number }[];
}

export interface MonitorOverviewDto {
  asOf: string;
  days: number;
  totals: {
    users: number;
    newUsers: number;
    active1d: number;
    active7d: number;
    botStarted: number;
    botBlocked: number;
    withPhone: number;
    withLocation: number;
    watches: number;
    watchUsers: number;
  };
  daily: { day: string; newUsers: number; active: number; sessions: number; searches: number }[];
  events: Record<string, { count: number; users: number }>;
  funnel: { opened: number; searched: number; viewed: number; carted: number; picked: number };
  searches: MonitorCountRow[];
  emptySearches: MonitorCountRow[];
  openedProducts: MonitorCountRow[];
  cartProducts: MonitorCountRow[];
  watchedProducts: MonitorCountRow[];
  /** Products people opened from a search, most searched first, with the stores that have them in stock (cheapest first). */
  searchedProducts: MonitorSearchedProductRow[];
  /** Per store: how many of those searched products it has in stock. */
  searchedByStore: { id: string; name: string; have: number; of: number }[];
  stores: MonitorStoreRow[];
  storePoints: { id: string; name: string; lat: number | null; lng: number | null }[];
  userPoints: { lat: number; lng: number; count: number }[];
  platforms: MonitorCountRow[];
  languages: MonitorCountRow[];
  sources: MonitorCountRow[];
  storage: { events: number; bytes: number; dbBytes: number; dbLimitBytes: number };
}

export interface MonitorUserRow {
  id: string;
  name: string;
  username: string | null;
  phone: string | null;
  platform: string | null;
  language: string | null;
  createdAt: string;
  lastSeenAt: string | null;
  sessions: number;
  events: number;
  searches: number;
  watches: number;
  cart: number;
  botStarted: boolean;
  botBlocked: boolean;
  hasLocation: boolean;
  nearestStore: string | null;
  source: string | null;
}

export interface MonitorUserDetailDto {
  id: string;
  name: string;
  username: string | null;
  phone: string | null;
  telegramId: string | null;
  platform: string | null;
  language: string | null;
  source: string | null;
  createdAt: string;
  lastSeenAt: string | null;
  sessions: number;
  botStartedAt: string | null;
  botBlockedAt: string | null;
  location: { lat: number; lng: number; at: string | null } | null;
  nearestStores: { id: string; name: string }[];
  watches: { productId: string; name: string; at: string }[];
  cart: { productId: string; name: string; quantity: number }[];
  events: { id: string; type: string; at: string; text: string | null; num: number | null; product: string | null; store: string | null }[];
  messages: { id: string; direction: 'in' | 'out'; kind: string; text: string; ok: boolean; error: string | null; at: string }[];
}

export interface BroadcastDto {
  id: string;
  text: string;
  buttonText: string | null;
  audience: string;
  total: number;
  sent: number;
  failed: number;
  blocked: number;
  createdAt: string;
  finishedAt: string | null;
  done?: boolean;
  left?: number;
}

export interface InboxMessageDto {
  id: string;
  text: string;
  at: string;
  userId: string | null;
  name: string;
}

// ---- Support bot (admin "Foydalanuvchilar → Yordam", /admin/support/*) ----

export interface SupportStatusDto {
  enabled: boolean;
  username: string | null;
  webhookOk: boolean;
  adminChats: number;
  connectCode: string | null;
  /** GEMINI_API_KEY is set: the AI answers first. */
  ai: boolean;
}

export interface SupportConversationDto {
  telegramId: string;
  userId: string | null;
  name: string;
  username: string | null;
  last: string;
  lastFromUser: boolean;
  at: string;
  unread: number;
}

export interface SupportThreadDto {
  telegramId: string;
  userId: string | null;
  name: string;
  username: string | null;
  messages: { id: string; direction: 'in' | 'out'; text: string; at: string; byAi: boolean; topic: string | null; escalated: boolean }[];
}
