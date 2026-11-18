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
}

export interface ProductWithFromPriceDto extends ProductDto {
  /** Cheapest in-stock price; null when no store has it in stock. */
  fromPrice: number | null;
  currency: string;
  /** Number of stores that have it in stock. */
  storeCount: number;
  inStock: boolean;
  isFeatured: boolean;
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
