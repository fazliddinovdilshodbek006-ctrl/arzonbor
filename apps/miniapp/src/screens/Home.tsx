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
import { FamilyAddButton } from '../components/FamilyAddButton.js';
import { useCart } from '../state/CartContext.js';
import { addButtonStyle } from '../designPrefs.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { PriceLabel } from '../components/PriceLabel.js';
import { PriceChangeCorner } from '../components/PriceChangeCorner.js';
import { useProductDetails } from '../state/ProductDetailsContext.js';
import { splitProductName, withoutPackaging } from '../productName.js';
import { ProductImage } from '../components/ProductImage.js';
import { PhotosFootnote } from '../components/PhotosFootnote.js';
import { BannerCarousel } from '../components/BannerCarousel.js';
import { NewYearDecor } from '../components/NewYearDecor.js';
import { variesByStore } from '@arzonbor/shared';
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

  // Home is the shop window: products without a photo (a grey placeholder
  // icon) are left out of its rows when there are enough with one. They
  // still show in search and categories.
  const withPhotosFirst = (list: ProductWithFromPriceDto[]) => {
    const shown = list.filter((p) => p.imageUrl);
    return shown.length >= 4 ? shown : list;
  };
  const dropsShown = withPhotosFirst(drops);
  const popularShown = withPhotosFirst(products);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className={`top-header${newYear ? ' ny-on' : ''}`}>
        {newYear && <NewYearDecor />}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', minHeight: 40 }}>
          {/* Only Namangan city has stores for now, so there is nothing to pick here (the old picker offered districts with no stores). */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 600, fontSize: 15, color: 'var(--color-ink)' }}>
            <MapPin size={16} color="var(--color-primary)" /> {cityName}
          </div>
          <button
            onClick={onGoToProfile}
            aria-label={t.tabs.profile}
            style={{ width: 40, height: 40, marginRight: -4, background: 'none', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted-dark)' }}
          >
            <CircleUserRound size={22} strokeWidth={1.8} />
          </button>
        </div>

        <button className="search-field" style={{ width: '100%', marginTop: 8, textAlign: 'left' }} onClick={onGoToSearch}>
          <SearchIcon size={18} color="var(--color-muted)" />
          <span style={{ fontSize: 15, color: 'var(--color-muted)' }}>{t.home.searchPrompt}</span>
        </button>
      </div>

      <div style={{ flex: 1, padding: '8px 16px 20px', display: 'flex', flexDirection: 'column', gap: 14 }}>
        {/* Three banners, each a shortcut to what it talks about (six text-only ones were just noise). */}
        <BannerCarousel
          snowy={newYear}
          slides={[
            // Holiday slide first while the New Year look is on (seasonal.ts).
            ...(newYear ? [{ ...t.home.newYearBanner, background: '#8E3030', color: '#ffffff', Icon: Gift, onClick: onGoToSearch }] : []),
            { ...t.home.bannersPrimary[0], background: 'var(--color-primary)', color: 'var(--color-on-primary)', Icon: SearchIcon, onClick: onGoToSearch },
            { ...t.home.bannersPrimary[1], background: 'var(--color-amber-tint)', color: 'var(--color-on-amber)', Icon: ShoppingBasket, onClick: onGoToSearch },
            { ...t.home.bannersSecondary[0], background: 'var(--color-surface)', color: 'var(--color-ink)', Icon: Scale, onClick: onOpenStoresList },
          ]}
        />

        {/* No heading over an empty row when the list couldn't load. */}
        <section style={{ display: 'flex', flexDirection: 'column', gap: 10, marginTop: 4 }}>
          {(productsLoading || products.length > 0) && <h2 className="section-title">{t.home.popular}</h2>}
          <div className="h-scroll">
            {productsLoading && Array.from({ length: 5 }).map((_, i) => (
              <div key={i} className="product-card">
                <div className="skeleton" style={{ width: 136, height: 136, borderRadius: 12 }} />
                <div className="skeleton" style={{ width: '90%', height: 12, borderRadius: 6, marginTop: 12 }} />
                <div className="skeleton" style={{ width: '60%', height: 12, borderRadius: 6, marginTop: 6 }} />
                <div className="skeleton" style={{ width: '70%', height: 16, borderRadius: 6, marginTop: 12 }} />
              </div>
            ))}
            {!productsLoading && popularShown.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
        {/* Price drops come second, under the everyday products. */}
        {dropsShown.length > 0 && (
          <section style={{ display: 'flex', flexDirection: 'column', gap: 10, marginTop: 4 }}>
            <h2 className="section-title">{t.home.priceDrops}</h2>
            <div className="h-scroll">
              {dropsShown.map((p) => (
                <ProductCard key={p.id} product={p} />
              ))}
            </div>
          </section>
        )}

        {!productsLoading && products.length > 0 && <PhotosFootnote style={{ marginTop: -4 }} />}
        {/* With no connection Home was just empty rows; say so and offer to try again. */}
        {!productsLoading && loadFailed && (
          <div className="card" style={{ padding: 16, textAlign: 'center' }}>
            <div style={{ fontSize: 15, fontWeight: 600 }}>{t.search.loadError}</div>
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
          style={{ display: 'flex', gap: 12, alignItems: 'center', padding: '12px 14px', width: '100%', border: 'none', textAlign: 'left', marginTop: 4 }}
        >
          <div style={{ width: 40, height: 40, background: 'var(--color-primary-tint)', borderRadius: 12, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
            <Store size={19} />
          </div>
          <div style={{ flex: 1, fontSize: 15, fontWeight: 600 }}>{t.home.storesCardTitle}</div>
          <ChevronRight size={18} color="var(--color-muted)" />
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
  const { items } = useCart();
  const fullName = localizedProductName(product, language);
  const { title, size, details } = splitProductName(fullName);
  // Packaging words ("PET butilka", "qutida") made names run long; the product sheet still has them.
  const shownDetails = withoutPackaging(details);
  const family = (product.variantCount ?? 1) > 1;
  const inCart = items.some((i) => i.product.id === product.id);
  const plus = addButtonStyle() === 'plus';

  return (
    <div className="product-card">
      <div style={{ position: 'relative' }}>
        <ProductImage src={product.imageUrl} alt={fullName} isApproximate={variesByStore(product)} category={product.category} width={136} height={136} radius={12} onClick={() => openProduct(product)} corner={<PriceChangeCorner change={product.priceChange} />} />
        {plus && !family && !inCart && (
          <div style={{ position: 'absolute', right: 6, bottom: 6 }}>
            <QuantityStepper product={product} size="sm" icon />
          </div>
        )}
      </div>
      <div style={{ flex: 1 }} onClick={() => openProduct(product)}>
        <div className="product-card-title">
          {title}
          {size && <span className="product-size"> {size}</span>}
        </div>
        {shownDetails && <div className="product-card-details">{shownDetails}</div>}
      </div>
      <div style={{ marginTop: 8, padding: '0 4px' }} onClick={() => openProduct(product)}>
        <PriceLabel product={product} size={16} />
      </div>
      {/* "Savatga" under every card; a flavour card adds its cheapest flavour (FamilyAddButton). */}
      {family ? (
        <div style={{ marginTop: 8 }}>
          <FamilyAddButton product={product} block />
        </div>
      ) : (
        (!plus || inCart) && (
          <div style={{ marginTop: 8 }}>
            <QuantityStepper product={product} size="sm" block />
          </div>
        )
      )}
    </div>
  );
}
