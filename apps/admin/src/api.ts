import type { SupportConversationDto, SupportStatusDto, SupportThreadDto, BroadcastDto, InboxMessageDto, MonitorOverviewDto, MonitorUserDetailDto, MonitorUserRow, BrandEntry, DashboardStatsDto, ImportOptionsDto, ImportPlanDto, ImportResultDto, ImportRowDto, GlossaryEntry, PreparedResultDto, PreparedRowDto, PreparedStoreDto, ProductCategoryId, ProductWithFromPriceDto, SavedMapping } from '@arzonbor/shared';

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

export interface AdminProductRow extends ProductWithFromPriceDto {
  prices: { storeId: string; amount: number; inStock: boolean }[];
}

export interface AdminProductPage {
  total: number;
  missingTranslations: number;
  items: AdminProductRow[];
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
  /** JSON: the column headers chosen for this store's file. */
  importColumns?: string | null;
}

export interface MergeDto {
  id: string;
  fromName: string;
  intoName: string;
  intoId: string;
  reason: 'equal' | 'description' | 'detail' | 'partner' | 'instore';
  createdAt: string;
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
  nameRu: string | null;
  brand: string | null;
  translationIssues: string;
}

export interface GlossaryTermDto {
  id: string;
  ru: string;
  uz: string;
  gender: string | null;
  isAdj: boolean;
  gen: string | null;
  ins: string | null;
  uzAlt: string;
  status: string;
}

export interface BrandDto {
  id: string;
  latin: string;
  cyrillic: string;
  aliases: string;
  status: string;
}

export interface MissingWordDto {
  word: string;
  reason: 'missing_ru' | 'missing_uz' | 'ambiguous' | 'no_case_form';
  count: number;
  examples: string[];
}

export interface AiSuggestionDto {
  word: string;
  ru: string;
  uz: string;
  isAdjective: boolean;
  gender: 'm' | 'f' | 'n' | 'p' | null;
  isBrandOrName: boolean;
}

export type TermInput = { ru: string; uz: string; gender?: string | null; isAdj?: boolean; gen?: string | null; ins?: string | null; uzAlt?: string; status?: string };

export interface NameExceptionDto {
  id: string;
  latin: string;
  cyrillic: string;
}

export interface PartnerAccountDto {
  id: string;
  login: string;
  name: string;
  storeIds: string[];
  createdAt: string;
}

export const api = {
  getPartners: () => request<PartnerAccountDto[]>('/admin/partners'),
  createPartner: (b: { login: string; name: string; password: string; storeIds: string[] }) =>
    request<PartnerAccountDto>('/admin/partners', { method: 'POST', body: JSON.stringify(b) }),
  updatePartner: (id: string, b: { name?: string; password?: string; storeIds?: string[] }) =>
    request<PartnerAccountDto>(`/admin/partners/${id}`, { method: 'PUT', body: JSON.stringify(b) }),
  importPreview: (storeId: string, rows: ImportRowDto[], options: ImportOptionsDto) =>
    request<ImportPlanDto>('/import/preview', { method: 'POST', body: JSON.stringify({ storeId, rows, options }) }),
  importApply: (storeId: string, rows: ImportRowDto[], options: ImportOptionsDto, columns?: SavedMapping) =>
    request<ImportResultDto>('/import/apply', { method: 'POST', body: JSON.stringify({ storeId, rows, options, columns }) }),
  uploadPrepared: (store: PreparedStoreDto, rows: PreparedRowDto[]) =>
    request<PreparedResultDto>('/import/prepared', { method: 'POST', body: JSON.stringify({ store, rows }) }),
  findDuplicates: () => request<{ pairs: Array<{ reason: string; from: { name: string }; into: { name: string } }> }>('/import/merge-duplicates', { method: 'POST', body: '{}' }),
  mergeDuplicates: () => request<{ merged: number }>('/import/merge-duplicates', { method: 'POST', body: JSON.stringify({ apply: true }) }),
  getMerges: () => request<MergeDto[]>('/import/merges'),
  undoMerge: (id: string) => request<{ ok: true }>(`/import/merges/${id}/undo`, { method: 'POST', body: '{}' }),
  login: (email: string, password: string) =>
    request<{ token: string }>('/auth/admin', { method: 'POST', body: JSON.stringify({ email, password }) }),
  getDashboard: () => request<DashboardStatsDto>('/stats/dashboard'),
  // Test-week monitoring ("Foydalanuvchilar")
  getMonitorOverview: (days: number) => request<MonitorOverviewDto>(`/admin/monitor/overview?days=${days}`),
  getMonitorUsers: (p: { q?: string; sort?: string; filter?: string; skip?: number }) =>
    request<{ total: number; users: MonitorUserRow[] }>(
      `/admin/monitor/users?${new URLSearchParams(Object.entries(p).filter(([, v]) => v != null && v !== '').map(([k, v]) => [k, String(v)])).toString()}`,
    ),
  getMonitorUser: (id: string) => request<MonitorUserDetailDto>(`/admin/monitor/users/${encodeURIComponent(id)}`),
  getInbox: () => request<InboxMessageDto[]>('/admin/monitor/inbox'),
  sendDirect: (b: { userId: string; text: string; withButton: boolean; buttonText?: string }) =>
    request<{ ok: boolean }>('/admin/messages/direct', { method: 'POST', body: JSON.stringify(b) }),
  getBroadcasts: () => request<BroadcastDto[]>('/admin/broadcasts'),
  countAudience: (audience: string) => request<{ count: number }>(`/admin/broadcasts/count?audience=${audience}`),
  createBroadcast: (b: { text: string; withButton: boolean; buttonText?: string; audience: string }) =>
    request<BroadcastDto>('/admin/broadcasts', { method: 'POST', body: JSON.stringify(b) }),
  getSupportStatus: () => request<SupportStatusDto>('/admin/support/status'),
  getSupportConversations: () => request<SupportConversationDto[]>('/admin/support/conversations'),
  getSupportThread: (telegramId: string) => request<SupportThreadDto>(`/admin/support/conversations/${encodeURIComponent(telegramId)}`),
  sendSupportReply: (telegramId: string, text: string) =>
    request<{ ok: boolean }>('/admin/support/reply', { method: 'POST', body: JSON.stringify({ telegramId, text }) }),
  sendBroadcastPart: (id: string) => request<BroadcastDto>(`/admin/broadcasts/${id}/send`, { method: 'POST', body: '{}' }),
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
  updateStore: (id: string, patch: Partial<{ lat: number | null; lng: number | null; phone: string | null; workingHoursStart: string; workingHoursEnd: string }>) =>
    request<AdminStoreDto>(`/stores/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  getRegions: () => request<{ id: string; name: string; children: { id: string; name: string }[] }[]>('/regions'),
  getProductPage: (params: { q?: string; category?: string; storeId?: string; missing?: boolean; skip?: number; take?: number }) => {
    const qs = new URLSearchParams(
      Object.entries(params)
        .filter(([, v]) => v !== undefined && v !== '' && v !== false)
        .map(([k, v]) => [k, v === true ? '1' : String(v)]),
    );
    return request<AdminProductPage>(`/products/admin-list?${qs}`);
  },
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
  saveProductNames: (id: string, patch: { nameLatin?: string; nameCyrillic?: string; nameRu?: string | null; approve?: boolean }) =>
    request<unknown>(`/products/${id}`, { method: 'PATCH', body: JSON.stringify(patch) }),
  rebuildNames: () => request<{ updated: number }>('/products/rebuild-names', { method: 'POST' }),
  getNameExceptions: () => request<NameExceptionDto[]>('/name-exceptions'),
  addNameException: (latin: string, cyrillic: string) =>
    request<{ updated: number }>('/name-exceptions', { method: 'POST', body: JSON.stringify({ latin, cyrillic }) }),
  deleteNameException: (id: string) => request<{ updated: number }>(`/name-exceptions/${id}`, { method: 'DELETE' }),
  getTerms: () => request<{ builtin: GlossaryEntry[]; owner: GlossaryTermDto[] }>('/dictionary/terms'),
  saveTerm: (term: TermInput) => request<{ updated: number }>('/dictionary/terms', { method: 'POST', body: JSON.stringify(term) }),
  deleteTerm: (id: string) => request<{ updated: number }>(`/dictionary/terms/${id}`, { method: 'DELETE' }),
  getMissingWords: () => request<MissingWordDto[]>('/dictionary/missing'),
  aiSuggest: (words: Array<{ word: string; reason: string; example?: string }>) =>
    request<AiSuggestionDto[]>('/dictionary/ai-suggest', { method: 'POST', body: JSON.stringify({ words }) }),
  getBrands: () => request<{ builtin: BrandEntry[]; owner: BrandDto[] }>('/dictionary/brands'),
  getBrandCandidates: () => request<Array<{ name: string; count: number; examples: string[] }>>('/dictionary/brand-candidates'),
  saveBrand: (brand: { latin: string; cyrillic: string; aliases?: string; status?: string }) =>
    request<{ updated: number }>('/dictionary/brands', { method: 'POST', body: JSON.stringify(brand) }),
  deleteBrand: (id: string) => request<{ updated: number }>(`/dictionary/brands/${id}`, { method: 'DELETE' }),
  getProductPrices: (productId: string) =>
    request<{ storeId: string; storeName: string; amount: number }[]>(`/products/${productId}/prices`),
  putPriceMatrix: (entries: { productId: string; storeId: string; amount: number }[]) =>
    request<{ updated: number; skippedJunk?: Array<{ productId: string; storeId: string; amount: number; reason: string | null }> }>('/prices/matrix', { method: 'PUT', body: JSON.stringify({ entries }) }),
};
