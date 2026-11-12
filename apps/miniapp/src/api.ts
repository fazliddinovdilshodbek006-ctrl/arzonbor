import type {
  AuthResponse,
  CartItemDto,
  ProductPriceDto,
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

// Product and price data need a signed-in user, so data requests wait until
// the Telegram sign-in (AuthContext) has finished — at most a few seconds.
let markAuthReady: () => void = () => {};
const authReady = new Promise<void>((resolve) => {
  markAuthReady = resolve;
});
export { markAuthReady };
const NEEDS_AUTH = /^\/(products|cart)/;

/** Fired so the app can tell the user to slow down or that access is blocked. */
export const ACCESS_EVENT = 'arzonbor:access';

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  if (NEEDS_AUTH.test(path)) {
    await Promise.race([authReady, new Promise((r) => setTimeout(r, 8000))]);
  }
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
    if (res.status === 429 || (res.status === 403 && body.error === 'blocked')) {
      window.dispatchEvent(new CustomEvent(ACCESS_EVENT, { detail: res.status === 429 ? 'rate_limited' : 'blocked' }));
    }
    throw new Error(body.error ?? `Request failed: ${res.status}`);
  }
  if (res.status === 204) return undefined as T;
  return res.json() as Promise<T>;
}

export const api = {
  getRegions: () => request<RegionNode[]>('/regions'),
  getStores: () => request<StoreDto[]>('/stores'),
  getFeaturedProducts: () => request<ProductWithFromPriceDto[]>('/products?featured=1'),
  /** One page (40 products) of a category; ask for the next page while a full page comes back. */
  getCategoryProducts: (category: string, page = 0) =>
    request<ProductWithFromPriceDto[]>(`/products?category=${encodeURIComponent(category)}&page=${page}`),
  getCategoryCounts: () => request<Record<string, number>>('/products/category-counts'),
  /** Fresh data for specific products (e.g. what's in the cart). Deleted ones are simply missing. */
  getProductsByIds: (ids: string[]) =>
    request<ProductWithFromPriceDto[]>(`/products?ids=${ids.map(encodeURIComponent).join(',')}`),
  searchProducts: (q: string) => request<ProductWithFromPriceDto[]>(`/products/search?q=${encodeURIComponent(q)}`),
  getProductPrices: (productId: string) => request<ProductPriceDto[]>(`/products/${productId}/prices`),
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
