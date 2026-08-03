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
  return (
    <div style={{ position: 'relative', width: size, height: size, flex: 'none' }}>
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
        <div
          title={t.common.approximateNote}
          style={{
            position: 'absolute',
            bottom: -4,
            right: -4,
            width: 20,
            height: 20,
            borderRadius: '50%',
            background: '#F5A623',
            border: '2px solid var(--color-surface)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <TriangleAlert size={11} color="#fff" strokeWidth={2.6} />
        </div>
      )}
    </div>
  );
}
