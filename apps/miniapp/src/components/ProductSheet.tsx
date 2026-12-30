import { useEffect, useMemo, useState } from 'react';
import { Bell, BellRing, Info, MapPin, Share2, Store } from 'lucide-react';
import { productCategoryLabel, type ProductPriceDto, type ProductPriceHistoryDto, type ProductVariantDto, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { localizedProductName } from '../displayName.js';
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
import { useAuth } from '../state/AuthContext.js';
import { useWatch } from '../state/watches.js';
import { getTelegramInitData, haptic, productLink, requestBotWriteAccess, shareText } from '../telegram.js';

interface ProductSheetProps {
  product: ProductWithFromPriceDto;
  /** Tapping a similar product shows it in this same sheet instead of stacking another one. */
  onOpenOther: (product: ProductWithFromPriceDto) => void;
  /** Telegram's Back button: the previous product, or closes when there is none. */
  onBack?: () => void;
  onClose: () => void;
}

/** Same flavour, same chip, however the stores spell its capitals. */
const flavourKey = (v: ProductVariantDto) => (v.variantLabel ?? '').toLowerCase();

/**
 * Everything about one product in one place: a large photo, the full
 * (untruncated) name, what it costs in each store, and what could replace it.
 */
export function ProductSheet({ product, onOpenOther, onBack, onClose }: ProductSheetProps) {
  const { t, language } = useLanguage();
  // How fresh a store's price is (David, 23 and 30 Dec 2026): hours for today,
  // "kecha", then "N kun oldin" for a month, then the date. A price a week old
  // or older is shown in amber so shoppers don't take it as today's.
  const STALE_DAYS = 7;
  const freshness = (iso: string) => {
    const at = new Date(iso);
    const hours = Math.floor((Date.now() - at.getTime()) / 3_600_000);
    if (hours < 1) return t.product.updatedJustNow;
    if (hours < 24) return t.product.updatedHoursAgo(hours);
    if (hours < 48) return t.product.updatedYesterday;
    const days = Math.floor(hours / 24);
    if (days <= 30) return t.product.updatedDaysAgo(days);
    return t.product.updated(formatDay(iso, t.common.dayMonth) ?? '');
  };
  const isStale = (iso: string) => Date.now() - new Date(iso).getTime() >= STALE_DAYS * 86_400_000;
  const { coords, refresh: refreshLocation } = useLocation();
  const [prices, setPrices] = useState<ProductPriceDto[] | null>(null);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [similar, setSimilar] = useState<ProductWithFromPriceDto[]>([]);
  const [history, setHistory] = useState<ProductPriceHistoryDto[]>([]);
  const [sortBy, setSortBy] = useState<ProductStoreSort>('price');
  // Flavours of one product share one card (David, 25 Dec 2026): the card
  // opens on all flavours in all stores; picking one shows only its prices.
  const [variants, setVariants] = useState<ProductVariantDto[]>([]);
  const [flavour, setFlavour] = useState<string | null>(null);
  // One chip per flavour, cheapest first; two products with the same flavour share it.
  const flavours = useMemo(() => {
    const byKey = new Map<string, ProductVariantDto[]>();
    for (const v of variants) byKey.set(flavourKey(v), [...(byKey.get(flavourKey(v)) ?? []), v]);
    return [...byKey].map(([key, list]) => ({ key, list, first: list[0] }));
  }, [variants]);
  const picked = flavour === null ? variants : variants.filter((v) => flavourKey(v) === flavour);
  // The photo, the chart and the cart button belong to one product: the one
  // tapped if it is among those shown and in stock, otherwise the cheapest.
  const shown: ProductWithFromPriceDto = picked.find((v) => v.id === product.id && v.inStock) ?? picked[0] ?? product;
  const labelOf = (v: ProductVariantDto) => v.variantLabel ?? t.product.flavourNotGiven;

  useEffect(() => {
    let cancelled = false;
    setVariants([]);
    setFlavour(null);
    setSimilar([]);
    api.getStores().then((s) => !cancelled && setStores(s)).catch(() => {});
    api.getAlternatives(product.id).then((list) => !cancelled && setSimilar(list.filter((p) => p.inStock))).catch(() => {});
    if ((product.variantCount ?? 1) > 1 || product.familyId) {
      api
        .getVariants(product.id)
        .then((list) => {
          if (cancelled || list.length < 2) return;
          setVariants(list);
          // From a shared card: all flavours. From the cart or a link to one flavour: that one.
          const own = list.find((v) => v.id === product.id);
          if (own && (product.variantCount ?? 1) <= 1) setFlavour(flavourKey(own));
        })
        .catch(() => {});
    }
    return () => {
      cancelled = true;
    };
  }, [product.id]);

  useEffect(() => {
    let cancelled = false;
    // Opening a similar product (or another flavour) reuses this sheet: clear
    // the last one's stores so they don't show under the new name while loading.
    setPrices(null);
    api.getProductPrices(shown.id).then((p) => !cancelled && setPrices(p)).catch(() => !cancelled && setPrices([]));
    setHistory([]);
    setSortBy('price');
    api.getPriceHistory(shown.id).then((h) => !cancelled && setHistory(h)).catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [shown.id]);

  const fullName = localizedProductName(product, language);
  const { title, size, details } = splitProductName(fullName);

  const listed: Array<ProductPriceDto & { variant?: ProductVariantDto }> | null =
    variants.length > 0 ? picked.flatMap((v) => v.prices.map((p) => ({ ...p, variant: v }))) : prices;
  // In stock first; the shopper picks cheapest first or nearest first.
  const { rows, cheapestIds, nearestId } = orderProductStores(listed ?? [], stores, coords, sortBy);
  const inStockAmounts = rows.filter((r) => r.inStock).map((r) => r.amount);
  const inStockCount = inStockAmounts.length;
  const unitSuffix = product.unit === 'kg' ? ` / ${t.qty.kg}` : product.unit === 'litr' ? ` / ${t.qty.litr}` : '';

  return (
    <Sheet title={productCategoryLabel(product.category, language)} onClose={onClose} onBack={onBack} footer={
      <div style={{ flex: 1, minWidth: 0 }}>
        {flavours.length > 1 && <div className="product-sheet-cart-note">{t.product.addsToCart(localizedProductName(shown, language))}</div>}
        <QuantityStepper key={shown.id} product={shown} block />
      </div>
    }>
      <div className="product-sheet-photo">
        <ProductImage src={shown.imageUrl ?? product.imageUrl} alt={fullName} category={product.category} size={200} radius={18} corner={<PriceChangeCorner change={shown.priceChange} />} />
      </div>

      <div style={{ fontSize: 20, fontWeight: 900, lineHeight: 1.25, marginTop: 14 }}>
        {title}
        {size && <span style={{ fontSize: 15, fontWeight: 700, color: 'var(--color-muted-dark)' }}> {size}</span>}
      </div>
      {details && <div style={{ fontSize: 14, fontWeight: 600, color: 'var(--color-muted-dark)', lineHeight: 1.4, marginTop: 4 }}>{details}</div>}

      {flavours.length > 1 && (
        <>
          <div className="product-sheet-heading">{t.product.flavours}</div>
          <div className="product-sheet-variants">
            <button className={`chip${flavour === null ? ' active' : ''}`} aria-pressed={flavour === null} onClick={() => setFlavour(null)}>
              <span>{t.product.allFlavours}</span>
            </button>
            {flavours.map(({ key, first: v }) => (
              <button key={key} className={`chip${key === flavour ? ' active' : ''}`} aria-pressed={key === flavour} onClick={() => setFlavour(key)} style={{ opacity: v.inStock ? 1 : 0.55 }}>
                <span>{labelOf(v)}</span>
                {v.inStock && v.fromPrice != null && <span className="product-sheet-variant-price">{formatSum(v.fromPrice)}</span>}
              </button>
            ))}
          </div>
        </>
      )}

      <div style={{ marginTop: 10 }}>
        <PriceLabel product={shown} size={24} />
      </div>

      <ProductActions productId={shown.id} name={localizedProductName(shown, language)} fromPrice={shown.fromPrice} />

      <div className="product-sheet-note">
        <Info size={14} style={{ flex: 'none', marginTop: 1 }} />
        <span>{product.isApproximate ? t.search.variablePriceNote : t.common.photoNote}</span>
      </div>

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
      {listed == null ? (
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
                    <span style={isStale(r.updatedAt) ? { color: 'var(--color-warning)' } : undefined}>{freshness(r.updatedAt)}</span>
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

      <PriceHistoryChart key={shown.id} histories={history} unitSuffix={unitSuffix} />

      {similar.length > 0 && (
        <>
          <div className="product-sheet-heading">{t.search.similarProductsTitle}</div>
          <div className="product-sheet-list">
            {similar.map((p) => {
              const name = localizedProductName(p, language);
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

/**
 * "Arzonlashsa xabar berish" (the bot writes when the lowest price drops) and
 * "Ulashish" (send the card to a chat; the link opens the app on this product).
 */
function ProductActions({ productId, name, fromPrice }: { productId: string; name: string; fromPrice: number | null }) {
  const { t } = useLanguage();
  const { user } = useAuth();
  const inTelegram = getTelegramInitData() != null;
  const { watching, toggle } = useWatch(productId, Boolean(user));
  const [note, setNote] = useState<string | null>(null);

  const onWatch = async () => {
    if (!user || !inTelegram) {
      setNote(t.product.watchNeedsTelegram);
      return;
    }
    haptic('light');
    if (!watching) await requestBotWriteAccess();
    const ok = await toggle();
    setNote(ok ? (watching ? null : t.product.watchHint) : t.product.watchFailed);
  };

  const onShare = () => {
    const text = fromPrice != null ? t.product.shareText(name, formatSum(fromPrice)) : name;
    void shareText(text, productLink(productId));
  };

  return (
    <>
      <div className="product-sheet-actions">
        <button className={`chip${watching ? ' active' : ''}`} aria-pressed={watching} onClick={() => void onWatch()}>
          {watching ? <BellRing size={15} /> : <Bell size={15} />}
          <span>{watching ? t.product.watching : t.product.watch}</span>
        </button>
        <button className="chip" onClick={onShare} aria-label={t.product.share}>
          <Share2 size={15} />
          <span>{t.product.share}</span>
        </button>
      </div>
      {note && <div className="product-sheet-action-note">{note}</div>}
    </>
  );
}
