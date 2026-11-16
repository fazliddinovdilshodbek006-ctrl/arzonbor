import type { CSSProperties } from 'react';
import { Info } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';

/** Quiet one-line reminder under product lists that photos are samples. */
export function PhotosFootnote({ style }: { style?: CSSProperties }) {
  const { t } = useLanguage();
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', gap: 6, padding: '0 2px', ...style }}>
      <Info size={12} color="var(--color-muted)" style={{ flex: 'none', marginTop: 2 }} />
      <span style={{ fontSize: 11, lineHeight: 1.45, color: 'var(--color-muted)', fontWeight: 600 }}>{t.common.photosFootnote}</span>
    </div>
  );
}
