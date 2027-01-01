import { useState } from 'react';
import { useLanguage } from '../i18n/LanguageContext.js';

/**
 * The "i" mark as a small inline dot beside a price, for rows whose photo is
 * too small to carry it (cart): on a 52px photo the dot covered the product.
 * Tapping it shows the same note as the photo badge.
 */
export function VariesMark() {
  const { t } = useLanguage();
  const [open, setOpen] = useState(false);
  return (
    <span style={{ position: 'relative', display: 'inline-flex', verticalAlign: 'middle', marginLeft: 6 }}>
      <button
        type="button"
        aria-label={t.search.variablePriceNote}
        onClick={(e) => {
          e.stopPropagation();
          setOpen((o) => !o);
        }}
        className="varies-mark"
      >
        i
      </button>
      {open && (
        <span className="photo-tip" style={{ top: 22, left: -60, width: 190, whiteSpace: 'normal' }} onClick={(e) => e.stopPropagation()}>
          {t.search.variablePriceNote}
        </span>
      )}
    </span>
  );
}
