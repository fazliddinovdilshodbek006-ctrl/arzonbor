import { ShoppingBag, X } from 'lucide-react';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';

export function Cart({ onGoToSearch }: { onGoToSearch: () => void }) {
  const { items, removeFromCart } = useCart();
  const { t } = useLanguage();

  if (items.length === 0) {
    return (
      <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
        <div style={{ background: '#fff', padding: '10px 20px 18px', textAlign: 'center', borderRadius: '0 0 20px 20px' }}>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cart.title}</h2>
        </div>
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 32px', textAlign: 'center' }}>
          <div style={{ width: 96, height: 96, background: '#E9EBEC', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted)' }}>
            <ShoppingBag size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: '18px 0 10px' }}>{t.cart.emptyTitle}</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
            {t.cart.emptyBody}
          </p>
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

  const total = items.reduce((sum, i) => sum + (i.product.fromPrice ?? 0) * i.quantity, 0);

  return (
    <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
      <div style={{ background: '#fff', padding: '10px 20px 18px', textAlign: 'center', borderRadius: '0 0 20px 20px' }}>
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.cart.title}</h2>
      </div>
      <div style={{ flex: 1, padding: '16px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {items.map(({ product, quantity }) => (
          <div key={product.id} className="card" style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 14 }}>
            <div style={{ width: 52, height: 52, borderRadius: 12, background: 'var(--color-border-alt)', flex: 'none' }} />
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
      </div>
      <div style={{ padding: '0 20px 26px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', fontWeight: 800, fontSize: 15 }}>
          <span>{t.cart.totalLabel}</span>
          <span>{formatSum(total)} {t.common.currency}</span>
        </div>
        <button className="btn btn-primary">{t.cart.checkout}</button>
      </div>
    </div>
  );
}
