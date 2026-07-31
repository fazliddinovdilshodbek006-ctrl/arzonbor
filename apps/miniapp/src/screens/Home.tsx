import { useEffect, useState } from 'react';
import { ChevronDown, MapPin, Pencil, Search as SearchIcon, Store } from 'lucide-react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';

interface HomeProps {
  cityName: string;
  onOpenCityPicker: () => void;
  onGoToSearch: () => void;
}

export function Home({ cityName, onOpenCityPicker, onGoToSearch }: HomeProps) {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const { addToCart } = useCart();
  const { t } = useLanguage();

  useEffect(() => {
    api.getProducts().then(setProducts).catch(() => setProducts([]));
  }, []);

  return (
    <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
      <div className="top-header">
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <button
            onClick={onOpenCityPicker}
            style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 800, fontSize: 15, background: 'none', border: 'none', color: 'var(--color-ink)' }}
          >
            <MapPin size={15} /> {cityName} <ChevronDown size={12} strokeWidth={2.4} />
          </button>
          <button
            style={{ width: 34, height: 34, background: 'var(--color-surface-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}
          >
            <Pencil size={16} />
          </button>
        </div>

        <button className="search-field" style={{ width: '100%', marginTop: 14, textAlign: 'left' }} onClick={onGoToSearch}>
          <SearchIcon size={17} color="var(--color-primary)" />
          <span style={{ fontSize: 14, fontWeight: 800, color: 'var(--color-primary)' }}>{t.home.searchLabelPrefix}</span>
          <span style={{ fontSize: 14, color: 'var(--color-muted)' }}>{t.home.searchLabelValue}</span>
        </button>
      </div>

      <div style={{ flex: 1, padding: '16px 20px 20px', display: 'flex', flexDirection: 'column', gap: 14 }}>
        <div className="card">
          <div style={{ fontSize: 20, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
          <div style={{ fontSize: 17, fontWeight: 800, marginTop: 8 }}>{t.home.tagline}</div>
          <div style={{ fontSize: 13, color: 'var(--color-muted)', marginTop: 2 }}>{t.home.taglineSub}</div>
          <button
            onClick={onGoToSearch}
            style={{ width: '100%', height: 48, marginTop: 14, background: 'var(--color-primary)', color: '#fff', border: 'none', borderRadius: 14, fontWeight: 800, fontSize: 14, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8 }}
          >
            <SearchIcon size={15} /> {t.home.searchByName}
          </button>
        </div>

        <div style={{ fontSize: 16, fontWeight: 900 }}>{t.home.popular}</div>
        <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
          {products.map((p) => (
            <div key={p.id} style={{ width: 140, flex: 'none', background: '#fff', borderRadius: 18, padding: 12 }}>
              <div style={{ width: '100%', height: 96, borderRadius: 12, background: 'var(--color-border-alt)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 11, color: 'var(--color-muted)' }}>
                {t.home.productImage}
              </div>
              <div style={{ fontSize: 13, fontWeight: 800, marginTop: 8, lineHeight: 1.3 }}>{p.name}</div>
              <div style={{ fontSize: 14, fontWeight: 900, marginTop: 6 }}>
                {p.fromPrice ? t.common.fromPrice(formatSum(p.fromPrice)) : t.common.noPrice}
              </div>
              <button
                onClick={() => addToCart(p)}
                style={{ width: '100%', height: 36, marginTop: 8, background: 'var(--color-primary)', color: '#fff', border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12 }}
              >
                {t.common.addToCart}
              </button>
            </div>
          ))}
        </div>

        <div className="card" style={{ display: 'flex', gap: 14, alignItems: 'center', padding: 16, borderRadius: 18 }}>
          <div style={{ width: 64, height: 64, background: 'var(--color-border-alt)', borderRadius: 14, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
            <Store size={26} />
          </div>
          <div>
            <div style={{ fontSize: 14, fontWeight: 900 }}>{t.home.storesCardTitle}</div>
            <div style={{ fontSize: 12, color: 'var(--color-primary)', fontWeight: 800, marginTop: 4 }}>{t.home.allStores}</div>
          </div>
        </div>
      </div>
    </div>
  );
}
