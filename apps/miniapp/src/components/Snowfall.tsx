import { useEffect, useRef } from 'react';

/**
 * Holiday snow at the top of each page (seasonal.ts switches it on). It falls
 * only down to the "snow floor": the bottom of the Home banners
 * ([data-snow-floor]), or the bottom of the page header elsewhere, and a
 * flake that reaches it is gone (it has settled), so nothing falls over the
 * product lists. Flakes of different sizes fall at different speeds and sway
 * a little; a light wind turns now and then. Never takes taps, pauses when
 * the app is in the background, and falls slower and thinner for people who
 * turned motion off (Android's battery saver does that too).
 */

/** Where the snow stops on the current screen, in px from the top of the window. */
function snowFloor(): number {
  const banner = document.querySelector('[data-snow-floor]');
  if (banner) {
    const r = banner.getBoundingClientRect();
    if (r.bottom > 0) return r.bottom;
  }
  const header = document.querySelector('.top-header, .page-header');
  if (header) {
    const r = header.getBoundingClientRect();
    if (r.bottom > 0) return r.bottom;
  }
  return 0;
}
interface Flake {
  x: number;
  y: number;
  r: number;
  speed: number;
  phase: number;
  sway: number;
  alpha: number;
}

const COUNT = 40;

function makeFlake(w: number, h: number, anywhere: boolean): Flake {
  const r = 0.8 + Math.random() ** 2 * 2.8; // mostly small, a few big near ones
  return {
    x: Math.random() * w,
    y: anywhere ? Math.random() * h : -8 - Math.random() * 40,
    r,
    speed: 14 + r * 13, // px per second: bigger = nearer = faster
    phase: Math.random() * Math.PI * 2,
    sway: 6 + Math.random() * 14,
    alpha: 0.45 + Math.random() * 0.45,
  };
}

export function Snowfall() {
  const ref = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const calm = window.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false;
    const canvas = ref.current;
    const ctx = canvas?.getContext('2d');
    if (!canvas || !ctx) return;

    let w = 0;
    let h = 0;
    const resize = () => {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      w = window.innerWidth;
      h = window.innerHeight;
      canvas.width = Math.round(w * dpr);
      canvas.height = Math.round(h * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };
    resize();
    window.addEventListener('resize', resize);

    const flakes = Array.from({ length: calm ? 16 : COUNT }, () => makeFlake(w, Math.max(snowFloor(), 1), true));
    const pace = calm ? 0.45 : 1;
    let wind = 0;
    let windTarget = 0;
    let last = performance.now();
    let raf = 0;
    let t = 0;

    const frame = (now: number) => {
      const dt = Math.min((now - last) / 1000, 0.05);
      last = now;
      t += dt;
      if (Math.random() < dt / 6) windTarget = (Math.random() - 0.5) * 24;
      wind += (windTarget - wind) * dt * 0.4;

      const dark = document.documentElement.getAttribute('data-theme') === 'dark';
      const floor = Math.min(snowFloor(), h);
      ctx.clearRect(0, 0, w, h);
      if (floor <= 0) {
        raf = requestAnimationFrame(frame);
        return;
      }
      ctx.save();
      ctx.beginPath();
      ctx.rect(0, 0, w, floor);
      ctx.clip();
      for (const f of flakes) {
        f.y += f.speed * pace * dt;
        f.x += (wind * (f.r / 3.6) + Math.cos(t * 0.8 + f.phase) * f.sway * 0.35) * pace * dt;
        // Reached the banner (or the header's edge): it settles there and a new one starts at the top.
        if (f.y > floor - f.r || f.x < -10 || f.x > w + 10) Object.assign(f, makeFlake(w, floor, false));
        const g = ctx.createRadialGradient(f.x, f.y, 0, f.x, f.y, f.r * 1.6);
        // On the light theme pure white vanishes against the page, so the flakes get a cool grey-blue edge.
        const core = dark ? `rgba(255,255,255,${f.alpha})` : `rgba(228,237,250,${f.alpha})`;
        const edge = dark ? 'rgba(255,255,255,0)' : 'rgba(150,172,200,0)';
        g.addColorStop(0, core);
        g.addColorStop(0.55, dark ? `rgba(255,255,255,${f.alpha * 0.6})` : `rgba(140,165,200,${f.alpha * 0.7})`);
        g.addColorStop(1, edge);
        ctx.fillStyle = g;
        ctx.beginPath();
        ctx.arc(f.x, f.y, f.r * 1.6, 0, Math.PI * 2);
        ctx.fill();
      }
      ctx.restore();
      raf = requestAnimationFrame(frame);
    };

    const start = () => {
      cancelAnimationFrame(raf);
      last = performance.now();
      raf = requestAnimationFrame(frame);
    };
    const onVisibility = () => (document.hidden ? cancelAnimationFrame(raf) : start());
    document.addEventListener('visibilitychange', onVisibility);
    start();

    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener('resize', resize);
      document.removeEventListener('visibilitychange', onVisibility);
    };
  }, []);

  return <canvas ref={ref} className="snowfall" aria-hidden />;
}
