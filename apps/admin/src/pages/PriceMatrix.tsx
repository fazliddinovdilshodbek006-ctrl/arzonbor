import { useEffect, useRef, useState } from 'react';
import { Upload } from 'lucide-react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { api, type AdminStoreDto } from '../api.js';

type MatrixKey = `${string}:${string}`;

function key(productId: string, storeId: string): MatrixKey {
  return `${productId}:${storeId}`;
}

export function PriceMatrix() {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [stores, setStores] = useState<AdminStoreDto[]>([]);
  const [matrix, setMatrix] = useState<Record<string, number | undefined>>({});
  const [dirty, setDirty] = useState<Set<string>>(new Set());
  const [saving, setSaving] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    Promise.all([api.getProducts(), api.getStores()]).then(async ([productList, storeList]) => {
      setProducts(productList);
      setStores(storeList);
      const entries = await Promise.all(
        productList.map(async (p) => [p.id, await api.getProductPrices(p.id)] as const),
      );
      const next: Record<string, number | undefined> = {};
      for (const [productId, prices] of entries) {
        for (const price of prices) next[key(productId, price.storeId)] = price.amount;
      }
      setMatrix(next);
    });
  }, []);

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
    if (entries.length) await api.putPriceMatrix(entries);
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
      .filter((e) => e.productId && e.storeId && !Number.isNaN(e.amount) && products.some((p) => p.id === e.productId));
    if (entries.length === 0) return;
    await api.putPriceMatrix(entries);
    setMatrix((prev) => {
      const next = { ...prev };
      for (const e of entries) next[key(e.productId, e.storeId)] = e.amount;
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

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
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
      </div>
    </div>
  );
}
