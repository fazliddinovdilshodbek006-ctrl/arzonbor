import { useEffect, useState } from 'react';
import { ArrowUp, Search as SearchIcon } from 'lucide-react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';

const EXAMPLES = ['Sut', 'Tuxum', "Yog'"];

function formatSum(amount: number): string {
  return amount.toLocaleString('uz-UZ').replace(/,/g, ' ');
}

export function Search() {
  const [query, setQuery] = useState('');
  const [results, setResults] = useState<ProductWithFromPriceDto[]>([]);
  const { addToCart } = useCart();

  useEffect(() => {
    const q = query.trim();
    if (q.length < 3) {
      setResults([]);
      return;
    }
    const timer = setTimeout(() => {
      api.searchProducts(q).then(setResults).catch(() => setResults([]));
    }, 200);
    return () => clearTimeout(timer);
  }, [query]);

  return (
    <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
      <div className="top-header">
        <div className="search-field">
          <SearchIcon size={17} color="var(--color-primary)" />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Masalan: Gurunch"
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 15, flex: 1, color: 'var(--color-ink)' }}
          />
        </div>
      </div>

      {query.trim().length < 3 ? (
        <div style={{ flex: 1, padding: '36px 24px 0', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
          <ArrowUp size={24} color="var(--color-primary)" strokeWidth={2.4} style={{ marginBottom: 16 }} />
          <div className="icon-tile" style={{ width: 96, height: 96, borderRadius: '50%' }}>
            <SearchIcon size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: '18px 0 10px' }}>Arzonroq va yaqinroq toping</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
            Yuqoridagi satrga mahsulot nomini yozishni boshlang — biz uchinchi harfdan boshlab variantlarni taklif
            qilamiz va yaqin atrofdagi do'konlardagi narxlarni solishtiramiz.
          </p>
          <div style={{ fontWeight: 800, fontSize: 14, color: 'var(--color-muted-dark)', marginTop: 16 }}>Masalan:</div>
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', justifyContent: 'center', marginTop: 12 }}>
            {EXAMPLES.map((ex) => (
              <button
                key={ex}
                onClick={() => setQuery(ex)}
                className="pill"
                style={{ background: '#fff', border: 'none', padding: '11px 16px', fontWeight: 800, fontSize: 13, display: 'flex', alignItems: 'center', gap: 6 }}
              >
                <SearchIcon size={13} color="var(--color-primary)" /> {ex}
              </button>
            ))}
          </div>
        </div>
      ) : (
        <div style={{ flex: 1, padding: '12px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {results.length === 0 && (
            <div style={{ textAlign: 'center', color: 'var(--color-muted)', fontSize: 14, marginTop: 24 }}>
              Hech narsa topilmadi
            </div>
          )}
          {results.map((p) => (
            <div key={p.id} className="card" style={{ display: 'flex', gap: 14, alignItems: 'center', padding: 14 }}>
              <div style={{ width: 56, height: 56, borderRadius: 12, background: 'var(--color-border-alt)', flex: 'none' }} />
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 14, fontWeight: 800 }}>{p.name}</div>
                <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>
                  {p.storeCount} ta do'konda
                </div>
                <div style={{ fontSize: 14, fontWeight: 900, marginTop: 4 }}>
                  {p.fromPrice ? `${formatSum(p.fromPrice)} so'm dan` : 'Narx yo‘q'}
                </div>
              </div>
              <button
                onClick={() => addToCart(p)}
                style={{ height: 36, padding: '0 14px', background: 'var(--color-primary)', color: '#fff', border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12 }}
              >
                Savatga
              </button>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
