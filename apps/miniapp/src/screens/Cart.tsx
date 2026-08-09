import { useEffect, useMemo, useState } from 'react';
import { Check, Clock, MapPin, Minus, Navigation, Plus, RotateCw, ShoppingBag, Store, Trash2 } from 'lucide-react';
import type { ProductPriceDto, StoreDto } from '@arzonbor/shared';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { api } from '../api.js';
import { computeCartComparison, groupSplitByStore } from '../cartCompare.js';
import { ProductImage } from '../components/ProductImage.js';
import { useLocation, distanceKm } from '../state/LocationContext.js';

export function Cart({ onGoToSearch, onOpenStoresList }: { onGoToSearch: () => void; onOpenStoresList: () => void }) {
  const { items, removeFromCart, setQuantity } = useCart();
  const { t } = useLanguage();
  const { coords } = useLocation();
  const [pricesByProduct, setPricesByProduct] = useState<Record<string, ProductPriceDto[]>>({});
  const [loadingPrices, setLoadingPrices] = useState(false);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [deselected, setDeselected] = useState<Record<string, boolean>>({});

  const itemsKey = items.map((i) => `${i.product.id}:${i.quantity}`).join(',');
  const isSelected = (productId: string) => !deselected[productId];
  const toggleSelected = (productId: string) => setDeselected((prev) => ({ ...prev, [productId]: !prev[productId] }));

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  useEffect(() => {
    if (items.length === 0) return;
    let cancelled = false;
    setLoadingPrices(true);
    Promise.all(
      items.map((i) =>
        api
          .getProductPrices(i.product.id)
          .then((prices) => [i.product.id, prices] as const)
          .catch(() => [i.product.id, []] as const),
      ),
    ).then((entries) => {
      if (cancelled) return;
      setPricesByProduct(Object.fromEntries(entries));
      setLoadingPrices(false);
    });
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [itemsKey]);

  const selectedItems = useMemo(() => items.filter((i) => isSelected(i.product.id)), [items, deselected]);

  const comparison = useMemo(() => computeCartComparison(selectedItems, pricesByProduct), [selectedItems, pricesByProduct]);

  const storesById = useMemo(() => new Map(stores.map((s) => [s.id, s])), [stores]);

  const storeGroups = useMemo(() => {
    if (!comparison) return [];
    const groups = groupSplitByStore(comparison.splitBreakdown).map((g) => {
      const store = storesById.get(g.storeId);
      const dist = coords && store?.lat != null && store?.lng != null ? distanceKm(coords, { lat: store.lat, lng: store.lng }) : null;
      return { ...g, store, dist };
    });
    return groups.sort((a, b) => (a.dist ?? Infinity) - (b.dist ?? Infinity));
  }, [comparison, storesById, coords]);

  if (items.length === 0) {
    return (
      <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
        <div className="page-header" style={{ textAlign: 'center' }}>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cart.title}</h2>
        </div>
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 32px', textAlign: 'center' }}>
          <div style={{ width: 96, height: 96, background: 'var(--color-neutral-tile)', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted)' }}>
            <ShoppingBag size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: '18px 0 10px' }}>{t.cart.emptyTitle}</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>{t.cart.emptyBody}</p>
          <button
            onClick={onGoToSearch}
            style={{ marginTop: 18, height: 52, padding: '0 26px', background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 16, fontWeight: 800, fontSize: 15 }}
          >
            {t.cart.findProducts}
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="page-header" style={{ textAlign: 'center' }}>
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cart.title}</h2>
      </div>
      <div style={{ flex: 1, padding: '16px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        <button
          onClick={onOpenStoresList}
          className="card"
          style={{ display: 'flex', gap: 10, alignItems: 'center', padding: '12px 14px', borderRadius: 14, width: '100%', border: '1.5px solid var(--color-border)', textAlign: 'left' }}
        >
          <div style={{ width: 34, height: 34, background: 'var(--color-primary-tint)', borderRadius: 10, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
            <Store size={16} />
          </div>
          <span style={{ fontSize: 13, fontWeight: 800 }}>{t.cart.browseStores}</span>
        </button>

        {items.map(({ product, quantity }) => {
          const selected = isSelected(product.id);
          return (
            <div key={product.id} className="card" style={{ display: 'flex', alignItems: 'center', gap: 10, padding: 14, opacity: selected ? 1 : 0.55 }}>
              <button
                onClick={() => toggleSelected(product.id)}
                aria-label="select"
                style={{
                  width: 22,
                  height: 22,
                  flex: 'none',
                  borderRadius: 7,
                  border: selected ? 'none' : '2px solid var(--color-border-strong)',
                  background: selected ? 'var(--color-primary)' : 'transparent',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                {selected && <Check size={14} color="var(--color-on-primary)" strokeWidth={3} />}
              </button>
              <ProductImage src={product.imageUrl} alt={product.name} isApproximate={product.isApproximate} size={52} radius={12} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, fontWeight: 800, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{product.name}</div>
                <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>
                  {product.fromPrice ? `${formatSum(product.fromPrice)} ${t.common.currency}` : '—'}
                </div>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 6, flex: 'none' }}>
                <div style={{ display: 'flex', alignItems: 'center', background: 'var(--color-surface-alt)', borderRadius: 999 }}>
                  <button
                    onClick={() => setQuantity(product.id, quantity - 1)}
                    aria-label="minus"
                    style={{ width: 28, height: 28, border: 'none', background: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-ink)' }}
                  >
                    <Minus size={13} strokeWidth={2.6} />
                  </button>
                  <span style={{ minWidth: 18, textAlign: 'center', fontSize: 13, fontWeight: 800 }}>{quantity}</span>
                  <button
                    onClick={() => setQuantity(product.id, quantity + 1)}
                    aria-label="plus"
                    style={{ width: 28, height: 28, border: 'none', background: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}
                  >
                    <Plus size={13} strokeWidth={2.6} />
                  </button>
                </div>
                <button onClick={() => removeFromCart(product.id)} aria-label="remove" style={{ background: 'none', border: 'none', color: 'var(--color-muted)', padding: 4 }}>
                  <Trash2 size={16} />
                </button>
              </div>
            </div>
          );
        })}

        {loadingPrices && (
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: 'var(--color-muted)', fontSize: 13, fontWeight: 700, padding: '4px 4px' }}>
            <RotateCw size={15} className="spin" /> {t.cart.comparing}
          </div>
        )}

        {!loadingPrices && comparison && (
          <>
            <div className="card" style={{ padding: 16, border: '2px solid var(--color-primary)' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 8 }}>
                <span
                  style={{
                    fontSize: 11,
                    fontWeight: 800,
                    color: 'var(--color-on-primary)',
                    background: 'var(--color-primary)',
                    borderRadius: 999,
                    padding: '3px 10px',
                  }}
                >
                  {t.cart.recommended}
                </span>
              </div>
              <div style={{ fontSize: 15, fontWeight: 900 }}>
                {comparison.sameAsSplit ? t.cart.singleStoreTitle : t.cart.splitTitle}
              </div>
              <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>
                {comparison.sameAsSplit ? t.cart.sameStoreNote : t.cart.splitSubtitle(comparison.splitStoreCount)}
              </div>
              <div style={{ fontSize: 22, fontWeight: 900, color: 'var(--color-primary)', marginTop: 10 }}>
                {formatSum(comparison.splitTotal)} {t.common.currency}
              </div>
            </div>

            <div style={{ fontSize: 16, fontWeight: 900, marginTop: 4 }}>{t.cart.byStoreTitle}</div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              {storeGroups.map((g, i) => (
                <div key={g.storeId} className="card" style={{ padding: 14 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 8 }}>
                    <div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                        <Store size={13} color="var(--color-primary)" />
                        <span style={{ fontSize: 14, fontWeight: 900 }}>{g.storeName}</span>
                        {i === 0 && g.dist != null && (
                          <span
                            style={{
                              fontSize: 10,
                              fontWeight: 800,
                              color: 'var(--color-on-primary)',
                              background: 'var(--color-primary)',
                              borderRadius: 999,
                              padding: '2px 8px',
                            }}
                          >
                            {t.cart.nearestBadge}
                          </span>
                        )}
                      </div>
                      {g.store?.address && (
                        <div style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, color: 'var(--color-muted)', marginTop: 4 }}>
                          <MapPin size={11} /> {g.store.address}
                        </div>
                      )}
                    </div>
                    {g.dist != null && (
                      <div style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', flex: 'none' }}>
                        {t.home.distanceLabel(g.dist < 10 ? g.dist.toFixed(1) : Math.round(g.dist).toString())}
                      </div>
                    )}
                  </div>

                  <div style={{ display: 'flex', flexDirection: 'column', gap: 5, marginTop: 10 }}>
                    {g.items.map((item) => (
                      <div key={item.productId} style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12.5 }}>
                        <span style={{ color: 'var(--color-muted-dark)', fontWeight: 700 }}>
                          {item.quantity} x {item.productName}
                        </span>
                        <span style={{ fontWeight: 800 }}>{formatSum(item.amount * item.quantity)}</span>
                      </div>
                    ))}
                  </div>

                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--color-border-alt)' }}>
                    <div style={{ fontSize: 13, fontWeight: 900 }}>
                      {t.cart.subtotalLabel}: {formatSum(g.subtotal)} {t.common.currency}
                    </div>
                    {g.store?.lat != null && g.store?.lng != null && (
                      <a
                        href={`https://maps.google.com/?q=${g.store.lat},${g.store.lng}`}
                        target="_blank"
                        rel="noreferrer"
                        style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', textDecoration: 'none' }}
                      >
                        <Navigation size={13} /> {t.storesList.directions}
                      </a>
                    )}
                  </div>
                  {g.store && (
                    <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 11.5, color: 'var(--color-muted-dark)', fontWeight: 700, marginTop: 8 }}>
                      <Clock size={12} /> {t.home.workingHoursLabel(g.store.workingHoursStart, g.store.workingHoursEnd)}
                    </div>
                  )}
                </div>
              ))}
            </div>

            {!comparison.sameAsSplit && (
              <div className="card" style={{ padding: 16 }}>
                <div style={{ fontSize: 14, fontWeight: 900 }}>{t.cart.singleStoreTitle}</div>
                {comparison.bestSingleStore ? (
                  <>
                    <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2, display: 'flex', alignItems: 'center', gap: 4 }}>
                      <Store size={12} /> {comparison.bestSingleStore.storeName}
                    </div>
                    <div style={{ display: 'flex', alignItems: 'baseline', gap: 8, marginTop: 8 }}>
                      <span style={{ fontSize: 17, fontWeight: 900 }}>
                        {formatSum(comparison.bestSingleStore.total)} {t.common.currency}
                      </span>
                      <span style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-danger)' }}>
                        {t.cart.extraCost(formatSum(comparison.bestSingleStore.total - comparison.splitTotal))}
                      </span>
                    </div>
                  </>
                ) : (
                  <div style={{ fontSize: 12.5, color: 'var(--color-muted)', marginTop: 6 }}>{t.cart.noSingleStoreOption}</div>
                )}
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
}
