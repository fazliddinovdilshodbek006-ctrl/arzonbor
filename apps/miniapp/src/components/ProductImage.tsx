import { useEffect, useRef, useState } from 'react';
import { TriangleAlert } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';

interface ProductImageProps {
  src: string | null;
  alt: string;
  isApproximate?: boolean;
  size?: number;
  /** Overrides `size` for width only — lets a card use a taller-than-wide photo. */
  width?: number;
  /** Overrides `size` for height only — lets a card use a taller-than-wide photo. */
  height?: number;
  radius?: number;
}

const BADGE_LIGHT_BG = '#FFF7EA';
const BADGE_LIGHT_BORDER = '#F3CD8C';
const BADGE_LIGHT_TEXT = '#92400E';

export function ProductImage({ src, alt, isApproximate, size = 96, width, height, radius = 12 }: ProductImageProps) {
  const { t } = useLanguage();
  const [tipOpen, setTipOpen] = useState(false);
  const wrapRef = useRef<HTMLDivElement>(null);
  const w = width ?? size;
  const h = height ?? size;
  const compact = w < 90;

  useEffect(() => {
    if (!tipOpen) return;
    const closeOnOutside = (e: MouseEvent) => {
      if (!wrapRef.current?.contains(e.target as Node)) setTipOpen(false);
    };
    document.addEventListener('click', closeOnOutside);
    const timer = setTimeout(() => setTipOpen(false), 3000);
    return () => {
      document.removeEventListener('click', closeOnOutside);
      clearTimeout(timer);
    };
  }, [tipOpen]);

  return (
    <div ref={wrapRef} style={{ position: 'relative', width: w, height: h, flex: 'none' }}>
      {src ? (
        <img
          src={src}
          alt={alt}
          // Packaged goods: tapping the photo explains it's a sample picture.
          onClick={
            isApproximate
              ? undefined
              : (e) => {
                  e.stopPropagation();
                  setTipOpen((v) => !v);
                }
          }
          style={{ width: w, height: h, borderRadius: radius, objectFit: 'cover', display: 'block' }}
        />
      ) : (
        <div style={{ width: w, height: h, borderRadius: radius, background: 'var(--color-border-alt)' }} />
      )}
      {isApproximate && (
        <>
          <button
            onClick={(e) => {
              e.stopPropagation();
              setTipOpen((v) => !v);
            }}
            style={{
              position: 'absolute',
              top: 6,
              left: 6,
              display: 'flex',
              alignItems: 'center',
              gap: 3,
              height: compact ? 18 : 20,
              padding: compact ? 0 : '0 7px 0 5px',
              width: compact ? 18 : undefined,
              justifyContent: 'center',
              borderRadius: compact ? '50%' : 999,
              background: BADGE_LIGHT_BG,
              border: `1px solid ${BADGE_LIGHT_BORDER}`,
              boxShadow: '0 1px 3px rgba(0,0,0,0.15)',
            }}
          >
            <TriangleAlert size={compact ? 10 : 11} color={BADGE_LIGHT_TEXT} strokeWidth={2.6} />
            {!compact && (
              <span style={{ fontSize: 10, fontWeight: 800, color: BADGE_LIGHT_TEXT, whiteSpace: 'nowrap' }}>
                {t.common.approximateBadge}
              </span>
            )}
          </button>
        </>
      )}
      {tipOpen && (
        <div
          onClick={(e) => e.stopPropagation()}
          style={{
            position: 'absolute',
            top: compact ? 24 : 28,
            left: 0,
            width: 168,
            background: '#2B2D30',
            color: '#fff',
            fontSize: 11,
            fontWeight: 700,
            lineHeight: 1.35,
            borderRadius: 10,
            padding: '8px 10px',
            zIndex: 5,
            boxShadow: '0 4px 14px rgba(0,0,0,0.22)',
          }}
        >
          {isApproximate ? t.common.approximateNote : t.common.photoNote}
          <div
            style={{
              position: 'absolute',
              top: -5,
              left: 12,
              width: 10,
              height: 10,
              background: '#2B2D30',
              transform: 'rotate(45deg)',
            }}
          />
        </div>
      )}
    </div>
  );
}
