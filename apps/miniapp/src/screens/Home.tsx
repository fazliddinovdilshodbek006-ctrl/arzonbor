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
import { PRODUCT_CATEGORIES, productCategoryLabel, type ProductCategoryId, type ProductWithFromPriceDto } from '@arzonbor/shared';
import { localizedProductName } from '../displayName.js';
import { CATEGORY_ICONS } from '../components/categoryIcons.js';
import { api } from '../api.js';
import { QuantityStepper } from '../components/QuantityStepper.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { PriceLabel } from '../components/PriceLabel.js';
import { useProductDetails } from '../state/ProductDetailsContext.js';
import { splitProductName } from '../productName.js';
import { ProductImage } from '../components/ProductImage.js';
import { PhotosFootnote } from '../components/PhotosFootnote.js';
import { BannerCarousel } from '../components/BannerCarousel.js';

interface HomeProps {
  cityId: string;
  cityName: string;
  onOpenCityPicker: () => void;
  onGoToSearch: () => void;
  onOpenCategory: (category: ProductCategoryId) => void;
  onGoToProfile: () => void;
  onOpenStoresList: () => void;
}

export function Home({ cityId, cityName, onOpenCityPicker, onGoToSearch, onOpenCategory, onGoToProfile, onOpenStoresList }: HomeProps) {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [productsLoading, setProductsLoading] = useState(true);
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
          <span style={{ fontSize: 15, color: 'var(--color-muted)' }}>{t.home.searchPrompt}</span>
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

        {/* Shortcuts: one tap from home straight into a department. */}
        <div className="pill-row category-strip">
          {PRODUCT_CATEGORIES.map((c) => {
            const Icon = CATEGORY_ICONS[c.id];
            return (
              <button key={c.id} className="category-chip" onClick={() => onOpenCategory(c.id)}>
                <span className="icon-tile category-chip-icon">
                  <Icon size={22} />
                </span>
                <span className="category-chip-label">{productCategoryLabel(c.id, language)}</span>
              </button>
            );
          })}
        </div>

        <div style={{ fontSize: 16, fontWeight: 900 }}>{t.home.popular}</div>
        <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
          {productsLoading && Array.from({ length: 5 }).map((_, i) => (
            <div key={i} style={{ width: 168, flex: 'none', background: 'var(--color-surface)', borderRadius: 20, padding: 14 }}>
              <div className="skeleton" style={{ width: 140, height: 168, borderRadius: 14 }} />
              <div className="skeleton" style={{ width: '90%', height: 13, borderRadius: 6, marginTop: 12 }} />
              <div className="skeleton" style={{ width: '60%', height: 13, borderRadius: 6, marginTop: 6 }} />
              <div className="skeleton" style={{ width: '70%', height: 18, borderRadius: 6, marginTop: 14 }} />
              <div className="skeleton" style={{ width: '100%', height: 44, borderRadius: 12, marginTop: 12 }} />
            </div>
          ))}
          {!productsLoading && products.map((p) => (
            <ProductCard key={p.id} product={p} />
          ))}
        </div>
        {!productsLoading && products.length > 0 && <PhotosFootnote style={{ marginTop: -6 }} />}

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

/**
 * Carousel card. The name area stretches, so the price and the button line up
 * across the whole row whether a name takes one line or three.
 */
function ProductCard({ product }: { product: ProductWithFromPriceDto }) {
  const { language } = useLanguage();
  const { openProduct } = useProductDetails();
  const fullName = localizedProductName(product, language);
  const { title, size, details } = splitProductName(fullName);

  return (
    <div className="product-card">
      <ProductImage src={product.imageUrl} alt={fullName} isApproximate={product.isApproximate} category={product.category} width={140} height={150} radius={14} onClick={() => openProduct(product)} />
      <div style={{ flex: 1 }} onClick={() => openProduct(product)}>
        <div className="product-card-title">
          {title}
          {size && <span className="product-size"> {size}</span>}
        </div>
        {details && <div className="product-card-details">{details}</div>}
      </div>
      <div style={{ marginTop: 10 }}>
        <PriceLabel product={product} size={18} />
      </div>
      <div style={{ marginTop: 10 }}>
        <QuantityStepper product={product} block />
      </div>
    </div>
  );
}
