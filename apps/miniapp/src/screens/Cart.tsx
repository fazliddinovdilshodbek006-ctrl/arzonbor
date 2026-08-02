import { useEffect, useMemo, useState } from 'react';
import { RotateCw, ShoppingBag, Store, X } from 'lucide-react';
import type { ProductPriceDto } from '@arzonbor/shared';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { api } from '../api.js';
import { computeCartComparison } from '../cartCompare.js';
import { ProductImage } from '../components/ProductImage.js';

export function Cart({ onGoToSearch }: { onGoToSearch: () => void }) {
  const { items, removeFromCart } = useCart();
  const { t } = useLanguage();
  const [pricesByProduct, setPricesByProduct] = useState<Record<string, ProductPriceDto[]>>({});
  const [loadingPrices, setLoadingPrices] = useState(false);

  const itemsKey = items.map((i) => `${i.product.id}:${i.quantity}`).join(',');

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

  const comparison = useMemo(() => computeCartComparison(items, pricesByProduct), [items, pricesByProduct]);

  if (items.length === 0) {
    return (
      <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
        <div className="page-header" style={{ textAlign: 'center' }}>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cart.title}</h2>
        </div>
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 32px', textAlign: 'center' }}>
          <div style={{ width: 96, height: 96, background: '#E9EBEC', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted)' }}>
            <ShoppingBag size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: '18px 0 10px' }}>{t.cart.emptyTitle}</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>{t.cart.emptyBody}</p>
          <button
            onClick={onGoToSearch}
            style={{ marginTop: 18, height: 52, padding: '0 26px', background: 'var(--color-primary)', color: '#fff', border: 'none', borderRadius: 16, fontWeight: 800, fontSize: 15 }}
          >
            {t.cart.findProducts}
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
      <div className="page-header" style={{ textAlign: 'center' }}>
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cart.title}</h2>
      </div>
      <div style={{ flex: 1, padding: '16px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {items.map(({ product, quantity }) => (
          <div key={product.id} className="card" style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 14 }}>
            <ProductImage src={product.imageUrl} alt={product.name} isApproximate={product.isApproximate} size={52} radius={12} />
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 14, fontWeight: 800 }}>{product.name}</div>
              <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>
                {quantity} x {product.fromPrice ? `${formatSum(product.fromPrice)} ${t.common.currency}` : '—'}
              </div>
            </div>
            <button onClick={() => removeFromCart(product.id)} style={{ background: 'none', border: 'none', color: 'var(--color-muted)' }}>
              <X size={18} />
            </button>
          </div>
        ))}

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
                    color: '#fff',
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

              <div style={{ display: 'flex', flexDirection: 'column', gap: 6, marginTop: 12 }}>
                {comparison.splitBreakdown.map((b) => (
                  <div key={b.productId} style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12.5 }}>
                    <span style={{ color: 'var(--color-muted-dark)', fontWeight: 700 }}>{b.productName}</span>
                    <span style={{ display: 'flex', alignItems: 'center', gap: 4, fontWeight: 800 }}>
                      <Store size={12} color="var(--color-primary)" /> {b.storeName}
                    </span>
                  </div>
                ))}
              </div>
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
