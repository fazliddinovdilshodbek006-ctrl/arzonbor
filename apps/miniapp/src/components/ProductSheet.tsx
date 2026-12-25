import { useEffect, useMemo, useState } from 'react';
import { Info, MapPin, Store } from 'lucide-react';
import { productCategoryLabel, type ProductPriceDto, type ProductPriceHistoryDto, type ProductVariantDto, type ProductVariantsPageDto, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { cardName, localizedProductName, variantText } from '../displayName.js';
import { splitProductName } from '../productName.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatDay, formatPercent, formatSum } from '../i18n/format.js';
import { distanceKm, useLocation } from '../state/LocationContext.js';
import { formatKm } from '../stores.js';
import { PriceChangeCorner } from './PriceChangeCorner.js';
import { PriceHistoryChart } from './PriceHistoryChart.js';
import { orderProductStores, type ProductStoreSort } from '../shoppingPlan.js';
import { PriceLabel } from './PriceLabel.js';
import { ProductImage } from './ProductImage.js';
import { QuantityStepper } from './QuantityStepper.js';
import { Sheet } from './Sheet.js';
import './ProductSheet.css';

interface ProductSheetProps {
  product: ProductWithFromPriceDto;
  /** Tapping a similar product shows it in this same sheet instead of stacking another one. */
  onOpenOther: (product: ProductWithFromPriceDto) => void;
  /** Telegram's Back button: the previous product, or closes when there is none. */
  onBack?: () => void;
  onClose: () => void;
}

/** Same flavour, same key, however the name spells its capitals. */
const flavourKey = (v: ProductVariantDto) => (v.label.latin ?? '').toLowerCase();

/**
 * Everything about one product in one place: a large photo, the full
 * (untruncated) name, what it costs in each store, and what could replace it.
 */
export function ProductSheet({ product, onOpenOther, onBack, onClose }: ProductSheetProps) {
  const { t, language } = useLanguage();
  // How fresh a store's price is (David, 23 Dec 2026): hours for today, then "kecha", then the date.
  const freshness = (iso: string) => {
    const at = new Date(iso);
    const hours = Math.floor((Date.now() - at.getTime()) / 3_600_000);
    if (hours < 1) return t.product.updatedJustNow;
    if (hours < 24) return t.product.updatedHoursAgo(hours);
    if (hours < 48) return t.product.updatedYesterday;
    return t.product.updated(formatDay(iso, t.common.dayMonth) ?? '');
  };
  const { coords, refresh: refreshLocation } = useLocation();
  const [ownPrices, setOwnPrices] = useState<ProductPriceDto[] | null>(null);
  const [variants, setVariants] = useState<ProductVariantsPageDto | null>(null);
  // The flavour being looked at; null = all of them together. Opened from a
  // shared card it starts with all, opened from the cart with that flavour.
  const [flavour, setFlavour] = useState<string | null>(null);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [similar, setSimilar] = useState<ProductWithFromPriceDto[]>([]);
  const [history, setHistory] = useState<ProductPriceHistoryDto[]>([]);
  const [sortBy, setSortBy] = useState<ProductStoreSort>('price');

  useEffect(() => {
    let cancelled = false;
    // Opening a similar product reuses this sheet: clear the last product's
    // stores and look-alikes so they don't show under the new name while loading.
    setOwnPrices(null);
    setSimilar([]);
    setVariants(null);
    api.getProductPrices(product.id).then((p) => !cancelled && setOwnPrices(p)).catch(() => !cancelled && setOwnPrices([]));
    api.getVariants(product.id).then((v) => {
      if (cancelled) return;
      const own = v.items.find((i) => i.id === product.id);
      setFlavour(product.variants || !own ? null : flavourKey(own));
      setVariants(v);
    });
    api.getStores().then((s) => !cancelled && setStores(s)).catch(() => {});
    setSortBy('price');
    api.getAlternatives(product.id).then((list) => !cancelled && setSimilar(list.filter((p) => p.inStock))).catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [product.id]);

  // One chip per flavour; two products with the same flavour share a chip.
  const flavours = useMemo(() => {
    const byKey = new Map<string, ProductVariantDto[]>();
    for (const v of variants?.items ?? []) byKey.set(flavourKey(v), [...(byKey.get(flavourKey(v)) ?? []), v]);
    return [...byKey]
      .map(([key, list]) => ({ key, list, from: Math.min(...list.map((v) => v.fromPrice ?? Infinity)) }))
      .sort((a, b) => (a.from === b.from ? 0 : a.from - b.from));
  }, [variants]);
  const grouped = (variants?.items.length ?? 0) > 1;
  const shownVariants = flavour === null ? (variants?.items ?? []) : (flavours.find((f) => f.key === flavour)?.list ?? []);
  // What the photo, the chart and the cart button belong to: the opened product
  // if it is among those shown, otherwise the cheapest one that is in stock.
  const active: ProductWithFromPriceDto =
    shownVariants.find((v) => v.id === product.id && v.inStock) ??
    [...shownVariants].sort((a, b) => (a.fromPrice ?? 1e12) - (b.fromPrice ?? 1e12))[0] ??
    product;
  const labelOf = (v: ProductVariantDto) => variantText(v.label, language) ?? t.product.variantUnnamed;

  useEffect(() => {
    let cancelled = false;
    setHistory([]);
    api.getPriceHistory(active.id).then((h) => !cancelled && setHistory(h)).catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [active.id]);

  const prices: Array<ProductPriceDto & { variant?: ProductVariantDto }> | null = grouped
    ? shownVariants.flatMap((v) => v.prices.map((p) => ({ ...p, variant: v })))
    : variants === null && product.variants
      ? null
      : ownPrices;

  const fullName = grouped && variants?.title ? variantText(variants.title, language) : cardName(product, language);
  const { title, size, details } = splitProductName(fullName);

  // In stock first; the shopper picks cheapest first or nearest first.
  const { rows, cheapestIds, nearestId } = orderProductStores(prices ?? [], stores, coords, sortBy);
  const inStockAmounts = rows.filter((r) => r.inStock).map((r) => r.amount);
  const inStockCount = inStockAmounts.length;
  const unitSuffix = product.unit === 'kg' ? ` / ${t.qty.kg}` : product.unit === 'litr' ? ` / ${t.qty.litr}` : '';

  return (
    <Sheet title={productCategoryLabel(product.category, language)} onClose={onClose} onBack={onBack} footer={
      <div style={{ flex: 1, minWidth: 0 }}>
        {grouped && <div className="product-sheet-cart-note">{t.product.variantInCart(localizedProductName(active, language))}</div>}
        <QuantityStepper key={active.id} product={active} block />
      </div>
    }>
      <div className="product-sheet-photo">
        <ProductImage src={active.imageUrl} alt={fullName} category={active.category} size={200} radius={18} corner={<PriceChangeCorner change={active.priceChange} />} />
      </div>

      <div style={{ fontSize: 20, fontWeight: 900, lineHeight: 1.25, marginTop: 14 }}>
        {title}
        {size && <span style={{ fontSize: 15, fontWeight: 700, color: 'var(--color-muted-dark)' }}> {size}</span>}
      </div>
      {details && <div style={{ fontSize: 14, fontWeight: 600, color: 'var(--color-muted-dark)', lineHeight: 1.4, marginTop: 4 }}>{details}</div>}

      <div style={{ marginTop: 10 }}>
        <PriceLabel product={active} size={24} />
      </div>

      <div className="product-sheet-note">
        <Info size={14} style={{ flex: 'none', marginTop: 1 }} />
        <span>{product.isApproximate ? t.search.variablePriceNote : t.common.photoNote}</span>
      </div>

      {grouped && flavours.length > 1 && (
        <>
          <div className="product-sheet-heading">{t.product.variantsTitle}</div>
          <div className="variant-chips">
            <button className={`variant-chip${flavour === null ? ' active' : ''}`} aria-pressed={flavour === null} onClick={() => setFlavour(null)}>
              {t.product.variantsAll}
            </button>
            {flavours.map((f) => (
              <button key={f.key} className={`variant-chip${flavour === f.key ? ' active' : ''}`} aria-pressed={flavour === f.key} onClick={() => setFlavour(f.key)} style={{ opacity: f.from === Infinity ? 0.55 : 1 }}>
                {labelOf(f.list[0])}
                {f.from !== Infinity && <span className="variant-chip-price">{formatSum(f.from)}</span>}
              </button>
            ))}
          </div>
        </>
      )}

      <div className="product-sheet-heading">{t.product.storePrices}</div>
      {nearestId && (
        <div className="product-sheet-sort">
          <button className={`chip${sortBy === 'price' ? ' active' : ''}`} onClick={() => setSortBy('price')}>
            {t.storesList.bestPriceBadge}
          </button>
          <button className={`chip${sortBy === 'distance' ? ' active' : ''}`} onClick={() => setSortBy('distance')}>
            {t.cart.nearestBadge}
          </button>
        </div>
      )}
      {/* Asked above the list (it was easy to miss under it): without the
          location, stores at the same price can't be put nearest first. */}
      {inStockCount > 1 && !coords && (
        <button className="product-sheet-sort-note product-sheet-sort-link" style={{ marginTop: 0, marginBottom: 8 }} onClick={() => void refreshLocation()}>
          <MapPin size={12} style={{ flex: 'none' }} /> {cheapestIds.length > 1 || (cheapestIds.length === 0 && inStockCount > 1) ? t.product.enableLocationForTies : t.product.enableLocationForBest}
        </button>
      )}
      {prices == null ? (
        <div className="skeleton" style={{ height: 56, borderRadius: 16 }} />
      ) : rows.length === 0 ? (
        <div style={{ fontSize: 13, color: 'var(--color-muted)' }}>{t.common.noPrice}</div>
      ) : (
        <div className="product-sheet-list">
          {rows.map((r) => {
            const store = stores.find((s) => s.id === r.storeId);
            const km = coords && store?.lat != null && store?.lng != null ? distanceKm(coords, { lat: store.lat, lng: store.lng }) : null;
            // A store can sell several flavours: only its lowest price carries the badge.
            const cheapest = cheapestIds.includes(r.storeId) && r.inStock && r.amount === Math.min(...inStockAmounts);
            const nearest = r.storeId === nearestId;
            return (
              <div key={`${r.storeId}-${r.variant?.id ?? ''}`} className="product-sheet-row" style={{ opacity: r.inStock ? 1 : 0.55 }}>
                <div className="icon-tile" style={{ width: 36, height: 36, borderRadius: 12, flex: 'none' }}>
                  <Store size={17} />
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  {/* Badges drop to a second line when the row is narrow, so they
                      never squeeze the store's name down to nothing. */}
                  <div style={{ display: 'flex', alignItems: 'center', flexWrap: 'wrap', columnGap: 6, rowGap: 3 }}>
                    <span style={{ fontSize: 14, fontWeight: 800, minWidth: '3em', maxWidth: '100%', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{r.storeName}</span>
                    {cheapest && <span className="product-sheet-best">{t.storesList.bestPriceBadge}</span>}
                    {nearest && <span className="product-sheet-handy">{t.cart.nearestBadge}</span>}
                    {r.inStock && r.priceChange && (
                      <span className={r.priceChange.direction === 'down' ? 'price-drop-badge' : 'price-up-badge'}>
                        {r.priceChange.direction === 'down' ? t.common.priceDownBadge : t.common.priceUpBadge}
                      </span>
                    )}
                  </div>
                  {r.variant && flavour === null && flavours.length > 1 && (
                    <button className="product-sheet-flavour" onClick={() => setFlavour(flavourKey(r.variant!))}>{labelOf(r.variant)}</button>
                  )}
                  <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)', marginTop: 1, display: 'flex', alignItems: 'center', gap: 3 }}>
                    {km != null && (
                      <>
                        <MapPin size={11} /> {t.cart.distanceAway(formatKm(km))} ·
                      </>
                    )}
                    {freshness(r.updatedAt)}
                  </div>
                </div>
                <div style={{ flex: '0 1 auto', maxWidth: '48%', textAlign: 'right', fontSize: 15, fontWeight: 900, color: r.inStock ? 'var(--color-ink)' : 'var(--color-muted)' }}>
                  {r.inStock ? (
                    <>
                      {formatSum(r.amount)} <span style={{ fontSize: 12, fontWeight: 700 }}>{t.common.currency}{unitSuffix}</span>
                      {r.priceChange && (
                        <>
                          <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--color-muted)' }}>
                            {t.common.priceWas(formatSum(r.priceChange.from), formatDay(r.priceChange.since, t.common.dayMonth))}
                          </div>
                          <div style={{ fontSize: 11, fontWeight: 800, color: r.priceChange.direction === 'down' ? 'var(--color-primary)' : 'var(--color-danger)' }}>
                            {r.priceChange.direction === 'down'
                              ? t.common.priceDownBy(formatSum(r.priceChange.amount), formatPercent(r.priceChange.percent, language))
                              : t.common.priceUpBy(formatSum(r.priceChange.amount), formatPercent(r.priceChange.percent, language))}
                          </div>
                        </>
                      )}
                    </>
                  ) : (
                    <span style={{ fontSize: 13 }}>{t.common.outOfStock}</span>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}

      <PriceHistoryChart key={active.id} histories={history} unitSuffix={unitSuffix} />

      {similar.length > 0 && (
        <>
          <div className="product-sheet-heading">{t.search.similarProductsTitle}</div>
          <div className="product-sheet-list">
            {similar.map((p) => {
              const name = cardName(p, language);
              return (
                <div key={p.id} className="product-sheet-row">
                  <button className="product-sheet-open" onClick={() => onOpenOther(p)}>
                    <ProductImage src={p.imageUrl} alt={name} category={p.category} size={48} radius={12} onClick={() => onOpenOther(p)} corner={<PriceChangeCorner change={p.priceChange} compact />} />
                    <span style={{ flex: 1, minWidth: 0 }}>
                      <span className="product-sheet-similar-name">{name}</span>
                      <PriceLabel product={p} size={14} />
                    </span>
                  </button>
                  <QuantityStepper product={p} size="sm" />
                </div>
              );
            })}
          </div>
        </>
      )}
    </Sheet>
  );
}
