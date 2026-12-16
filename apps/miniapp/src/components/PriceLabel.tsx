import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatPercent, formatSum } from '../i18n/format.js';

interface PriceLabelProps {
  product: Pick<ProductWithFromPriceDto, 'fromPrice' | 'inStock' | 'unit' | 'priceChange'>;
  /** Font size of the number itself; the words around it are smaller. */
  size?: number;
}

/**
 * "16 000 so'm dan" with the number large and bold and the words around it
 * small, so the price is the first thing the eye lands on.
 */
export function PriceLabel({ product, size = 18 }: PriceLabelProps) {
  const { t, language } = useLanguage();
  const small = Math.max(11, Math.round(size * 0.68));

  if (!product.inStock || !product.fromPrice) {
    return (
      <div style={{ fontSize: small + 1, fontWeight: 800, color: 'var(--color-muted)', lineHeight: 1.2 }}>
        {!product.inStock ? t.common.outOfStock : t.common.noPrice}
      </div>
    );
  }

  const sum = formatSum(product.fromPrice);
  const full = product.unit === 'kg' ? t.common.perKg(sum) : t.common.fromPrice(sum);
  const at = full.indexOf(sum);
  const before = at > 0 ? full.slice(0, at) : '';
  const after = at >= 0 ? full.slice(at + sum.length) : '';

  return (
    <div style={{ color: 'var(--color-primary)', lineHeight: 1.2, whiteSpace: 'nowrap' }}>
      {before && <span style={{ fontSize: small, fontWeight: 700 }}>{before}</span>}
      <span style={{ fontSize: size, fontWeight: 900, letterSpacing: -0.2 }}>{at >= 0 ? sum : full}</span>
      {after && <span style={{ fontSize: small, fontWeight: 700 }}>{after}</span>}
      {product.priceChange && (
        <span className={product.priceChange.direction === 'down' ? 'price-drop-badge' : 'price-up-badge'} style={{ marginLeft: 6, verticalAlign: 'middle' }}>
          {product.priceChange.direction === 'down'
            ? `${t.common.priceDownBadge} −${formatPercent(product.priceChange.percent, language)}%`
            : `${t.common.priceUpBadge} +${formatPercent(product.priceChange.percent, language)}%`}
        </span>
      )}
    </div>
  );
}
