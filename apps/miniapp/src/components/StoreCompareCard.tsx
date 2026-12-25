import { useState } from 'react';
import { Check, ChevronDown, Clock, MapPin, Store } from 'lucide-react';
import type { StoreDto } from '@arzonbor/shared';
import { localizedProductName } from '../displayName.js';
import type { CartLine, StoreComparisonRow } from '../cartCompare.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatQuantityNumber, formatSum, isWeighedUnit, unitShortLabel } from '../i18n/format.js';
import { formatKm, isOpenNow } from '../stores.js';
import './StoreCompareCard.css';

interface StoreCompareCardProps {
  store: StoreDto;
  row: StoreComparisonRow;
  cartItems: CartLine[];
  distanceKm: number | null;
  /** Highlighted as the best offer — only passed when there is more than one store to compare. */
  isCheapest: boolean;
  /** How much more this store costs than the best one (same number of items found); null hides it. */
  extraOverCheapest: number | null;
  isSelected: boolean;
  defaultExpanded: boolean;
  onChoose: () => void;
  onOpenDetails: () => void;
}

/**
 * One store's answer to "what would my cart cost here?" — a card per store
 * reads comfortably on a phone with ten stores, where a wide table did not.
 * The per-product prices are folded away until asked for.
 */
export function StoreCompareCard({
  store,
  row,
  cartItems,
  distanceKm,
  isCheapest,
  extraOverCheapest,
  isSelected,
  defaultExpanded,
  onChoose,
  onOpenDetails,
}: StoreCompareCardProps) {
  const { t, language } = useLanguage();
  const [expanded, setExpanded] = useState(defaultExpanded);
  const open = isOpenNow(store);
  const hasAll = row.availableCount === cartItems.length;

  return (
    <div className={`card store-compare${isCheapest ? ' best' : ''}${isSelected ? ' selected' : ''}`}>
      <button className="store-compare-head" onClick={onOpenDetails}>
        <div className="icon-tile" style={{ width: 40, height: 40, borderRadius: 12, flex: 'none' }}>
          <Store size={19} />
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: 'flex', alignItems: 'center', flexWrap: 'wrap', columnGap: 8, rowGap: 3 }}>
            <span style={{ fontSize: 16, fontWeight: 900, minWidth: '3em', maxWidth: '100%', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{store.name}</span>
            {isCheapest && <span className="best-badge">{t.storesList.bestPriceBadge}</span>}
          </div>
          <div className="store-compare-meta">
            {distanceKm != null && (
              <span>
                <MapPin size={12} /> {t.home.distanceLabel(formatKm(distanceKm))}
              </span>
            )}
            <span>
              <Clock size={12} /> {t.home.workingHoursLabel(store.workingHoursStart, store.workingHoursEnd)}
            </span>
            <span style={{ color: open ? 'var(--color-primary)' : 'var(--color-danger)', fontWeight: 800 }}>{open ? t.store.openNow : t.store.closedNow}</span>
          </div>
        </div>
      </button>

      <div className="store-compare-total">
        <div style={{ minWidth: 0 }}>
          <div style={{ fontSize: 20, fontWeight: 900, letterSpacing: -0.2, whiteSpace: 'nowrap' }}>
            {formatSum(row.total)} <span style={{ fontSize: 13, fontWeight: 800 }}>{t.common.currency}</span>
          </div>
          <div style={{ fontSize: 12, fontWeight: 800, marginTop: 2, color: hasAll ? 'var(--color-muted-dark)' : 'var(--color-warning)' }}>
            {hasAll ? t.storesList.allAvailable : t.storesList.availableCount(row.availableCount, cartItems.length)}
            {extraOverCheapest != null && extraOverCheapest > 0 && (
              <span style={{ color: 'var(--color-muted)', fontWeight: 700 }}> · {t.cart.altMore(formatSum(extraOverCheapest))}</span>
            )}
          </div>
        </div>
        <button className={`store-choose${isSelected ? ' chosen' : ''}`} onClick={onChoose}>
          {isSelected && <Check size={15} strokeWidth={3} />}
          {isSelected ? t.storesList.selectedStore : t.storesList.selectStore}
        </button>
      </div>

      <button className="store-compare-toggle" onClick={() => setExpanded((v) => !v)} aria-expanded={expanded}>
        {t.storesList.productPrices}
        <ChevronDown size={15} style={{ transform: expanded ? 'rotate(180deg)' : undefined, transition: 'transform 0.15s' }} />
      </button>

      {expanded && (
        <div style={{ marginTop: 4 }}>
          {cartItems.map(({ product, quantity }) => {
            const price = row.priceByProductId[product.id] ?? null;
            const qty = `${formatQuantityNumber(quantity, language)} ${isWeighedUnit(product.unit) ? unitShortLabel(product.unit, t) : t.qty.pcs}`;
            return (
              <div key={product.id} className="store-compare-line" style={{ opacity: price == null ? 0.6 : 1 }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontSize: 13, fontWeight: 700, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{localizedProductName(product, language)}</div>
                  <div style={{ fontSize: 12, color: 'var(--color-muted)', fontWeight: 700, marginTop: 1 }}>{qty}</div>
                </div>
                <div style={{ flex: 'none', fontSize: 14, fontWeight: 900, color: price == null ? 'var(--color-muted)' : 'var(--color-ink)' }}>
                  {price != null ? `${formatSum(Math.round(price * quantity))} ${t.common.currency}` : t.storesList.outOfStock}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
