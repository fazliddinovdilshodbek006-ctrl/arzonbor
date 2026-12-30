import { useEffect, useRef, useState } from 'react';
import { Upload } from 'lucide-react';
import { isJunkPrice } from '@arzonbor/shared';
import { api, type AdminStoreDto } from '../api.js';
import { ProductFilterBar, ProductPagerNav, useProductPage } from '../components/ProductPager.js';

type MatrixKey = `${string}:${string}`;

function key(productId: string, storeId: string): MatrixKey {
  return `${productId}:${storeId}`;
}

export function PriceMatrix() {
  const [stores, setStores] = useState<AdminStoreDto[]>([]);
  const page = useProductPage(stores);
  const products = page.items;
  const [matrix, setMatrix] = useState<Record<string, number | undefined>>({});
  const [dirty, setDirty] = useState<Set<string>>(new Set());
  const [saving, setSaving] = useState(false);
  const [notice, setNotice] = useState('');
  const fileInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  // Prices come with each page; unsaved edits on other pages are kept.
  useEffect(() => {
    setMatrix((prev) => {
      const next = { ...prev };
      for (const p of products) {
        for (const price of p.prices) {
          const k = key(p.id, price.storeId);
          if (!dirty.has(k)) next[k] = price.amount;
        }
      }
      return next;
    });
  }, [products]);

  const cheapestByProduct: Record<string, number> = {};
  for (const p of products) {
    const values = stores.map((s) => matrix[key(p.id, s.id)]).filter((v): v is number => v !== undefined);
    if (values.length) cheapestByProduct[p.id] = Math.min(...values);
  }

  const handleCellChange = (productId: string, storeId: string, value: string) => {
    const amount = value === '' ? undefined : Number(value);
    setMatrix((prev) => ({ ...prev, [key(productId, storeId)]: amount }));
    setDirty((prev) => new Set(prev).add(key(productId, storeId)));
  };

  const handleSave = async () => {
    setSaving(true);
    const entries = [...dirty]
      .map((k) => {
        const [productId, storeId] = k.split(':');
        const amount = matrix[k];
        return amount === undefined ? null : { productId, storeId, amount };
      })
      .filter((e): e is { productId: string; storeId: string; amount: number } => e !== null);
    if (entries.length) {
      const r = await api.putPriceMatrix(entries);
      setNotice(r.skippedJunk?.length ? `${r.skippedJunk.length} ta narx soxta (999 999 kabi to'qqizlar yoki 100 so'mdan past) bo'lgani uchun saqlanmadi.` : '');
    }
    setDirty(new Set());
    setSaving(false);
  };

  const handleCsvUpload = async (file: File) => {
    const text = await file.text();
    const entries = text
      .split('\n')
      .map((line) => line.trim())
      .filter(Boolean)
      .map((line) => {
        const [productId, storeId, amount] = line.split(',').map((s) => s.trim());
        return { productId, storeId, amount: Number(amount) };
      })
      .filter((e) => e.productId && e.storeId && !Number.isNaN(e.amount));
    if (entries.length === 0) return;
    setNotice('');
    try {
      const r = await api.putPriceMatrix(entries);
      const junk = r.skippedJunk?.length ?? 0;
      setNotice(`${r.updated} ta narx yuklandi.${junk ? ` ${junk} tasi soxta narx (999 999 kabi to'qqizlar yoki 100 so'mdan past) bo'lgani uchun saqlanmadi.` : ''}`);
    } catch (e) {
      setNotice(`Yuklab bo'lmadi: ${e instanceof Error ? e.message : 'xato'} (fayldagi ID'larni tekshiring)`);
      return;
    }
    setMatrix((prev) => {
      const next = { ...prev };
      for (const e of entries) if (!isJunkPrice(e.amount)) next[key(e.productId, e.storeId)] = e.amount;
      return next;
    });
  };

  return (
    <div className="main-content">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>Narxlar matritsasi</h1>
        <div style={{ display: 'flex', gap: 10 }}>
          <input
            ref={fileInputRef}
            type="file"
            accept=".csv"
            hidden
            onChange={(e) => e.target.files?.[0] && handleCsvUpload(e.target.files[0])}
          />
          <button className="btn btn-outline" onClick={() => fileInputRef.current?.click()}>
            <Upload size={14} style={{ marginRight: 6, verticalAlign: -2 }} />
            Excel/CSV yuklash
          </button>
          {dirty.size > 0 && (
            <button className="btn btn-primary" onClick={handleSave} disabled={saving}>
              {saving ? 'Saqlanmoqda…' : `Saqlash (${dirty.size})`}
            </button>
          )}
        </div>
      </div>

      <div style={{ fontSize: 12, color: 'var(--color-muted)' }}>
        CSV format: har bir qatorda <code>productId,storeId,amount</code> — Katalog va Do'konlar jadvalidan ID'larni
        oling.
      </div>

      {notice && (
        <div className="card" style={{ padding: 14, fontSize: 13, fontWeight: 700 }}>
          {notice}
        </div>
      )}

      <ProductFilterBar page={page} />

      {page.error && (
        <div className="card" style={{ padding: 14, fontSize: 13, fontWeight: 700, color: '#C0392B' }}>
          Mahsulotlarni yuklab bo'lmadi: {page.error}
        </div>
      )}

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto', opacity: page.loading ? 0.6 : 1 }}>
        <table>
          <thead>
            <tr>
              <th>Mahsulot</th>
              {stores.map((s) => (
                <th key={s.id}>{s.name}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {products.map((p) => (
              <tr key={p.id}>
                <td>{p.name}</td>
                {stores.map((s) => {
                  const value = matrix[key(p.id, s.id)];
                  const isCheapest = value !== undefined && value === cheapestByProduct[p.id];
                  return (
                    <td key={s.id} style={isCheapest ? { background: 'var(--color-primary-tint)', borderRadius: 10 } : undefined}>
                      <input
                        value={value ?? ''}
                        onChange={(e) => handleCellChange(p.id, s.id, e.target.value)}
                        inputMode="numeric"
                        style={{
                          width: 90,
                          border: 'none',
                          background: 'none',
                          fontWeight: 700,
                          fontSize: 13,
                          color: isCheapest ? '#0F7C55' : 'var(--color-ink)',
                          outline: 'none',
                        }}
                      />
                    </td>
                  );
                })}
              </tr>
            ))}
          </tbody>
        </table>
        <ProductPagerNav page={page} />
      </div>
    </div>
  );
}
