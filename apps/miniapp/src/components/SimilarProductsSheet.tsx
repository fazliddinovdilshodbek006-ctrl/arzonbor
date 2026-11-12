import { useEffect, useState } from 'react';
import { X } from 'lucide-react';
import { localizedProductName, type ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from './ProductImage.js';
import { useTelegramBackButton } from '../telegram.js';

interface SimilarProductsSheetProps {
  product: ProductWithFromPriceDto;
  onClose: () => void;
}

export function SimilarProductsSheet({ product, onClose }: SimilarProductsSheetProps) {
  const [similar, setSimilar] = useState<ProductWithFromPriceDto[] | null>(null);
  const { addToCart } = useCart();
  const { t, language } = useLanguage();

  useEffect(() => {
    api
      .getCategoryProducts(product.category)
      .then((all) => setSimilar(all.filter((p) => p.id !== product.id && p.inStock).slice(0, 30)))
      .catch(() => setSimilar([]));
  }, [product.category, product.id]);

  useTelegramBackButton(onClose, true);

  return (
    <>
      <div className="sheet-scrim" onClick={onClose} />
      <div className="sheet">
        <div style={{ width: 44, height: 5, background: 'var(--color-drag-handle)', borderRadius: 3, margin: '0 auto 14px' }} />
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
          <h2 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>{t.search.similarProductsTitle}</h2>
          <button
            onClick={onClose}
            style={{ width: 30, height: 30, background: 'var(--color-border-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
          >
            <X size={14} strokeWidth={2.4} />
          </button>
        </div>

        <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {similar == null ? null : similar.length === 0 ? (
            <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 12 }}>
              {t.search.noSimilarProducts}
            </div>
          ) : (
            similar.map((p) => (
              <div key={p.id} className="card" style={{ padding: 12, display: 'flex', gap: 12, alignItems: 'center' }}>
                <ProductImage src={p.imageUrl} alt={localizedProductName(p, language)} isApproximate={p.isApproximate} size={52} radius={12} />
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 13, fontWeight: 800 }}>{localizedProductName(p, language)}</div>
                  <div style={{ fontSize: 13, fontWeight: 900, marginTop: 2 }}>
                    {p.fromPrice ? t.common.fromPrice(formatSum(p.fromPrice)) : t.common.noPrice}
                  </div>
                </div>
                <button
                  onClick={() => addToCart(p)}
                  style={{ height: 34, padding: '0 14px', background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12 }}
                >
                  {t.common.addToCart}
                </button>
              </div>
            ))
          )}
        </div>
      </div>
    </>
  );
}
