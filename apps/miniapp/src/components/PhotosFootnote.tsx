import { useState, type CSSProperties } from 'react';
import { Info } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';

/**
 * Quiet reminder under product lists that photos are samples: one short line,
 * the whole note on a tap (three grey lines under every list were clutter).
 */
export function PhotosFootnote({ style }: { style?: CSSProperties }) {
  const { t } = useLanguage();
  const [open, setOpen] = useState(false);
  return (
    <button
      onClick={() => setOpen((v) => !v)}
      aria-expanded={open}
      style={{ display: 'flex', alignItems: 'flex-start', gap: 6, padding: '4px 2px', border: 'none', background: 'none', textAlign: 'left', width: '100%', ...style }}
    >
      <Info size={13} color="var(--color-muted)" style={{ flex: 'none', marginTop: 1 }} />
      <span
        style={{
          fontSize: 12,
          lineHeight: 1.45,
          color: 'var(--color-muted)',
          fontWeight: 500,
          ...(open ? {} : { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }),
        }}
      >
        {t.common.photosFootnote}
      </span>
    </button>
  );
}
