import { useEffect, useRef, useState } from 'react';
import type { LucideIcon } from 'lucide-react';

export interface BannerSlide {
  title: string;
  subtitle: string;
  gradient: string;
  Icon: LucideIcon;
  /** Where tapping the banner leads. */
  onClick?: () => void;
}

interface BannerCarouselProps {
  slides: BannerSlide[];
  intervalMs?: number;
  /** Holiday look: snow settles on the top edge now and then (seasonal.ts). */
  snowy?: boolean;
}

export function BannerCarousel({ slides, intervalMs = 4500, snowy = false }: BannerCarouselProps) {
  const trackRef = useRef<HTMLDivElement>(null);
  const [active, setActive] = useState(0);

  useEffect(() => {
    if (slides.length <= 1) return;
    const timer = setInterval(() => {
      const track = trackRef.current;
      if (!track) return;
      const next = (active + 1) % slides.length;
      track.scrollTo({ left: next * track.clientWidth, behavior: 'smooth' });
    }, intervalMs);
    return () => clearInterval(timer);
  }, [active, slides.length, intervalMs]);

  const handleScroll = () => {
    const track = trackRef.current;
    if (!track) return;
    const index = Math.round(track.scrollLeft / track.clientWidth);
    if (index !== active) setActive(index);
  };

  const goTo = (index: number) => {
    trackRef.current?.scrollTo({ left: index * trackRef.current.clientWidth, behavior: 'smooth' });
  };

  return (
    <div>
      <div className={snowy ? 'snow-capped' : undefined} data-snow-floor={snowy ? '' : undefined}>
      <div
        ref={trackRef}
        onScroll={handleScroll}
        className="no-scrollbar"
        style={{
          display: 'flex',
          overflowX: 'auto',
          scrollSnapType: 'x mandatory',
          borderRadius: 20,
          scrollbarWidth: 'none',
        }}
      >
        {slides.map((slide, i) => (
          <div
            key={i}
            role={slide.onClick ? 'button' : undefined}
            onClick={slide.onClick}
            style={{
              position: 'relative',
              flex: 'none',
              width: '100%',
              scrollSnapAlign: 'start',
              background: slide.gradient,
              borderRadius: 20,
              padding: '18px 20px',
              minHeight: 108,
              display: 'flex',
              flexDirection: 'column',
              justifyContent: 'center',
              overflow: 'hidden',
            }}
          >
            <div
              aria-hidden
              style={{
                position: 'absolute',
                top: -30,
                right: -26,
                width: 128,
                height: 128,
                borderRadius: '50%',
                background: 'rgba(255,255,255,0.10)',
              }}
            />
            <div
              aria-hidden
              style={{
                position: 'absolute',
                top: 14,
                right: 14,
                width: 52,
                height: 52,
                borderRadius: '50%',
                background: 'rgba(255,255,255,0.16)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                color: '#fff',
              }}
            >
              <slide.Icon size={26} strokeWidth={2} />
            </div>
            <div style={{ position: 'relative', maxWidth: '72%' }}>
              <div style={{ fontSize: 16, fontWeight: 900, color: '#fff', lineHeight: 1.25 }}>{slide.title}</div>
              <div style={{ fontSize: 13, fontWeight: 700, color: 'rgba(255,255,255,0.9)', marginTop: 4 }}>{slide.subtitle}</div>
            </div>
          </div>
        ))}
      </div>
      </div>
      {slides.length > 1 && (
        <div style={{ display: 'flex', justifyContent: 'center', gap: 5, marginTop: 8 }}>
          {slides.map((_, i) => (
            <button
              key={i}
              onClick={() => goTo(i)}
              aria-label={`slide-${i}`}
              style={{
                width: i === active ? 16 : 6,
                height: 6,
                borderRadius: 3,
                border: 'none',
                padding: 0,
                background: i === active ? 'var(--color-primary)' : 'var(--color-border-strong)',
                transition: 'width 0.2s ease',
              }}
            />
          ))}
        </div>
      )}
    </div>
  );
}
