import { useEffect, useState } from 'react';
import {
  ChevronRight,
  CircleUserRound,
  MapPin,
  Search as SearchIcon,
  ShoppingBasket,
  Store,
  Scale,
  Gift,
} from 'lucide-react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { localizedProductName } from '../displayName.js';
import { api } from '../api.js';
import { QuantityStepper } from '../components/QuantityStepper.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { PriceLabel } from '../components/PriceLabel.js';
import { PriceChangeCorner } from '../components/PriceChangeCorner.js';
import { useProductDetails } from '../state/ProductDetailsContext.js';
import { splitProductName } from '../productName.js';
import { ProductImage } from '../components/ProductImage.js';
import { PhotosFootnote } from '../components/PhotosFootnote.js';
import { BannerCarousel } from '../components/BannerCarousel.js';
import { NewYearDecor } from '../components/NewYearDecor.js';
import { isNewYearLook } from '../seasonal.js';

interface HomeProps {
  cityId: string;
  cityName: string;
  onGoToSearch: () => void;
  onGoToProfile: () => void;
  onOpenStoresList: () => void;
}

export function Home({ cityName, onGoToSearch, onGoToProfile, onOpenStoresList }: HomeProps) {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [productsLoading, setProductsLoading] = useState(true);
  const [drops, setDrops] = useState<ProductWithFromPriceDto[]>([]);
  const [loadFailed, setLoadFailed] = useState(false);
  const [retryTick, setRetryTick] = useState(0);
  const { t } = useLanguage();
  const newYear = isNewYearLook();

  useEffect(() => {
    setProductsLoading(true);
    setLoadFailed(false);
    api.getFeaturedProducts()
      .then(setProducts)
      .catch(() => {
        setProducts([]);
        setLoadFailed(true);
      })
      .finally(() => setProductsLoading(false));
    api.getPriceDrops().then((list) => setDrops(list.filter((p) => p.inStock))).catch(() => setDrops([]));
  }, [retryTick]);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className={`top-header${newYear ? ' ny-on' : ''}`}>
        {newYear && <NewYearDecor />}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          {/* Only Namangan city has stores for now, so there is nothing to pick here (the old picker offered districts with no stores). */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 800, fontSize: 15, color: 'var(--color-ink)' }}>
            <MapPin size={15} /> {cityName}
          </div>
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
        {/* Three banners, each a shortcut to what it talks about (six text-only ones were just noise). */}
        <BannerCarousel
          snowy={newYear}
          slides={[
            // Holiday slide first while the New Year look is on (seasonal.ts).
            ...(newYear ? [{ ...t.home.newYearBanner, gradient: 'linear-gradient(135deg, #B23A3A, #7E2A2A)', Icon: Gift, onClick: onGoToSearch }] : []),
            { ...t.home.bannersPrimary[0], gradient: 'linear-gradient(135deg, #2F6B4F, #245740)', Icon: SearchIcon, onClick: onGoToSearch },
            { ...t.home.bannersPrimary[1], gradient: 'linear-gradient(135deg, #F5B93C, #D6952A)', Icon: ShoppingBasket, onClick: onGoToSearch },
            { ...t.home.bannersSecondary[0], gradient: 'linear-gradient(135deg, #4E9B76, #2F6B4F)', Icon: Scale, onClick: onOpenStoresList },
          ]}
        />

        {drops.length > 0 && (
          <>
            <div style={{ fontSize: 16, fontWeight: 900 }}>{t.home.priceDrops}</div>
            <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
              {drops.map((p) => (
                <ProductCard key={p.id} product={p} />
              ))}
            </div>
          </>
        )}

        {/* No heading over an empty row when the list couldn't load. */}
        {(productsLoading || products.length > 0) && <div style={{ fontSize: 16, fontWeight: 900 }}>{t.home.popular}</div>}
        <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
          {productsLoading && Array.from({ length: 5 }).map((_, i) => (
            <div key={i} style={{ width: 168, flex: 'none', background: 'var(--color-surface)', borderRadius: 20, padding: 14 }}>
              <div className="skeleton" style={{ width: 140, height: 168, borderRadius: 16 }} />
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
        {/* With no connection Home was just empty rows; say so and offer to try again. */}
        {!productsLoading && loadFailed && (
          <div className="card" style={{ padding: 16, borderRadius: 20, textAlign: 'center' }}>
            <div style={{ fontSize: 15, fontWeight: 900 }}>{t.search.loadError}</div>
            <button
              className="btn btn-primary"
              style={{ marginTop: 12 }}
              onClick={() => setRetryTick((n) => n + 1)}
            >
              {t.search.retry}
            </button>
          </div>
        )}

        <button
          onClick={onOpenStoresList}
          className="card"
          style={{ display: 'flex', gap: 12, alignItems: 'center', padding: '14px 16px', borderRadius: 20, width: '100%', border: '1.5px solid var(--color-border)', textAlign: 'left' }}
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
  const { language, t } = useLanguage();
  const { openProduct } = useProductDetails();
  const fullName = localizedProductName(product, language);
  const { title, size, details } = splitProductName(fullName);

  return (
    <div className="product-card">
      <ProductImage src={product.imageUrl} alt={fullName} isApproximate={product.isApproximate} category={product.category} width={140} height={150} radius={14} onClick={() => openProduct(product)} corner={<PriceChangeCorner change={product.priceChange} />} />
      <div style={{ flex: 1 }} onClick={() => openProduct(product)}>
        <div className="product-card-title">
          {title}
          {size && <span className="product-size"> {size}</span>}
        </div>
        {details && <div className="product-card-details">{details}</div>}
        {(product.variantCount ?? 1) > 1 && <div className="product-card-details">{t.product.flavourCount(product.variantCount!)}</div>}
      </div>
      <div style={{ marginTop: 10 }}>
        <PriceLabel product={product} size={18} />
      </div>
      <div style={{ marginTop: 10 }}>
        {(product.variantCount ?? 1) > 1 ? (
          <button className="chip" style={{ width: '100%', height: 44 }} onClick={() => openProduct(product)}>
            {t.product.chooseFlavour}
          </button>
        ) : (
          <QuantityStepper product={product} block />
        )}
      </div>
    </div>
  );
}
