import type { DashboardStatsDto, ProductCategoryId, ProductWithFromPriceDto } from '@arzonbor/shared';

const BASE_URL = import.meta.env.VITE_API_URL ?? 'http://localhost:4000';
const TOKEN_KEY = 'arzonbor_admin_token';

export function getToken(): string | null {
  return localStorage.getItem(TOKEN_KEY);
}

export function setToken(token: string): void {
  localStorage.setItem(TOKEN_KEY, token);
}

export function clearToken(): void {
  localStorage.removeItem(TOKEN_KEY);
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const token = getToken();
  const res = await fetch(`${BASE_URL}${path}`, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...init?.headers,
    },
  });
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.error ?? `Request failed: ${res.status}`);
  }
  if (res.status === 204) return undefined as T;
  return res.json() as Promise<T>;
}

export interface AdminStoreDto {
  id: string;
  name: string;
  brand: string;
  address: string;
  regionId: string;
  regionName: string;
  workingHoursStart: string;
  workingHoursEnd: string;
  phone: string | null;
  status: 'ACTIVE' | 'PENDING';
  lat: number | null;
  lng: number | null;
  priceSource: 'MANUAL' | 'POS';
  posIp: string | null;
}

export interface NameReviewItem {
  id: string;
  name: string;
  nameOriginal: string | null;
  nameLatin: string | null;
  nameCyrillic: string | null;
  nameLanguage: string | null;
  reviewReasons: string;
  imageUrl: string | null;
  category: ProductCategoryId;
}

export interface NameExceptionDto {
  id: string;
  latin: string;
  cyrillic: string;
}

export const api = {
  login: (email: string, password: string) =>
    request<{ token: string }>('/auth/admin', { method: 'POST', body: JSON.stringify({ email, password }) }),
  getDashboard: () => request<DashboardStatsDto>('/stats/dashboard'),
  getStores: () => request<AdminStoreDto[]>('/stores'),
  addStore: (store: {
    name: string;
    brand: string;
    address: string;
    regionId: string;
    workingHoursStart: string;
    workingHoursEnd: string;
    phone?: string | null;
    lat?: number | null;
    lng?: number | null;
  }) => request<AdminStoreDto>('/stores', { method: 'POST', body: JSON.stringify(store) }),
  updateStore: (id: string, patch: Partial<{ lat: number | null; lng: number | null; phone: string | null }>) =>
    request<AdminStoreDto>(`/stores/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  getRegions: () => request<{ id: string; name: string; children: { id: string; name: string }[] }[]>('/regions'),
  getProducts: () => request<ProductWithFromPriceDto[]>('/products'),
  addProduct: (product: { name: string; unit: string; imageUrl?: string; isApproximate?: boolean; category?: ProductCategoryId }) =>
    request<ProductWithFromPriceDto>('/products', { method: 'POST', body: JSON.stringify(product) }),
  updateProductCategory: (id: string, category: ProductCategoryId) =>
    request<ProductWithFromPriceDto>(`/products/${id}`, { method: 'PATCH', body: JSON.stringify({ category }) }),
  updateProductTranslation: (id: string, patch: Partial<{ nameRu: string | null; nameEn: string | null }>) =>
    request<ProductWithFromPriceDto>(`/products/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  backfillProductTranslations: () =>
    request<{ total: number; translated: number; failed: number }>('/products/backfill-translations', { method: 'POST' }),
  getNameReview: (params: { reason?: string; q?: string; skip?: number; take?: number }) => {
    const qs = new URLSearchParams(
      Object.entries(params)
        .filter(([, v]) => v !== undefined && v !== '')
        .map(([k, v]) => [k, String(v)]),
    );
    return request<{ total: number; counts: Record<string, number>; items: NameReviewItem[] }>(`/products/review?${qs}`);
  },
  saveProductNames: (id: string, patch: { nameLatin?: string; nameCyrillic?: string; approve?: boolean }) =>
    request<unknown>(`/products/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  rebuildNames: () => request<{ updated: number }>('/products/rebuild-names', { method: 'POST' }),
  getNameExceptions: () => request<NameExceptionDto[]>('/name-exceptions'),
  addNameException: (latin: string, cyrillic: string) =>
    request<{ updated: number }>('/name-exceptions', { method: 'POST', body: JSON.stringify({ latin, cyrillic }) }),
  deleteNameException: (id: string) => request<{ updated: number }>(`/name-exceptions/${id}`, { method: 'DELETE' }),
  getProductPrices: (productId: string) =>
    request<{ storeId: string; storeName: string; amount: number }[]>(`/products/${productId}/prices`),
  putPriceMatrix: (entries: { productId: string; storeId: string; amount: number }[]) =>
    request<{ updated: number }>('/prices/matrix', { method: 'PUT', body: JSON.stringify({ entries }) }),
};
