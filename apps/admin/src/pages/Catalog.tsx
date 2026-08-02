import { useEffect, useState } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';

/**
 * README marks Katalog as "not yet designed as a full screen" — only
 * referenced/stubbed, built here following the same card/table pattern as
 * Do'konlar. It's necessary functionally: Narxlar matritsasi needs products
 * to price, and there was no other way to add one.
 */
export function Catalog() {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState({ name: '', unit: '', imageUrl: '', isApproximate: false });

  const load = () => {
    api.getProducts().then(setProducts).catch(() => setProducts([]));
  };

  useEffect(load, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await api.addProduct({ ...form, imageUrl: form.imageUrl || undefined });
    setShowForm(false);
    setForm({ name: '', unit: '', imageUrl: '', isApproximate: false });
    load();
  };

  return (
    <div className="main-content">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>
          Katalog <span style={{ color: 'var(--color-muted)', fontWeight: 700, fontSize: 14 }}>· {products.length} ta</span>
        </h1>
        <button className="btn btn-primary" onClick={() => setShowForm((v) => !v)}>
          + Mahsulot qo'shish
        </button>
      </div>

      {showForm && (
        <form className="card" onSubmit={handleAdd} style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 10 }}>
          <input className="input" placeholder="Mahsulot nomi" required value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} />
          <input className="input" placeholder="O'lchov (1kg, 1L, ...)" required value={form.unit} onChange={(e) => setForm({ ...form, unit: e.target.value })} />
          <input
            className="input"
            placeholder="Rasm URL (ixtiyoriy)"
            style={{ gridColumn: '1 / -1' }}
            value={form.imageUrl}
            onChange={(e) => setForm({ ...form, imageUrl: e.target.value })}
          />
          <label style={{ gridColumn: '1 / -1', display: 'flex', alignItems: 'center', gap: 8, fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
            <input type="checkbox" checked={form.isApproximate} onChange={(e) => setForm({ ...form, isApproximate: e.target.checked })} />
            Meva/sabzavot kabi — narx/sifat taxminiy (partiyaga qarab farq qiladi)
          </label>
          <button className="btn btn-primary" type="submit" style={{ gridColumn: '1 / -1' }}>
            Saqlash
          </button>
        </form>
      )}

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Mahsulot</th>
              <th>O'lchov</th>
              <th>Eng arzon narx</th>
              <th>Do'konlar soni</th>
              <th>Turi</th>
            </tr>
          </thead>
          <tbody>
            {products.map((p) => (
              <tr key={p.id}>
                <td>{p.name}</td>
                <td>{p.unit}</td>
                <td>{p.fromPrice ? `${p.fromPrice.toLocaleString('uz-UZ')} so'm` : '—'}</td>
                <td>{p.storeCount}</td>
                <td>
                  {p.isApproximate ? (
                    <span style={{ fontSize: 12, fontWeight: 800, color: '#B87A0E' }}>Taxminiy</span>
                  ) : (
                    <span style={{ fontSize: 12, color: 'var(--color-muted)' }}>Aniq</span>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
