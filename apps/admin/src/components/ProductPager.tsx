import { useEffect, useState } from 'react';
import { PRODUCT_CATEGORIES } from '@arzonbor/shared';
import { api, type AdminProductRow, type AdminStoreDto } from '../api.js';

export const PAGE_SIZE = 50;

export interface ProductFilters {
  q: string;
  category: string;
  storeId: string;
  missing: boolean;
}

/**
 * Loads products one page at a time with search and filters. The catalogue
 * has tens of thousands of products — loading all of them at once froze the
 * admin and could exceed the server's response size limit.
 */
export function useProductPage(stores: AdminStoreDto[]) {
  const [filters, setFilters] = useState<ProductFilters>({ q: '', category: '', storeId: '', missing: false });
  const [skip, setSkip] = useState(0);
  const [items, setItems] = useState<AdminProductRow[]>([]);
  const [total, setTotal] = useState(0);
  const [missingTranslations, setMissingTranslations] = useState(0);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    let cancelled = false;
    const id = setTimeout(async () => {
      setLoading(true);
      setError('');
      try {
        const r = await api.getProductPage({ ...filters, q: filters.q.trim(), skip, take: PAGE_SIZE });
        if (cancelled) return;
        setItems(r.items);
        setTotal(r.total);
        setMissingTranslations(r.missingTranslations);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : 'Yuklashda xato');
      } finally {
        if (!cancelled) setLoading(false);
      }
    }, 250);
    return () => {
      cancelled = true;
      clearTimeout(id);
    };
  }, [filters, skip, reloadKey]);

  const changeFilters = (patch: Partial<ProductFilters>) => {
    setFilters((f) => ({ ...f, ...patch }));
    setSkip(0);
  };

  return {
    filters,
    changeFilters,
    skip,
    setSkip,
    items,
    setItems,
    total,
    missingTranslations,
    loading,
    error,
    stores,
    reload: () => setReloadKey((k) => k + 1),
  };
}

type Page = ReturnType<typeof useProductPage>;

export function ProductFilterBar({ page, showMissing = false }: { page: Page; showMissing?: boolean }) {
  const { filters, changeFilters, stores } = page;
  return (
    <div className="card" style={{ display: 'flex', gap: 10, flexWrap: 'wrap', alignItems: 'center', padding: 14 }}>
      <input
        className="input"
        style={{ flex: '1 1 240px' }}
        placeholder="Qidirish: sut, yog', шакар…"
        value={filters.q}
        onChange={(e) => changeFilters({ q: e.target.value })}
      />
      <select className="input" style={{ flex: '0 1 200px' }} value={filters.category} onChange={(e) => changeFilters({ category: e.target.value })}>
        <option value="">Barcha bo'limlar</option>
        {PRODUCT_CATEGORIES.map((c) => (
          <option key={c.id} value={c.id}>
            {c.label.uz}
          </option>
        ))}
      </select>
      <select className="input" style={{ flex: '0 1 200px' }} value={filters.storeId} onChange={(e) => changeFilters({ storeId: e.target.value })}>
        <option value="">Barcha do'konlar</option>
        {stores.map((s) => (
          <option key={s.id} value={s.id}>
            {s.name}
          </option>
        ))}
      </select>
      {showMissing && (
        <label style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
          <input type="checkbox" checked={filters.missing} onChange={(e) => changeFilters({ missing: e.target.checked })} />
          Faqat tarjimasizlar
        </label>
      )}
    </div>
  );
}

export function ProductPagerNav({ page }: { page: Page }) {
  const { skip, setSkip, total, loading, items } = page;
  if (total === 0) return null;
  const pages = Math.ceil(total / PAGE_SIZE);
  const current = Math.floor(skip / PAGE_SIZE) + 1;
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, justifyContent: 'center', padding: '10px 0' }}>
      <button className="btn btn-outline" disabled={loading || skip === 0} onClick={() => setSkip(Math.max(0, skip - PAGE_SIZE))}>
        ← Oldingi
      </button>
      <span style={{ fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
        {skip + 1}–{skip + items.length} / {total.toLocaleString('uz-UZ')} · {current}/{pages}-sahifa
      </span>
      <button className="btn btn-outline" disabled={loading || current >= pages} onClick={() => setSkip(skip + PAGE_SIZE)}>
        Keyingi →
      </button>
    </div>
  );
}
