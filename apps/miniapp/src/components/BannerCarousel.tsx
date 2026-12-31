import { useEffect, useRef, useState } from 'react';
import type { LucideIcon } from 'lucide-react';

export interface BannerSlide {
  title: string;
  subtitle: string;
  /** Card colour (a CSS colour or var). */
  background: string;
  /** Text and icon colour on that card. */
  color: string;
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

/**
 * One banner at a time, moved by a swipe or every few seconds.
 *
 * It slides the row with a transform instead of scrolling it: on some
 * Android phones in Telegram the scroll stopped between two slides and
 * showed half of each (David's screenshots, 31 Dec 2026).
 */
export function BannerCarousel({ slides, intervalMs = 5000, snowy = false }: BannerCarouselProps) {
  const [active, setActive] = useState(0);
  const [paused, setPaused] = useState(false);
  const [dragX, setDragX] = useState(0);
  const touch = useRef<{ x: number; y: number; moved: boolean } | null>(null);
  const count = slides.length;
  const index = Math.min(active, count - 1);

  useEffect(() => {
    if (count <= 1 || paused) return;
    if (window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return;
    const timer = setInterval(() => setActive((a) => (a + 1) % count), intervalMs);
    return () => clearInterval(timer);
  }, [count, paused, intervalMs]);

  const onTouchStart = (e: React.TouchEvent) => {
    const t = e.touches[0];
    touch.current = { x: t.clientX, y: t.clientY, moved: false };
    setPaused(true);
  };
  const onTouchMove = (e: React.TouchEvent) => {
    const start = touch.current;
    if (!start) return;
    const t = e.touches[0];
    const dx = t.clientX - start.x;
    if (!start.moved && Math.abs(dx) < Math.abs(t.clientY - start.y)) return;
    start.moved = start.moved || Math.abs(dx) > 6;
    setDragX(dx);
  };
  const onTouchEnd = () => {
    if (touch.current?.moved) {
      if (dragX < -40) setActive((a) => Math.min(a + 1, count - 1));
      else if (dragX > 40) setActive((a) => Math.max(a - 1, 0));
    }
    setDragX(0);
    setPaused(false);
    // Keep the flag a moment so the tap that ended a swipe doesn't open the banner.
    setTimeout(() => (touch.current = null), 50);
  };

  return (
    <div>
      <div className={snowy ? 'snow-capped' : undefined} data-snow-floor={snowy ? '' : undefined}>
        <div
          style={{ overflow: 'hidden', borderRadius: 18 }}
          onTouchStart={onTouchStart}
          onTouchMove={onTouchMove}
          onTouchEnd={onTouchEnd}
          onTouchCancel={onTouchEnd}
        >
          <div
            style={{
              display: 'flex',
              transform: `translateX(calc(${-index * 100}% + ${dragX}px))`,
              transition: dragX ? 'none' : 'transform 0.4s cubic-bezier(.2,.7,.2,1)',
            }}
          >
            {slides.map((slide, i) => (
              <button
                key={i}
                type="button"
                tabIndex={i === index ? 0 : -1}
                aria-hidden={i !== index}
                onClick={() => {
                  if (touch.current?.moved) return;
                  slide.onClick?.();
                }}
                style={{
                  flex: 'none',
                  width: '100%',
                  minHeight: 92,
                  padding: '16px 18px',
                  border: 'none',
                  borderRadius: 18,
                  background: slide.background,
                  color: slide.color,
                  display: 'flex',
                  alignItems: 'center',
                  gap: 14,
                  textAlign: 'left',
                }}
              >
                <span style={{ flex: 1, minWidth: 0 }}>
                  <span style={{ display: 'block', fontSize: 16, fontWeight: 700, lineHeight: 1.25, letterSpacing: '-0.01em' }}>{slide.title}</span>
                  <span style={{ display: 'block', fontSize: 13, fontWeight: 500, lineHeight: 1.4, marginTop: 4, opacity: 0.85 }}>{slide.subtitle}</span>
                </span>
                <span
                  aria-hidden
                  style={{ flex: 'none', width: 44, height: 44, borderRadius: '50%', background: 'rgba(127, 127, 127, 0.16)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
                >
                  <slide.Icon size={22} strokeWidth={2} />
                </span>
              </button>
            ))}
          </div>
        </div>
      </div>
      {count > 1 && (
        <div style={{ display: 'flex', justifyContent: 'center', gap: 2, marginTop: 4 }}>
          {slides.map((_, i) => (
            // A 24px tap area around a small dot.
            <button
              key={i}
              onClick={() => setActive(i)}
              aria-label={`${i + 1} / ${count}`}
              aria-current={i === index}
              style={{ width: 24, height: 20, border: 'none', padding: 0, background: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
            >
              <span
                style={{
                  width: i === index ? 14 : 5,
                  height: 5,
                  borderRadius: 3,
                  background: i === index ? 'var(--color-muted-dark)' : 'var(--color-border-strong)',
                  transition: 'width 0.2s ease',
                }}
              />
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
