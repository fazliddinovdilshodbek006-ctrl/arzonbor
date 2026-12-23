import { useState } from 'react';
import { SHOPPER_CATEGORIES, productCategoryLabel, type ProductCategoryId, type StoreDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { Sheet } from './Sheet.js';

export interface SearchFilters {
  minPrice: number | null;
  maxPrice: number | null;
  storeIds: string[];
  categoryIds: ProductCategoryId[];
}

export const EMPTY_FILTERS: SearchFilters = { minPrice: null, maxPrice: null, storeIds: [], categoryIds: [] };

export function countActiveFilters(f: SearchFilters): number {
  return (f.minPrice != null ? 1 : 0) + (f.maxPrice != null ? 1 : 0) + (f.storeIds.length > 0 ? 1 : 0) + (f.categoryIds.length > 0 ? 1 : 0);
}

interface FilterSheetProps {
  stores: StoreDto[];
  value: SearchFilters;
  onApply: (filters: SearchFilters) => void;
  onClose: () => void;
}

function CheckboxRow({ checked, label, onClick }: { checked: boolean; label: string; onClick: () => void }) {
  return (
    <button
      onClick={onClick}
      style={{ display: 'flex', alignItems: 'center', gap: 10, background: 'none', border: 'none', padding: '4px 0', textAlign: 'left' }}
    >
      <span
        style={{
          width: 20,
          height: 20,
          borderRadius: 6,
          border: checked ? 'none' : '2px solid var(--color-border-strong)',
          background: checked ? 'var(--color-primary)' : 'transparent',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          flex: 'none',
        }}
      >
        {checked && (
          <svg width="11" height="9" viewBox="0 0 11 9" fill="none">
            <path d="M1 4.5L4 7.5L10 1" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
          </svg>
        )}
      </span>
      <span style={{ fontSize: 14, fontWeight: 700, color: 'var(--color-ink)' }}>{label}</span>
    </button>
  );
}

export function FilterSheet({ stores, value, onApply, onClose }: FilterSheetProps) {
  const { t, language } = useLanguage();
  const [minPrice, setMinPrice] = useState(value.minPrice != null ? String(value.minPrice) : '');
  const [maxPrice, setMaxPrice] = useState(value.maxPrice != null ? String(value.maxPrice) : '');
  const [storeIds, setStoreIds] = useState<string[]>(value.storeIds);
  const [categoryIds, setCategoryIds] = useState<ProductCategoryId[]>(value.categoryIds);

  const toggleStore = (id: string) => {
    setStoreIds((prev) => (prev.includes(id) ? prev.filter((s) => s !== id) : [...prev, id]));
  };

  const toggleCategory = (id: ProductCategoryId) => {
    setCategoryIds((prev) => (prev.includes(id) ? prev.filter((c) => c !== id) : [...prev, id]));
  };

  const handleReset = () => {
    setMinPrice('');
    setMaxPrice('');
    setStoreIds([]);
    setCategoryIds([]);
    onApply(EMPTY_FILTERS);
    onClose();
  };

  const handleShowResults = () => {
    let min = minPrice.trim() === '' ? null : Number(minPrice);
    let max = maxPrice.trim() === '' ? null : Number(maxPrice);
    // "50 000 dan 10 000 gacha" would show nothing; read it the way it was meant.
    if (min != null && max != null && min > max) [min, max] = [max, min];
    onApply({
      minPrice: min,
      maxPrice: max,
      storeIds,
      categoryIds,
    });
    onClose();
  };

  return (
    <Sheet
      title={t.filters.title}
      onClose={onClose}
      footer={
        <>
          <button onClick={handleReset} className="btn btn-secondary" style={{ flex: 1 }}>
            {t.filters.reset}
          </button>
          <button onClick={handleShowResults} className="btn btn-primary" style={{ flex: 2 }}>
            {t.filters.showResults}
          </button>
        </>
      }
    >
      <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 24 }}>
        <div>
          <div style={{ fontSize: 14, fontWeight: 800, marginBottom: 10 }}>{t.filters.priceLabel}</div>
          <div style={{ display: 'flex', gap: 10 }}>
            <input
              value={minPrice}
              onChange={(e) => setMinPrice(e.target.value.replace(/[^0-9]/g, ''))}
              placeholder={t.filters.priceFrom}
              inputMode="numeric"
              style={{ flex: 1, minWidth: 0, height: 48, borderRadius: 16, border: '1.5px solid var(--color-border)', background: 'var(--color-surface-alt)', padding: '0 14px', fontSize: 14, fontWeight: 700, color: 'var(--color-ink)' }}
            />
            <input
              value={maxPrice}
              onChange={(e) => setMaxPrice(e.target.value.replace(/[^0-9]/g, ''))}
              placeholder={t.filters.priceTo}
              inputMode="numeric"
              style={{ flex: 1, minWidth: 0, height: 48, borderRadius: 16, border: '1.5px solid var(--color-border)', background: 'var(--color-surface-alt)', padding: '0 14px', fontSize: 14, fontWeight: 700, color: 'var(--color-ink)' }}
            />
          </div>
        </div>

        <div>
          <div style={{ fontSize: 14, fontWeight: 800, marginBottom: 10 }}>{t.filters.categoryLabel}</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {SHOPPER_CATEGORIES.map((c) => (
              <CheckboxRow key={c.id} checked={categoryIds.includes(c.id)} label={productCategoryLabel(c.id, language)} onClick={() => toggleCategory(c.id)} />
            ))}
          </div>
        </div>

        <div>
          <div style={{ fontSize: 14, fontWeight: 800, marginBottom: 10 }}>{t.filters.storeLabel}</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {stores.map((store) => (
              <CheckboxRow key={store.id} checked={storeIds.includes(store.id)} label={store.name} onClick={() => toggleStore(store.id)} />
            ))}
          </div>
        </div>
      </div>

    </Sheet>
  );
}
