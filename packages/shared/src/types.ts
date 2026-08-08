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
  status: StoreStatus;
  lat: number | null;
  lng: number | null;
  priceSource: PriceSourceKind;
  posIp: string | null;
}

export interface ProductDto {
  id: string;
  name: string;
  unit: string;
  imageUrl: string | null;
  isApproximate: boolean;
  category: ProductCategoryId;
}

export interface ProductPriceDto {
  storeId: string;
  storeName: string;
  amount: number;
  currency: string;
  updatedAt: string;
}

export interface ProductWithFromPriceDto extends ProductDto {
  fromPrice: number | null;
  currency: string;
  storeCount: number;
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
