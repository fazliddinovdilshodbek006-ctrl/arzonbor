import { useState } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { localizedProductName } from '../displayName.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatQuantityNumber, formatSum, isWeighedUnit, unitShortLabel } from '../i18n/format.js';
import { Sheet } from './Sheet.js';

const WEIGHED_PRESETS = [0.5, 1, 1.5, 2, 2.5, 3, 4, 5];
const PCS_PRESETS = [1, 2, 3, 4, 5, 6, 8, 10];

interface QuantitySheetProps {
  product: ProductWithFromPriceDto;
  value: number;
  onSave: (quantity: number) => void;
  onClose: () => void;
}

/** Quick amounts + a field for an exact one (e.g. 3,5 kg). */
export function QuantitySheet({ product, value, onSave, onClose }: QuantitySheetProps) {
  const { t, language } = useLanguage();
  const weighed = isWeighedUnit(product.unit);
  const unit = unitShortLabel(product.unit, t);
  const [text, setText] = useState(formatQuantityNumber(value, language));
  const [error, setError] = useState<string | null>(null);

  const parsed = Number(text.replace(',', '.').trim());
  const valid = Number.isFinite(parsed) && parsed > 0 && parsed <= 1000 && (weighed ? Number.isInteger(parsed * 2) : Number.isInteger(parsed));

  const save = (q: number) => {
    onSave(q);
    onClose();
  };

  const presets = weighed ? WEIGHED_PRESETS : PCS_PRESETS;

  return (
    <Sheet
      title={t.qty.sheetTitle}
      onClose={onClose}
      size="auto"
      footer={
        <button
          className="btn btn-primary"
          disabled={!valid}
          onClick={() => {
            if (!valid) {
              setError(weighed ? t.qty.invalidWeighed : t.qty.invalidPcs);
              return;
            }
            save(parsed);
          }}
        >
          {t.qty.save}
          {valid && product.fromPrice ? ` · ${formatSum(Math.round(product.fromPrice * parsed))} ${t.common.currency}` : ''}
        </button>
      }
    >
      <div style={{ fontSize: 14, fontWeight: 800 }}>{localizedProductName(product, language)}</div>
      <div style={{ fontSize: 12.5, color: 'var(--color-muted)', marginTop: 4 }}>{weighed ? t.qty.hintWeighed(unit) : t.qty.hintPcs}</div>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 8, marginTop: 14 }}>
        {presets.map((q) => {
          const active = q === value;
          return (
            <button key={q} className={`chip${active ? ' active' : ''}`} onClick={() => save(q)}>
              {formatQuantityNumber(q, language)}
              {weighed ? ` ${unit}` : ''}
            </button>
          );
        })}
      </div>

      <div style={{ fontSize: 13, fontWeight: 800, marginTop: 18, marginBottom: 8 }}>{t.qty.customLabel}</div>
      <div className="input-row">
        <input
          value={text}
          onChange={(e) => {
            setText(e.target.value.replace(/[^0-9.,]/g, ''));
            setError(null);
          }}
          inputMode="decimal"
          aria-label={t.qty.customLabel}
          className="text-input"
        />
        <span style={{ fontWeight: 800, color: 'var(--color-muted-dark)' }}>{unit}</span>
      </div>
      {(error || (!valid && text.trim() !== '')) && (
        <div style={{ fontSize: 12, color: 'var(--color-danger)', fontWeight: 700, marginTop: 6 }}>
          {weighed ? t.qty.invalidWeighed : t.qty.invalidPcs}
        </div>
      )}
    </Sheet>
  );
}
