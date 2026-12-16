import type {
  AuthResponse,
  CartItemDto,
  ProductPriceDto,
  ProductPriceHistoryDto,
  ProductWithFromPriceDto,
  RegionNode,
  StoreDto,
} from '@arzonbor/shared';

const BASE_URL = import.meta.env.VITE_API_URL ?? 'http://localhost:4000';
const TOKEN_KEY = 'arzonbor_token';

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

export const api = {
  getRegions: () => request<RegionNode[]>('/regions'),
  getStores: () => request<StoreDto[]>('/stores'),
  getFeaturedProducts: () => request<ProductWithFromPriceDto[]>('/products?featured=1'),
  getCategoryProducts: (category: string) =>
    request<ProductWithFromPriceDto[]>(`/products?category=${encodeURIComponent(category)}`),
  /** Products that could replace this one (not just the same department). */
  getAlternatives: (productId: string) =>
    request<ProductWithFromPriceDto[]>(`/products/${encodeURIComponent(productId)}/alternatives`),
  getCategoryCounts: () => request<Record<string, number>>('/products/category-counts'),
  /** Fresh data for specific products (e.g. what's in the cart). Deleted ones are simply missing. */
  getProductsByIds: (ids: string[]) =>
    request<ProductWithFromPriceDto[]>(`/products?ids=${ids.map(encodeURIComponent).join(',')}`),
  searchProducts: (q: string) => request<ProductWithFromPriceDto[]>(`/products/search?q=${encodeURIComponent(q)}`),
  /** Tells the server a shopper looked at this product (feeds the Home "popular" row). Never throws. */
  trackInterest: (productId: string, source: 'search' | 'cart' | 'open') =>
    request<void>(`/products/${encodeURIComponent(productId)}/interest`, { method: 'POST', body: JSON.stringify({ source }) }).catch(() => {}),
  getProductPrices: (productId: string) => request<ProductPriceDto[]>(`/products/${productId}/prices`),
  getPriceHistory: (productId: string) => request<ProductPriceHistoryDto[]>(`/products/${productId}/price-history`),
  getCart: () => request<CartItemDto[]>('/cart'),
  addToCart: (productId: string, quantity = 1) =>
    request<CartItemDto>('/cart', { method: 'POST', body: JSON.stringify({ productId, quantity }) }),
  removeFromCart: (productId: string) => request<void>(`/cart/${productId}`, { method: 'DELETE' }),
  authTelegram: (initData: string) =>
    request<AuthResponse>('/auth/telegram', { method: 'POST', body: JSON.stringify({ initData }) }),
  shareContact: (initData: string, contact: string | null) =>
    request<AuthResponse>('/auth/phone/contact', { method: 'POST', body: JSON.stringify({ initData, contact }) }),
  me: () => request<AuthResponse['user']>('/auth/me'),
};
