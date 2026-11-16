import { useEffect, useState } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { localizedProductName } from '../displayName.js';
import { api } from '../api.js';
import { QuantityStepper } from './QuantityStepper.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from './ProductImage.js';
import { Sheet } from './Sheet.js';
import { PhotosFootnote } from './PhotosFootnote.js';

interface SimilarProductsSheetProps {
  product: ProductWithFromPriceDto;
  onClose: () => void;
}

export function SimilarProductsSheet({ product, onClose }: SimilarProductsSheetProps) {
  const [similar, setSimilar] = useState<ProductWithFromPriceDto[] | null>(null);
  const { t, language } = useLanguage();

  useEffect(() => {
    api
      .getAlternatives(product.id)
      .then((list) => setSimilar(list.filter((p) => p.inStock)))
      .catch(() => setSimilar([]));
  }, [product.id]);

  return (
    <Sheet title={t.search.similarProductsTitle} onClose={onClose}>
      <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {similar == null ? null : similar.length === 0 ? (
          <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 12 }}>
            {t.search.noSimilarProducts}
          </div>
        ) : (
          similar.map((p) => (
            <div key={p.id} className="card" style={{ padding: 12, display: 'flex', gap: 12, alignItems: 'center', border: '1.5px solid var(--color-border)' }}>
              <ProductImage src={p.imageUrl} alt={localizedProductName(p, language)} isApproximate={p.isApproximate} category={p.category} size={52} radius={12} />
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 13, fontWeight: 800 }}>{localizedProductName(p, language)}</div>
                <div style={{ fontSize: 13, fontWeight: 900, marginTop: 2 }}>
                  {p.fromPrice ? t.common.fromPrice(formatSum(p.fromPrice)) : t.common.noPrice}
                </div>
              </div>
              <QuantityStepper product={p} size="sm" />
            </div>
          ))
        )}
        {similar != null && similar.length > 0 && <PhotosFootnote style={{ marginTop: 2 }} />}
      </div>
    </Sheet>
  );
}
