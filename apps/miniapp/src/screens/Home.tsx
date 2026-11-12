import { useEffect, useState } from 'react';
import {
  ChevronDown,
  ChevronRight,
  CircleUserRound,
  MapPin,
  Search as SearchIcon,
  ShieldCheck,
  ShoppingBasket,
  Sparkles,
  Store,
  Scale,
} from 'lucide-react';
import { localizedProductName, type ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useCartFly } from '../state/CartFlyContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from '../components/ProductImage.js';
import { BannerCarousel } from '../components/BannerCarousel.js';

interface HomeProps {
  cityId: string;
  cityName: string;
  onOpenCityPicker: () => void;
  onGoToSearch: () => void;
  onGoToProfile: () => void;
  onOpenStoresList: () => void;
}

export function Home({ cityId, cityName, onOpenCityPicker, onGoToSearch, onGoToProfile, onOpenStoresList }: HomeProps) {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [productsLoading, setProductsLoading] = useState(true);
  const { addToCart } = useCart();
  const { flyToCart } = useCartFly();
  const { t, language } = useLanguage();

  useEffect(() => {
    api.getFeaturedProducts()
      .then(setProducts)
      .catch(() => setProducts([]))
      .finally(() => setProductsLoading(false));
  }, []);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="top-header">
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <button
            onClick={onOpenCityPicker}
            style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 800, fontSize: 15, background: 'none', border: 'none', color: 'var(--color-ink)' }}
          >
            <MapPin size={15} /> {cityName} <ChevronDown size={12} strokeWidth={2.4} />
          </button>
          <button
            onClick={onGoToProfile}
            aria-label={t.tabs.profile}
            style={{ width: 34, height: 34, background: 'var(--color-surface-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}
          >
            <CircleUserRound size={18} />
          </button>
        </div>

        <button className="search-field" style={{ width: '100%', marginTop: 14, textAlign: 'left' }} onClick={onGoToSearch}>
          <SearchIcon size={17} color="var(--color-primary)" />
          <span style={{ fontSize: 14, fontWeight: 800, color: 'var(--color-primary)' }}>{t.home.searchLabelPrefix}</span>
          <span style={{ fontSize: 14, color: 'var(--color-muted)' }}>{t.home.searchLabelValue}</span>
        </button>
      </div>

      <div style={{ flex: 1, padding: '16px 20px 20px', display: 'flex', flexDirection: 'column', gap: 14 }}>
        <BannerCarousel
          slides={[...t.home.bannersPrimary, ...t.home.bannersSecondary].map((b, i) => ({
            ...b,
            gradient: [
              'linear-gradient(135deg, #2F6B4F, #245740)',
              'linear-gradient(135deg, #F5B93C, #D6952A)',
              'linear-gradient(135deg, #4E9B76, #2F6B4F)',
              'linear-gradient(135deg, #E8933A, #C9701F)',
              'linear-gradient(135deg, #245740, #16332A)',
              'linear-gradient(135deg, #2B2D30, #17181A)',
            ][i % 6],
            Icon: [SearchIcon, ShoppingBasket, ShieldCheck, Scale, MapPin, Sparkles][i % 6],
          }))}
        />

        <div style={{ fontSize: 16, fontWeight: 900 }}>{t.home.popular}</div>
        <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
          {productsLoading && Array.from({ length: 5 }).map((_, i) => (
            <div key={i} style={{ width: 168, flex: 'none', background: 'var(--color-surface)', borderRadius: 20, padding: 14 }}>
              <div className="skeleton" style={{ width: 140, height: 168, borderRadius: 14 }} />
              <div className="skeleton" style={{ width: '90%', height: 13, borderRadius: 6, marginTop: 12 }} />
              <div className="skeleton" style={{ width: '60%', height: 13, borderRadius: 6, marginTop: 6 }} />
              <div className="skeleton" style={{ width: '100%', height: 40, borderRadius: 12, marginTop: 12 }} />
            </div>
          ))}
          {!productsLoading && products.map((p) => (
            <div key={p.id} style={{ width: 168, flex: 'none', display: 'flex', flexDirection: 'column', background: 'var(--color-surface)', borderRadius: 20, padding: 14 }}>
              <div style={{ flex: 1 }}>
                <ProductImage src={p.imageUrl} alt={localizedProductName(p, language)} isApproximate={p.isApproximate} width={140} height={168} radius={14} />
                <div style={{ fontSize: 14, fontWeight: 800, marginTop: 12, lineHeight: 1.3, minHeight: 36 }}>{localizedProductName(p, language)}</div>
                <div style={{ fontSize: 15, fontWeight: 900, marginTop: 8, color: p.inStock && p.fromPrice ? 'var(--color-primary)' : 'var(--color-muted)' }}>
                  {!p.inStock ? t.common.outOfStock : !p.fromPrice ? t.common.noPrice : p.unit === 'kg' ? t.common.perKg(formatSum(p.fromPrice)) : t.common.fromPrice(formatSum(p.fromPrice))}
                </div>
              </div>
              <button
                disabled={!p.inStock}
                onClick={(e) => {
                  addToCart(p);
                  flyToCart(e.currentTarget, p.imageUrl);
                }}
                style={{ width: '100%', height: 40, marginTop: 12, background: p.inStock ? 'var(--color-primary)' : 'var(--color-surface-alt)', color: p.inStock ? 'var(--color-on-primary)' : 'var(--color-muted)', border: 'none', borderRadius: 12, fontWeight: 800, fontSize: 13 }}
              >
                {t.common.addToCart}
              </button>
            </div>
          ))}
        </div>

        <button
          onClick={onOpenStoresList}
          className="card"
          style={{ display: 'flex', gap: 12, alignItems: 'center', padding: '14px 16px', borderRadius: 18, width: '100%', border: '1.5px solid var(--color-border)', textAlign: 'left' }}
        >
          <div style={{ width: 44, height: 44, background: 'var(--color-primary-tint)', borderRadius: 12, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
            <Store size={20} />
          </div>
          <div style={{ flex: 1, fontSize: 15, fontWeight: 900 }}>{t.home.storesCardTitle}</div>
          <ChevronRight size={16} color="var(--color-muted)" />
        </button>
      </div>
    </div>
  );
}
