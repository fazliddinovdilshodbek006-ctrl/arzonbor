import { useEffect, useState } from 'react';
import { PRODUCT_CATEGORIES, productCategoryLabel, type ProductCategoryId } from '@arzonbor/shared';
import { api, type AdminStoreDto } from '../api.js';
import { ProductFilterBar, ProductPagerNav, useProductPage } from '../components/ProductPager.js';

/**
 * README marks Katalog as "not yet designed as a full screen" — only
 * referenced/stubbed, built here following the same card/table pattern as
 * Do'konlar. It's necessary functionally: Narxlar matritsasi needs products
 * to price, and there was no other way to add one.
 */
function TranslationInput({
  value,
  placeholder,
  onSave,
}: {
  value: string | null;
  placeholder: string;
  onSave: (value: string) => void;
}) {
  const [draft, setDraft] = useState(value ?? '');

  useEffect(() => setDraft(value ?? ''), [value]);

  return (
    <input
      className="input"
      style={{ padding: '4px 8px', fontSize: 12, width: 130 }}
      placeholder={placeholder}
      value={draft}
      onChange={(e) => setDraft(e.target.value)}
      onBlur={() => onSave(draft)}
    />
  );
}

export function Catalog() {
  const [stores, setStores] = useState<AdminStoreDto[]>([]);
  const page = useProductPage(stores);
  const { items: products, setItems: setProducts, total, missingTranslations, loading, error } = page;
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState({ name: '', unit: '', imageUrl: '', isApproximate: false, category: '' as ProductCategoryId | '' });
  const [backfilling, setBackfilling] = useState(false);
  const [backfillResult, setBackfillResult] = useState<{ total: number; translated: number; failed: number } | null>(null);
  const load = page.reload;

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await api.addProduct({ ...form, imageUrl: form.imageUrl || undefined, category: form.category || undefined });
    setShowForm(false);
    setForm({ name: '', unit: '', imageUrl: '', isApproximate: false, category: '' });
    load();
  };

  const handleCategoryChange = async (productId: string, category: ProductCategoryId) => {
    setProducts((prev) => prev.map((p) => (p.id === productId ? { ...p, category } : p)));
    await api.updateProductCategory(productId, category);
  };

  const handleTranslationBlur = async (productId: string, field: 'nameRu' | 'nameEn', value: string) => {
    const trimmed = value.trim() || null;
    const current = products.find((p) => p.id === productId);
    if (!current || current[field] === trimmed) return;
    setProducts((prev) => prev.map((p) => (p.id === productId ? { ...p, [field]: trimmed } : p)));
    await api.updateProductTranslation(productId, { [field]: trimmed });
  };

  const handleBackfill = async () => {
    setBackfilling(true);
    setBackfillResult(null);
    try {
      const result = await api.backfillProductTranslations();
      setBackfillResult(result);
      load();
    } finally {
      setBackfilling(false);
    }
  };

  return (
    <div className="main-content">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>
          Katalog <span style={{ color: 'var(--color-muted)', fontWeight: 700, fontSize: 14 }}>· {total.toLocaleString('uz-UZ')} ta</span>
        </h1>
        <div style={{ display: 'flex', gap: 10 }}>
          {missingTranslations > 0 && (
            <button className="btn btn-secondary" onClick={handleBackfill} disabled={backfilling}>
              {backfilling ? 'Tarjima qilinmoqda…' : `Tarjimalarni to'ldirish (${missingTranslations})`}
            </button>
          )}
          <button className="btn btn-primary" onClick={() => setShowForm((v) => !v)}>
            + Mahsulot qo'shish
          </button>
        </div>
      </div>

      {backfillResult && (
        <div className="card" style={{ padding: 14, fontSize: 13, fontWeight: 700 }}>
          {backfillResult.translated} ta mahsulot tarjima qilindi
          {backfillResult.failed > 0 ? `, ${backfillResult.failed} tasi muvaffaqiyatsiz (keyinroq qayta urinib ko'ring)` : ''}.
        </div>
      )}

      {showForm && (
        <form className="card stack-sm" onSubmit={handleAdd} style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 10 }}>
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
          <label style={{ gridColumn: '1 / -1', display: 'flex', flexDirection: 'column', gap: 4, fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
            Bo'lim
            <select className="input" value={form.category} onChange={(e) => setForm({ ...form, category: e.target.value as ProductCategoryId | '' })}>
              <option value="">Avtomatik aniqlansin (nomiga qarab)</option>
              {PRODUCT_CATEGORIES.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.label.uz}
                </option>
              ))}
            </select>
          </label>
          <button className="btn btn-primary" type="submit" style={{ gridColumn: '1 / -1' }}>
            Saqlash
          </button>
        </form>
      )}

      <ProductFilterBar page={page} showMissing />

      {error && (
        <div className="card" style={{ padding: 14, fontSize: 13, fontWeight: 700, color: '#C0392B' }}>
          Mahsulotlarni yuklab bo'lmadi: {error}
        </div>
      )}

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto', opacity: loading ? 0.6 : 1 }}>
        <table>
          <thead>
            <tr>
              <th>Mahsulot</th>
              <th>Ruscha nomi</th>
              <th>Inglizcha nomi</th>
              <th>O'lchov</th>
              <th>Eng arzon narx</th>
              <th>Do'konlar soni</th>
              <th>Bo'lim</th>
              <th>Turi</th>
            </tr>
          </thead>
          <tbody>
            {products.map((p) => (
              <tr key={p.id}>
                <td>{p.name}</td>
                <td>
                  <TranslationInput
                    value={p.nameRu}
                    placeholder="Tarjima kutilmoqda…"
                    onSave={(value) => handleTranslationBlur(p.id, 'nameRu', value)}
                  />
                </td>
                <td>
                  <TranslationInput
                    value={p.nameEn}
                    placeholder="Tarjima kutilmoqda…"
                    onSave={(value) => handleTranslationBlur(p.id, 'nameEn', value)}
                  />
                </td>
                <td>{p.unit}</td>
                <td>{p.fromPrice ? `${p.fromPrice.toLocaleString('uz-UZ')} so'm` : '—'}</td>
                <td>{p.storeCount}</td>
                <td>
                  <select
                    className="input"
                    style={{ padding: '4px 8px', fontSize: 12 }}
                    value={p.category}
                    onChange={(e) => handleCategoryChange(p.id, e.target.value as ProductCategoryId)}
                  >
                    {PRODUCT_CATEGORIES.map((c) => (
                      <option key={c.id} value={c.id}>
                        {productCategoryLabel(c.id)}
                      </option>
                    ))}
                  </select>
                </td>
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
        {!loading && products.length === 0 && !error && (
          <div style={{ padding: 20, textAlign: 'center', fontSize: 13, color: 'var(--color-muted)' }}>Hech narsa topilmadi.</div>
        )}
        <ProductPagerNav page={page} />
      </div>
    </div>
  );
}
