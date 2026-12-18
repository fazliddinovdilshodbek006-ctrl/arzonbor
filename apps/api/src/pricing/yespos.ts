import type { YesposInfo, YesposProduct } from '@arzonbor/shared';

/**
 * Read-only client for the YesPos marketplace API. Only the read endpoints:
 * their order endpoint writes into the store's till and is left out on purpose.
 * Keys come from env vars named in YESPOS_STORES; they are never logged.
 * Limits (per key): products and branch list 15/min, products/info 10/min.
 */
const BASE = (process.env.YESPOS_BASE_URL ?? 'https://marketplace.yestask.uz/api/v1').replace(/\/$/, '');

async function post<T>(key: string, path: string, headers: Record<string, string> = {}): Promise<T> {
  const res = await fetch(BASE + path, {
    method: 'POST',
    headers: { 'API-Key': key, 'Content-Type': 'application/json', ...headers },
    body: '{}',
    signal: AbortSignal.timeout(25_000),
  });
  const json = (await res.json().catch(() => ({}))) as { code?: number; data?: T; error?: string };
  if (!res.ok || json.error || json.code !== 0) throw new Error(`YesPos ${path}: ${res.status}${json.error ? ` ${json.error}` : ''}`);
  return json.data as T;
}

export interface YesposBranch { id: number; name: string; address?: string }

export const yesposBranches = (key: string) => post<YesposBranch[]>(key, '/branch/list');

export async function yesposProducts(key: string): Promise<YesposProduct[]> {
  const cats = await post<Array<{ id: number; name: string; products?: YesposProduct[] }>>(key, '/marketplace/products');
  return cats.flatMap((c) => c.products ?? []);
}

/** Price and stock of every product at one branch (one call, no paging). */
export const yesposBranchInfo = (key: string, branch: number) =>
  post<YesposInfo[]>(key, '/marketplace/products/info', { Branch: String(branch) });
