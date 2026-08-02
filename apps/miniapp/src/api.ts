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
  getProducts: () => request<ProductWithFromPriceDto[]>('/products'),
  searchProducts: (q: string) => request<ProductWithFromPriceDto[]>(`/products/search?q=${encodeURIComponent(q)}`),
  getProductPrices: (productId: string) => request<ProductPriceDto[]>(`/products/${productId}/prices`),
  getCart: () => request<CartItemDto[]>('/cart'),
  addToCart: (productId: string, quantity = 1) =>
    request<CartItemDto>('/cart', { method: 'POST', body: JSON.stringify({ productId, quantity }) }),
  removeFromCart: (productId: string) => request<void>(`/cart/${productId}`, { method: 'DELETE' }),
  authTelegram: (initData: string) =>
    request<AuthResponse>('/auth/telegram', { method: 'POST', body: JSON.stringify({ initData }) }),
  sendPhoneOtp: (phone: string, initData: string | null) =>
    request<{ ok: boolean; delivery: 'telegram' | 'dev' }>('/auth/phone/send-otp', {
      method: 'POST',
      body: JSON.stringify({ phone, initData }),
    }),
  authPhone: (phone: string, otp: string, initData: string | null) =>
    request<AuthResponse>('/auth/phone', { method: 'POST', body: JSON.stringify({ phone, otp, initData }) }),
};
