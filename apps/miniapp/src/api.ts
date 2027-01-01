import type {
  AuthResponse,
  CartItemDto,
  ProductPriceDto,
  ProductPageDto,
  ProductPriceHistoryDto,
  ProductVariantDto,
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
      ...(init?.body != null ? { 'Content-Type': 'application/json' } : {}),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...init?.headers,
    },
  });
  return readResponse<T>(res);
}

async function readResponse<T>(res: Response): Promise<T> {
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    // status lets callers tell a wrong code (401) from a network problem.
    throw Object.assign(new Error(body.error ?? `Request failed: ${res.status}`), { status: res.status });
  }
  if (res.status === 204) return undefined as T;
  return res.json() as Promise<T>;
}

/**
 * Things every shopper sees the same (products, prices, stores). Sent with no
 * extra headers on purpose: then the browser doesn't first ask the server for
 * permission (one trip saved), and Vercel can answer from a nearby copy.
 */
async function publicGet<T>(path: string): Promise<T> {
  return readResponse<T>(await fetch(`${BASE_URL}${path}`));
}

/** Keeps an answer for a few minutes so screens that need it again don't wait. */
const memo = new Map<string, { at: number; value: Promise<unknown> }>();
function remembered<T>(key: string, ms: number, load: () => Promise<T>): Promise<T> {
  const hit = memo.get(key);
  if (hit && Date.now() - hit.at < ms) return hit.value as Promise<T>;
  const value = load();
  memo.set(key, { at: Date.now(), value });
  value.catch(() => memo.delete(key));
  return value;
}

export interface CategoryPageFilters {
  storeIds?: string[];
  minPrice?: number | null;
  maxPrice?: number | null;
}

export const api = {
  getRegions: () => remembered('regions', 60 * 60_000, () => publicGet<RegionNode[]>('/regions')),
  getStores: () => remembered('stores', 5 * 60_000, () => publicGet<StoreDto[]>('/stores')),
  getFeaturedProducts: () => publicGet<ProductWithFromPriceDto[]>('/products?featured=1'),
  /** Home "Arzonlashganlar": products whose lowest price just went down (an older server answers 400 → empty). */
  getPriceDrops: () => publicGet<ProductWithFromPriceDto[]>('/products?drops=1').catch(() => [] as ProductWithFromPriceDto[]),
  getCategoryProducts: (category: string) =>
    publicGet<ProductWithFromPriceDto[]>(`/products?category=${encodeURIComponent(category)}`),
  /**
   * One page of one or more categories, cheapest in-stock first, filters
   * applied on the server. Copes with an older server that still sends the
   * whole category as a plain list.
   */
  getCategoryPage: async (categories: string[], skip: number, take: number, f: CategoryPageFilters = {}): Promise<ProductPageDto> => {
    const q = new URLSearchParams({ category: categories.join(','), skip: String(skip), take: String(take) });
    if (f.storeIds?.length) q.set('storeIds', f.storeIds.join(','));
    if (f.minPrice != null) q.set('minPrice', String(f.minPrice));
    if (f.maxPrice != null) q.set('maxPrice', String(f.maxPrice));
    const res = await publicGet<ProductPageDto | ProductWithFromPriceDto[]>(`/products?${q}`);
    return Array.isArray(res) ? { items: skip === 0 ? res : [], total: res.length } : res;
  },
  /** Products that could replace this one (not just the same department). */
  getAlternatives: (productId: string) =>
    remembered(`alt:${productId}`, 5 * 60_000, () =>
      publicGet<ProductWithFromPriceDto[]>(`/products/${encodeURIComponent(productId)}/alternatives`),
    ),
  /** Every flavour of the product's family (empty for an ordinary product). */
  getVariants: (productId: string) =>
    remembered(`variants:${productId}`, 60_000, () =>
      publicGet<ProductVariantDto[]>(`/products/${encodeURIComponent(productId)}/variants`),
    ),
  getCategoryCounts: () =>
    remembered('category-counts', 10 * 60_000, () => publicGet<Record<string, number>>('/products/category-counts')),
  /** Fresh data for specific products (e.g. what's in the cart). Deleted ones are simply missing. */
  getProductsByIds: (ids: string[]) =>
    publicGet<ProductWithFromPriceDto[]>(`/products?ids=${ids.map(encodeURIComponent).join(',')}`),
  /** One page of a typed search, best match first; `skip` asks for the next page. */
  searchProducts: (q: string, skip = 0, categories: string[] = []) =>
    publicGet<ProductWithFromPriceDto[]>(
      `/products/search?q=${encodeURIComponent(q)}${skip > 0 ? `&skip=${skip}` : ''}${categories.length ? `&category=${categories.join(',')}` : ''}`,
    ),
  /** Tells the server a shopper looked at this product (feeds the Home "popular" row). Never throws. */
  trackInterest: (productId: string, source: 'search' | 'cart' | 'open') =>
    request<void>(`/products/${encodeURIComponent(productId)}/interest`, { method: 'POST', body: JSON.stringify({ source }) }).catch(() => {}),
  getProductPrices: (productId: string) =>
    remembered(`prices:${productId}`, 60_000, () => publicGet<ProductPriceDto[]>(`/products/${encodeURIComponent(productId)}/prices`)),
  getPriceHistory: (productId: string) =>
    remembered(`history:${productId}`, 60_000, () =>
      publicGet<ProductPriceHistoryDto[]>(`/products/${encodeURIComponent(productId)}/price-history`),
    ),
  getCart: () => request<CartItemDto[]>('/cart'),
  addToCart: (productId: string, quantity = 1) =>
    request<CartItemDto>('/cart', { method: 'POST', body: JSON.stringify({ productId, quantity }) }),
  removeFromCart: (productId: string) => request<void>(`/cart/${productId}`, { method: 'DELETE' }),
  /** Products the shopper asked to hear about when they get cheaper. */
  getWatches: () => request<string[]>('/watches'),
  watchProduct: (productId: string) => request<{ ok: boolean }>(`/watches/${encodeURIComponent(productId)}`, { method: 'PUT' }),
  unwatchProduct: (productId: string) => request<{ ok: boolean }>(`/watches/${encodeURIComponent(productId)}`, { method: 'DELETE' }),
  authTelegram: (initData: string) =>
    request<AuthResponse>('/auth/telegram', { method: 'POST', body: JSON.stringify({ initData }) }),
  shareContact: (initData: string, contact: string | null) =>
    request<AuthResponse>('/auth/phone/contact', { method: 'POST', body: JSON.stringify({ initData, contact }) }),
  me: () => request<AuthResponse['user']>('/auth/me'),
  /** Browser sign-in: a link to the bot, which answers with a 6-digit code. */
  codeStart: () => request<{ nonce: string; link: string }>('/auth/code/start', { method: 'POST', body: '{}' }),
  codeVerify: (nonce: string, code: string) =>
    request<AuthResponse>('/auth/code/verify', { method: 'POST', body: JSON.stringify({ nonce, code }) }),
};
