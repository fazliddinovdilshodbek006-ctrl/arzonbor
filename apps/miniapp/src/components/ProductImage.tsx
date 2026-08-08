import { useEffect, useRef, useState } from 'react';
import { TriangleAlert } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';

interface ProductImageProps {
  src: string | null;
  alt: string;
  isApproximate?: boolean;
  size?: number;
  radius?: number;
}

export function ProductImage({ src, alt, isApproximate, size = 96, radius = 12 }: ProductImageProps) {
  const { t } = useLanguage();
  const [tipOpen, setTipOpen] = useState(false);
  const wrapRef = useRef<HTMLDivElement>(null);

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
    <div ref={wrapRef} style={{ position: 'relative', width: size, height: size, flex: 'none' }}>
      {src ? (
        <img
          src={src}
          alt={alt}
          style={{ width: size, height: size, borderRadius: radius, objectFit: 'cover', display: 'block' }}
        />
      ) : (
        <div style={{ width: size, height: size, borderRadius: radius, background: 'var(--color-border-alt)' }} />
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
              bottom: -3,
              right: -3,
              width: 17,
              height: 17,
              borderRadius: '50%',
              background: '#F0A73D',
              border: '1.5px solid var(--color-surface)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              padding: 0,
              boxShadow: '0 1px 3px rgba(0,0,0,0.18)',
            }}
          >
            <TriangleAlert size={9.5} color="#fff" strokeWidth={2.8} />
          </button>
          {tipOpen && (
            <div
              onClick={(e) => e.stopPropagation()}
              style={{
                position: 'absolute',
                bottom: size + 8,
                right: -8,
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
              {t.common.approximateNote}
              <div
                style={{
                  position: 'absolute',
                  bottom: -5,
                  right: 12,
                  width: 10,
                  height: 10,
                  background: '#2B2D30',
                  transform: 'rotate(45deg)',
                }}
              />
            </div>
          )}
        </>
      )}
    </div>
  );
}
