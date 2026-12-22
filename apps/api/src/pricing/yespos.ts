import type { YesposInfo, YesposProduct } from '@arzonbor/shared';

/**
 * Read-only client for the YesPos marketplace API. Only the read endpoints:
 * their order endpoint writes into the store's till and is left out on purpose.
 * Keys come from env vars named in YESPOS_STORES; they are never logged.
 * Limits (per key): products and branch list 15/min, products/info 10/min.
 */
const BASE = (process.env.YESPOS_BASE_URL ?? 'https://marketplace.yestask.uz/api/v1').replace(/\/$/, '');

async function post<T>(key: string, path: string, headers: Record<string, string> = {}): Promise<T> {
  const t0 = Date.now();
  const res = await fetch(BASE + path, {
    method: 'POST',
    headers: { 'API-Key': key, 'Content-Type': 'application/json', ...headers },
    body: '{}',
    signal: AbortSignal.timeout(40_000),
  }).catch((e: Error) => {
    throw new Error(`YesPos ${path}: ${e.name === 'TimeoutError' ? 'javob kelmadi' : e.message} (${Math.round((Date.now() - t0) / 1000)}s)`);
  });
  const json = (await res.json().catch(() => ({}))) as { code?: number; data?: T; error?: string };
  if (!res.ok || json.error || json.code !== 0) throw new Error(`YesPos ${path}: ${res.status}${json.error ? ` ${json.error}` : ''}`);
  return json.data as T;
}

export interface YesposBranch { id: number; name: string; address?: string }

export const yesposBranches = (key: string) => post<YesposBranch[]>(key, '/branch/list');

export async function yesposProducts(key: string, branch?: number): Promise<YesposProduct[]> {
  const cats = await post<Array<{ id: number; name: string; products?: YesposProduct[] }>>(key, '/marketplace/products', branch ? { Branch: String(branch) } : {});
  return cats.flatMap((c) => c.products ?? []);
}

/** Price and stock of every product at one branch (one call, no paging). */
export const yesposBranchInfo = (key: string, branch: number) =>
  post<YesposInfo[]>(key, '/marketplace/products/info', { Branch: String(branch) });

/** Connection test for diagnosing a key/host problem: shows which step stalls and how long it takes. */
export async function yesposPing(key: string, deep = false, branch = 1) {
  const step = async (name: string, run: () => Promise<unknown>) => {
    const t0 = Date.now();
    try {
      const r = await run();
      return { name, ok: true, ms: Date.now() - t0, info: r };
    } catch (e) {
      return { name, ok: false, ms: Date.now() - t0, error: (e as Error).message };
    }
  };
  const host = await step('host', async () => (await fetch(BASE, { signal: AbortSignal.timeout(8_000) })).status);
  const branches = await step('branch/list', async () => (await yesposBranches(key)).map((b) => ({ id: b.id, name: b.name })));
  if (!deep) return { base: BASE, steps: [host, branches] };
  const products = await step('marketplace/products', async () => {
    const list = await yesposProducts(key, branch);
    return { count: list.length, sample: list.slice(0, 2) };
  });
  const info = await step('products/info', async () => {
    const list = await yesposBranchInfo(key, branch);
    return { count: list.length, sample: list.slice(0, 2) };
  });
  return { base: BASE, steps: [host, branches, products, info] };
}
