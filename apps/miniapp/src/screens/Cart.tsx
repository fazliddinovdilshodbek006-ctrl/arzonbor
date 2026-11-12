import { useEffect, useMemo, useState } from 'react';
import type { ProductPriceDto, StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useLocation } from '../state/LocationContext.js';
import { computeShoppingPlan } from '../shoppingPlan.js';
import { ShoppingPlanCard } from '../components/ShoppingPlanCard.js';
import { Check, ChevronRight, Minus, Plus, ShoppingBag, Store, Trash2 } from 'lucide-react';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from '../components/ProductImage.js';
import { localizedProductName } from '@arzonbor/shared';

export function Cart({ onGoToSearch, onOpenStoresList }: { onGoToSearch: () => void; onOpenStoresList: () => void }) {
  const { items, removeFromCart, setQuantity, count, selectedStore } = useCart();
  const { t, language } = useLanguage();
  const [deselected, setDeselected] = useState<Record<string, boolean>>({});
  const { coords, refresh: refreshLocation } = useLocation();
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [pricesByProduct, setPricesByProduct] = useState<Record<string, ProductPriceDto[]>>({});
  const [loadingPrices, setLoadingPrices] = useState(false);
  const productIdsKey = items.map((i) => i.product.id).sort().join(',');

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  // Real per-store prices for everything in the cart (quantity changes don't need a refetch).
  useEffect(() => {
    if (items.length === 0) return;
    let cancelled = false;
    setLoadingPrices(true);
    Promise.all(
      items.map((i) =>
        api
          .getProductPrices(i.product.id)
          .then((prices) => [i.product.id, prices.filter((p) => p.inStock !== false)] as const)
          .catch(() => [i.product.id, [] as ProductPriceDto[]] as const),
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
  }, [productIdsKey]);

  const selectedLines = items.filter((i) => !deselected[i.product.id]);
  const nameById = Object.fromEntries(items.map((i) => [i.product.id, localizedProductName(i.product, language)]));
  const plan = useMemo(
    () => computeShoppingPlan(selectedLines, pricesByProduct, stores, coords, (l) => localizedProductName(l.product, language)),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [items, deselected, pricesByProduct, stores, coords, language],
  );

  const isSelected = (productId: string) => !deselected[productId];
  const toggleSelected = (productId: string) => setDeselected((prev) => ({ ...prev, [productId]: !prev[productId] }));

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
              <ProductImage src={product.imageUrl} alt={localizedProductName(product, language)} isApproximate={product.isApproximate} size={52} radius={12} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, fontWeight: 800, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{localizedProductName(product, language)}</div>
                <div style={{ fontSize: 12, fontWeight: 800, color: product.inStock !== false && product.fromPrice ? 'var(--color-primary)' : 'var(--color-muted)', marginTop: 2 }}>
                  {product.inStock === false
                    ? t.common.outOfStock
                    : product.fromPrice
                      ? product.unit === 'kg'
                        ? t.common.perKg(formatSum(product.fromPrice))
                        : `${formatSum(product.fromPrice)} ${t.common.currency}`
                      : '—'}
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

        {selectedLines.length > 0 && (
          <ShoppingPlanCard plan={plan} loading={loadingPrices} stores={stores} coords={coords} nameById={nameById} onEnableLocation={() => void refreshLocation()} />
        )}
      </div>

      <div className="sticky-footer" style={{ background: 'var(--color-surface)', borderRadius: '24px 24px 0 0', padding: 20, flex: 'none' }}>
        {selectedStore && (
          <button
            onClick={onOpenStoresList}
            className="card"
            style={{ display: 'flex', gap: 10, alignItems: 'center', padding: '12px 14px', borderRadius: 14, width: '100%', border: '1.5px solid var(--color-primary)', background: 'var(--color-primary-tint)', textAlign: 'left', marginBottom: 12 }}
          >
            <div style={{ width: 34, height: 34, background: 'var(--color-surface)', borderRadius: 10, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
              <Store size={16} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontSize: 11, fontWeight: 800, color: 'var(--color-muted-dark)' }}>{t.cart.selectedStoreLabel}</div>
              <div style={{ fontSize: 13, fontWeight: 900, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {selectedStore.storeName} · {formatSum(selectedStore.total)} {t.common.currency}
              </div>
            </div>
            <span style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', flex: 'none', display: 'flex', alignItems: 'center', gap: 2 }}>
              {t.cart.changeStore} <ChevronRight size={14} />
            </span>
          </button>
        )}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
          <span style={{ fontSize: 18, fontWeight: 900 }}>{t.cart.subtotalLabel}</span>
          <span style={{ fontSize: 18, fontWeight: 900 }}>{plan ? `${formatSum(plan.recommended.productsTotal)} ${t.common.currency}` : '—'}</span>
        </div>
        <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>{t.cart.itemsCount(count)} · {t.cart.finalValueNote}</div>
        <button
          onClick={onOpenStoresList}
          style={{ width: '100%', height: 56, marginTop: 14, background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 18, fontWeight: 800, fontSize: 15 }}
        >
          {t.cart.browseStores}
        </button>
      </div>
    </div>
  );
}
