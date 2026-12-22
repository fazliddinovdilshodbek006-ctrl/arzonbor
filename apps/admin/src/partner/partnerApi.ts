const BASE_URL = import.meta.env.VITE_API_URL ?? 'http://localhost:4000';
const TOKEN_KEY = 'arzonbor_partner_token';

export const partnerToken = {
  get: () => {
    try {
      return localStorage.getItem(TOKEN_KEY);
    } catch {
      return null;
    }
  },
  set: (t: string) => localStorage.setItem(TOKEN_KEY, t),
  clear: () => localStorage.removeItem(TOKEN_KEY),
};

export class Unauthorized extends Error {}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const token = partnerToken.get();
  const res = await fetch(`${BASE_URL}${path}`, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...init?.headers,
    },
  });
  if (res.status === 401 && !path.startsWith('/auth/')) {
    partnerToken.clear();
    throw new Unauthorized('Unauthorized');
  }
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.error ?? `Xato: ${res.status}`);
  }
  return res.json() as Promise<T>;
}

export interface PanelPrice {
  storeId: string;
  amount: number;
}
export interface PanelProduct {
  id: string;
  name: string;
  size: string | null;
  imageUrl: string | null;
  prices: PanelPrice[];
}
export type ProblemKind = 'pair' | 'price' | 'unclear';
export interface PartnerNote {
  id: string;
  answer: 'same' | 'different' | 'ok' | 'wrong' | 'comment';
  text: string | null;
  otherId: string | null;
  mergeId: string | null;
  createdAt: string;
}
export interface Problem {
  kind: ProblemKind;
  product: PanelProduct;
  candidate?: PanelProduct;
  ratio?: number;
  why: string;
  note: PartnerNote | null;
}
export interface StoreRow {
  id: string;
  name: string;
  products: number;
  shared: number;
  onlyHere: number;
  priceIndex: number | null;
  cheapestShare: number | null;
  priciestShare: number | null;
}
export interface Overview {
  generatedAt: string;
  stores: StoreRow[];
  overlap: { a: string; b: string; count: number }[];
  categories: { id: string; label: string; perStore: Record<string, { products: number; index: number | null }> }[];
  gapBuckets: { label: string; count: number }[];
  recommendations: { kind: 'pricier' | 'missing'; storeId: string; title: string; detail: string; items: PanelProduct[] }[];
  problemCounts: Record<ProblemKind, { total: number; open: number }>;
  answeredTotal: number;
}

export type CompareStatus = 'cheaper' | 'same' | 'pricier';
export type CompareSort = 'pct_desc' | 'pct_asc' | 'name' | 'price_desc';
export interface CompareSummary {
  storeId: string;
  storeName: string;
  myProducts: number;
  shared: number;
  onlyHere: number;
  counts: Record<CompareStatus, number>;
  competitors: ({ id: string; name: string; updatedAt: string | null; shared: number; cheaperPct: number | null; pricierPct: number | null } & Record<CompareStatus, number>)[];
  categories: { id: string; label: string; count: number }[];
}
export interface CompareItem {
  id: string;
  name: string;
  size: string | null;
  imageUrl: string | null;
  category: string;
  mine: number;
  min: number;
  minStore: string;
  diff: number;
  pct: number;
  status: CompareStatus;
  suspect: boolean;
  others: { storeId: string; amount: number }[];
}
export interface CompareQuery {
  storeId: string;
  vs: string;
  status?: CompareStatus;
  category?: string;
  q?: string;
  sort: CompareSort;
}
export interface CompareItems {
  total: number;
  counts: Record<CompareStatus | 'all', number>;
  items: CompareItem[];
}

const qs = (o: Record<string, string | number | undefined>) =>
  new URLSearchParams(Object.entries(o).filter(([, v]) => v !== undefined && v !== '').map(([k, v]) => [k, String(v)])).toString();

export const partnerApi = {
  compare: (storeId?: string) => request<CompareSummary>(`/partner/compare?${qs({ storeId })}`),
  compareItems: (f: CompareQuery, skip = 0, take = 30) => request<CompareItems>(`/partner/compare/items?${qs({ ...f, skip, take })}`),
  compareAll: (f: CompareQuery) => request<CompareItems>(`/partner/compare/items?${qs({ ...f, all: 1 })}`),
  login: (login: string, password: string) =>
    request<{ token: string; name: string }>('/auth/partner', { method: 'POST', body: JSON.stringify({ login, password }) }),
  me: () => request<{ name: string; stores: { id: string; name: string; address: string }[] }>('/partner/me'),
  overview: () => request<Overview>('/partner/overview'),
  problems: (params: { kind: ProblemKind; show: 'open' | 'done'; storeId?: string; q?: string; skip: number; take: number }) => {
    const qs = new URLSearchParams(
      Object.entries(params)
        .filter(([, v]) => v !== undefined && v !== '')
        .map(([k, v]) => [k, String(v)]),
    );
    return request<{ total: number; items: Problem[] }>(`/partner/problems?${qs}`);
  },
  search: (q: string, notStore?: string) =>
    request<PanelProduct[]>(`/partner/search?${new URLSearchParams({ q, ...(notStore ? { notStore } : {}) })}`),
  answer: (body: { problem: ProblemKind | 'manual'; productId: string; answer: PartnerNote['answer']; otherId?: string; text?: string }) =>
    request<PartnerNote>('/partner/answer', { method: 'POST', body: JSON.stringify(body) }),
  undo: (id: string) => request<{ ok: true }>(`/partner/answer/${id}`, { method: 'DELETE' }),
};
