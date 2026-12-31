import { useEffect, useMemo, useState } from 'react';
import { track } from '../track.js';
import type { ProductPriceDto, StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useLocation } from '../state/LocationContext.js';
import { computeShoppingPlan } from '../shoppingPlan.js';
import { ShoppingPlanCard } from '../components/ShoppingPlanCard.js';
import { Check, ChevronRight, Share2, ShoppingBag, Store, Trash2 } from 'lucide-react';
import { shareText } from '../telegram.js';
import { Sheet } from '../components/Sheet.js';
import { useProductDetails } from '../state/ProductDetailsContext.js';
import { formatQuantityNumber, isWeighedUnit, unitShortLabel } from '../i18n/format.js';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from '../components/ProductImage.js';
import { QuantityStepper } from '../components/QuantityStepper.js';
import { variesByStore } from '@arzonbor/shared';
import { VariesMark } from '../components/VariesMark.js';
import { localizedProductName } from '../displayName.js';

export function Cart({ onGoToSearch, onOpenStoresList }: { onGoToSearch: () => void; onOpenStoresList: () => void }) {
  const { items, count, selectedStore, removeFromCart, clearCart, excluded, toggleExcluded, activeItems } = useCart();
  const [confirmClear, setConfirmClear] = useState(false);
  const { openProduct } = useProductDetails();
  const { t, language } = useLanguage();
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

  const selectedLines = activeItems;
  const nameById = Object.fromEntries(items.map((i) => [i.product.id, localizedProductName(i.product, language)]));
  const plan = useMemo(
    () => computeShoppingPlan(selectedLines, pricesByProduct, stores, coords, (l) => localizedProductName(l.product, language)),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [items, excluded, pricesByProduct, stores, coords, language],
  );

  const isSelected = (productId: string) => !excluded[productId];
  const toggleSelected = toggleExcluded;

  // What the ticked lines cost at the store the shopper picked, worked out
  // from today's prices (the total saved when picking goes stale as soon as
  // a quantity or a price changes).
  const chosen = useMemo(() => {
    if (!selectedStore) return null;
    let total = 0;
    let available = 0;
    for (const line of selectedLines) {
      const price = (pricesByProduct[line.product.id] ?? []).find((p) => p.storeId === selectedStore.storeId);
      if (!price) continue;
      total += price.amount * line.quantity;
      available += 1;
    }
    return { total: Math.round(total), available };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [selectedStore, items, excluded, pricesByProduct]);
  const chosenNow = chosen && !loadingPrices && chosen.available > 0 ? chosen : null;

  // "Ulashish": the ticked lines as a plain list, with the total shown below.
  const shareList = () => {
    const lines = selectedLines.map((l, i) => {
      const qty = `${formatQuantityNumber(l.quantity, language)} ${isWeighedUnit(l.product.unit) ? unitShortLabel(l.product.unit, t) : t.qty.pcs}`;
      return `${i + 1}. ${localizedProductName(l.product, language)} — ${qty}`;
    });
    const total = chosenNow ? chosenNow.total : plan?.recommended.productsTotal;
    const where = chosenNow && selectedStore ? ` (${selectedStore.storeName})` : '';
    const text = [t.cart.shareTitle, ...lines, ...(total ? [t.cart.shareTotal(formatSum(total)) + where] : [])].join('\n');
    track('share', { text: 'cart' });
    void shareText(text);
  };

  if (items.length === 0) {
    return (
      <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
        <div className="page-header">
          <h2 style={{ fontSize: 22, fontWeight: 700, margin: 0 }}>{t.cart.title}</h2>
        </div>
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 32px', textAlign: 'center' }}>
          <div style={{ width: 96, height: 96, background: 'var(--color-neutral-tile)', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted)' }}>
            <ShoppingBag size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 700, margin: '18px 0 10px' }}>{t.cart.emptyTitle}</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>{t.cart.emptyBody}</p>
          <button
            onClick={onGoToSearch}
            style={{ marginTop: 18, height: 52, padding: '0 26px', background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 16, fontWeight: 600, fontSize: 15 }}
          >
            {t.cart.findProducts}
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="page-header" style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12 }}>
        <h2 style={{ fontSize: 22, fontWeight: 700, margin: 0 }}>{t.cart.title}</h2>
        <div style={{ display: 'flex', alignItems: 'center' }}>
        {selectedLines.length > 0 && (
          <button
            onClick={shareList}
            style={{ display: 'flex', alignItems: 'center', gap: 6, height: 40, padding: '0 10px', background: 'none', border: 'none', color: 'var(--color-primary)', fontWeight: 600, fontSize: 14 }}
          >
            <Share2 size={16} /> {t.cart.share}
          </button>
        )}
        <button
          onClick={() => setConfirmClear(true)}
          style={{ display: 'flex', alignItems: 'center', gap: 6, height: 40, padding: '0 12px', marginRight: -6, background: 'none', border: 'none', color: 'var(--color-danger)', fontWeight: 600, fontSize: 14 }}
        >
          <Trash2 size={16} /> {t.cart.clear}
        </button>
        </div>
      </div>
      <div style={{ flex: 1, padding: '16px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {items.map(({ product, quantity }) => {
          const selected = isSelected(product.id);
          const name = localizedProductName(product, language);
          // With a store picked, each line shows that store's price (the cheapest
          // price anywhere made the lines disagree with the total below).
          const atChosen = selectedStore ? (pricesByProduct[product.id] ?? []).find((p) => p.storeId === selectedStore.storeId)?.amount : undefined;
          const unitPrice = atChosen ?? (product.inStock !== false ? product.fromPrice : null);
          const lineTotal = unitPrice ? Math.round(unitPrice * quantity) : null;
          return (
            <div key={product.id} className="card" style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', columnGap: 10, rowGap: 10, padding: '12px 14px', opacity: selected ? 1 : 0.55 }}>
              <button
                onClick={() => toggleSelected(product.id)}
                aria-label={name}
                aria-pressed={selected}
                // The visible box is 22px; the button around it is a 42px tap area.
                style={{ width: 42, height: 42, margin: -10, padding: 0, flex: 'none', background: 'none', border: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
              >
                <span
                  style={{
                    width: 22,
                    height: 22,
                    borderRadius: 7,
                    border: selected ? 'none' : '2px solid var(--color-border-strong)',
                    background: selected ? 'var(--color-primary)' : 'transparent',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                {selected && <Check size={14} color="var(--color-on-primary)" strokeWidth={3} />}
                </span>
              </button>
              <ProductImage src={product.imageUrl} alt={localizedProductName(product, language)} category={product.category} size={52} radius={12} onClick={() => openProduct(product)} />
              <div style={{ flex: 1, minWidth: 0 }} onClick={() => openProduct(product)}>
                <div style={{ fontSize: 14, fontWeight: 600, lineHeight: 1.3, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>{name}</div>
                <div style={{ display: 'flex', alignItems: 'center', marginTop: 2 }}>
                <div style={{ fontSize: 12, fontWeight: 600, color: unitPrice ? 'var(--color-primary)' : 'var(--color-muted)', minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                  {unitPrice
                    ? product.unit === 'kg'
                      ? t.common.perKg(formatSum(unitPrice))
                      : `${formatSum(unitPrice)} ${t.common.currency}`
                    : product.inStock === false
                      ? t.common.outOfStock
                      : '—'}
                  {selectedStore && atChosen == null && unitPrice != null && (
                    <span style={{ color: 'var(--color-warning)' }}> · {t.cart.notAtChosen(selectedStore.storeName)}</span>
                  )}
                </div>
                {variesByStore(product) && <VariesMark />}
                </div>
              </div>
              <button
                onClick={() => removeFromCart(product.id)}
                aria-label={`${t.qty.remove}: ${name}`}
                style={{ flex: 'none', width: 40, height: 40, marginRight: -8, alignSelf: 'flex-start', background: 'none', border: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted)' }}
              >
                <Trash2 size={18} />
              </button>
              <div style={{ flexBasis: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 10, paddingLeft: 32 }}>
                <div style={{ fontSize: 14, fontWeight: 700, whiteSpace: 'nowrap' }}>
                  {/* Always the line's sum (the amount is in the stepper next to it): with one item this row used to be empty on the left. */}
                  {lineTotal != null ? `${formatSum(lineTotal)} ${t.common.currency}` : ''}
                </div>
                <QuantityStepper product={product} size="sm" separateRemove />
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
            style={{ display: 'flex', gap: 10, alignItems: 'center', padding: '12px 14px', borderRadius: 16, width: '100%', border: '1.5px solid var(--color-primary)', background: 'var(--color-primary-tint)', textAlign: 'left', marginBottom: 12 }}
          >
            <div style={{ width: 34, height: 34, background: 'var(--color-surface)', borderRadius: 12, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
              <Store size={16} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontSize: 11, fontWeight: 600, color: 'var(--color-muted-dark)' }}>{t.cart.selectedStoreLabel}</div>
              <div style={{ fontSize: 13, fontWeight: 700, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {selectedStore.storeName}
                {chosenNow && ` · ${formatSum(chosenNow.total)} ${t.common.currency}`}
              </div>
              {chosenNow && chosenNow.available < selectedLines.length && (
                <div style={{ fontSize: 11, fontWeight: 600, color: 'var(--color-warning)' }}>
                  {t.storesList.availableCount(chosenNow.available, selectedLines.length)}
                </div>
              )}
            </div>
            <span style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-primary)', flex: 'none', display: 'flex', alignItems: 'center', gap: 2 }}>
              {t.cart.changeStore} <ChevronRight size={14} />
            </span>
          </button>
        )}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
          <span style={{ fontSize: 18, fontWeight: 700 }}>{t.cart.subtotalLabel}</span>
          <span style={{ fontSize: 18, fontWeight: 700 }}>
            {chosenNow
              ? `${formatSum(chosenNow.total)} ${t.common.currency}`
              : plan
                ? `${formatSum(plan.recommended.productsTotal)} ${t.common.currency}`
                : '—'}
          </span>
        </div>
        <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>{t.cart.itemsCount(count)} · {t.cart.finalValueNote}</div>
        <button
          onClick={onOpenStoresList}
          style={{ width: '100%', height: 56, marginTop: 14, background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 16, fontWeight: 600, fontSize: 15 }}
        >
          {t.cart.browseStores}
        </button>
      </div>

      {confirmClear && (
        <Sheet
          title={t.cart.clearConfirmTitle}
          onClose={() => setConfirmClear(false)}
          size="auto"
          footer={
            <>
              <button className="btn btn-secondary" style={{ flex: 1 }} onClick={() => setConfirmClear(false)}>
                {t.cart.clearCancel}
              </button>
              <button
                className="btn"
                style={{ flex: 1, background: 'var(--color-danger)', color: '#fff' }}
                onClick={() => {
                  clearCart();
                  setConfirmClear(false);
                }}
              >
                {t.cart.clearConfirmYes}
              </button>
            </>
          }
        >
          <div style={{ fontSize: 14, color: 'var(--color-muted-dark)', lineHeight: 1.5 }}>{t.cart.clearConfirmBody(count)}</div>
        </Sheet>
      )}
    </div>
  );
}
