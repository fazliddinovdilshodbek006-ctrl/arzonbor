import { useEffect, useRef, useState } from 'react';
import { Package } from 'lucide-react';
import type { ProductCategoryId } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { CATEGORY_ICONS } from './categoryIcons.js';

interface ProductImageProps {
  src: string | null;
  alt: string;
  isApproximate?: boolean;
  /** Picks the placeholder icon when there is no photo. */
  category?: ProductCategoryId;
  size?: number;
  /** Overrides `size` for width only — lets a card use a taller-than-wide photo. */
  width?: number;
  /** Overrides `size` for height only — lets a card use a taller-than-wide photo. */
  height?: number;
  radius?: number;
  /** Tapping the photo does this (e.g. open the product) instead of showing the sample-photo note. */
  onClick?: () => void;
  /** Drawn over the photo's top-right corner (the price-change mark). */
  corner?: React.ReactNode;
}


export function ProductImage({ src, alt, isApproximate, category, size = 96, width, height, radius = 12, onClick, corner }: ProductImageProps) {
  const { t } = useLanguage();
  const [tipOpen, setTipOpen] = useState(false);
  const [failed, setFailed] = useState(false);
  const wrapRef = useRef<HTMLDivElement>(null);
  const w = width ?? size;
  const h = height ?? size;
  const compact = w < 90;
  const badge = compact ? 18 : 24;
  const PlaceholderIcon = (category && CATEGORY_ICONS[category]) || Package;

  useEffect(() => {
    if (!tipOpen) return;
    const closeOnOutside = (e: MouseEvent) => {
      if (!wrapRef.current?.contains(e.target as Node)) setTipOpen(false);
    };
    document.addEventListener('click', closeOnOutside);
    const timer = setTimeout(() => setTipOpen(false), 4500);
    return () => {
      document.removeEventListener('click', closeOnOutside);
      clearTimeout(timer);
    };
  }, [tipOpen]);

  const toggleTip = (e: React.MouseEvent) => {
    e.stopPropagation();
    setTipOpen((v) => !v);
  };

  return (
    <div ref={wrapRef} style={{ position: 'relative', width: w, height: h, flex: 'none', background: 'var(--color-photo-bg)', borderRadius: radius, isolation: 'isolate' }}>
      {src && !failed ? (
        <img
          src={src}
          alt={alt}
          loading="lazy"
          onError={() => setFailed(true)}
          // Tapping the photo explains it (sample picture / price depends on grade).
          onClick={
            onClick
              ? (e) => {
                  e.stopPropagation();
                  onClick();
                }
              : toggleTip
          }
          // The whole product on a soft tile: white photo backgrounds blend into
          // it (multiply) instead of making bright white squares, and nothing is cropped.
          style={{ width: w, height: h, borderRadius: radius, objectFit: 'contain', display: 'block', mixBlendMode: 'multiply', padding: Math.round(Math.min(w, h) * 0.06), boxSizing: 'border-box' }}
        />
      ) : (
        <div
          role="img"
          aria-label={alt}
          className="photo-placeholder"
          onClick={onClick}
          style={{ width: w, height: h, borderRadius: radius }}
        >
          <PlaceholderIcon size={Math.round(Math.min(w, h) * 0.42)} strokeWidth={1.6} />
        </div>
      )}
      {isApproximate && (
        // The visible dot is small; the button around it is a comfortable 32px tap area.
        <button
          onClick={toggleTip}
          aria-label={t.search.variablePriceNote}
          className="approx-badge-hit"
          style={{ width: badge + (compact ? 10 : 16), height: badge + (compact ? 10 : 16) }}
        >
          <span className="approx-badge" style={{ width: badge, height: badge, fontSize: compact ? 11 : 14 }}>
            i
          </span>
        </button>
      )}
      {corner}
      {tipOpen && (
        <div
          onClick={(e) => e.stopPropagation()}
          className="photo-tip"
          // Never wider than a carousel card, or the scroller would cut it off.
          style={{ top: isApproximate ? badge + (compact ? 9 : 14) : 8, width: Math.max(150, Math.min(190, w)) }}
        >
          {isApproximate ? t.search.variablePriceNote : t.common.photoNote}
        </div>
      )}
    </div>
  );
}
