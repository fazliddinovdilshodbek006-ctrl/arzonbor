import { useState } from 'react';
import { X } from 'lucide-react';
import { PRODUCT_CATEGORIES, productCategoryLabel, type ProductCategoryId, type StoreDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useTelegramBackButton } from '../telegram.js';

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

  useTelegramBackButton(onClose, true);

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
    onApply({
      minPrice: minPrice.trim() === '' ? null : Number(minPrice),
      maxPrice: maxPrice.trim() === '' ? null : Number(maxPrice),
      storeIds,
      categoryIds,
    });
    onClose();
  };

  return (
    <>
      <div className="sheet-scrim" onClick={onClose} />
      <div className="sheet">
        <div style={{ width: 44, height: 5, background: 'var(--color-drag-handle)', borderRadius: 3, margin: '0 auto 14px' }} />
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 18 }}>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.filters.title}</h2>
          <button
            onClick={onClose}
            style={{ width: 30, height: 30, background: 'var(--color-border-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
          >
            <X size={14} strokeWidth={2.4} />
          </button>
        </div>

        <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 24 }}>
          <div>
            <div style={{ fontSize: 14, fontWeight: 800, marginBottom: 10 }}>{t.filters.priceLabel}</div>
            <div style={{ display: 'flex', gap: 10 }}>
              <input
                value={minPrice}
                onChange={(e) => setMinPrice(e.target.value.replace(/[^0-9]/g, ''))}
                placeholder={t.filters.priceFrom}
                inputMode="numeric"
                style={{ flex: 1, height: 48, borderRadius: 14, border: '1.5px solid var(--color-border)', background: 'var(--color-surface-alt)', padding: '0 14px', fontSize: 14, fontWeight: 700, color: 'var(--color-ink)' }}
              />
              <input
                value={maxPrice}
                onChange={(e) => setMaxPrice(e.target.value.replace(/[^0-9]/g, ''))}
                placeholder={t.filters.priceTo}
                inputMode="numeric"
                style={{ flex: 1, height: 48, borderRadius: 14, border: '1.5px solid var(--color-border)', background: 'var(--color-surface-alt)', padding: '0 14px', fontSize: 14, fontWeight: 700, color: 'var(--color-ink)' }}
              />
            </div>
          </div>

          <div>
            <div style={{ fontSize: 14, fontWeight: 800, marginBottom: 10 }}>{t.filters.categoryLabel}</div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              {PRODUCT_CATEGORIES.map((c) => (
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

        <div style={{ display: 'flex', gap: 10, paddingTop: 16 }}>
          <button onClick={handleReset} className="btn btn-secondary" style={{ flex: 1 }}>
            {t.filters.reset}
          </button>
          <button onClick={handleShowResults} className="btn btn-primary" style={{ flex: 2 }}>
            {t.filters.showResults}
          </button>
        </div>
      </div>
    </>
  );
}
