import { useEffect, useRef } from 'react';

/**
 * Holiday snow over the whole app (seasonal.ts switches it on). Flakes of
 * different sizes fall at different speeds and sway a little, so near ones
 * pass quickly and far ones drift; a light wind turns now and then. Kept
 * sparse on purpose, never takes taps, pauses when the app is in the
 * background and is not drawn at all for people who turned motion off.
 */
interface Flake {
  x: number;
  y: number;
  r: number;
  speed: number;
  phase: number;
  sway: number;
  alpha: number;
}

const COUNT = 46;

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
    if (window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return;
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

    const flakes = Array.from({ length: COUNT }, () => makeFlake(w, h, true));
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
      ctx.clearRect(0, 0, w, h);
      for (const f of flakes) {
        f.y += f.speed * dt;
        f.x += (wind * (f.r / 3.6) + Math.cos(t * 0.8 + f.phase) * f.sway * 0.35) * dt;
        if (f.y > h + 6 || f.x < -10 || f.x > w + 10) Object.assign(f, makeFlake(w, h, false));
        const g = ctx.createRadialGradient(f.x, f.y, 0, f.x, f.y, f.r * 1.6);
        // On the light theme pure white vanishes against the page, so the flakes get a cool grey-blue edge.
        const core = dark ? `rgba(255,255,255,${f.alpha})` : `rgba(236,243,252,${f.alpha})`;
        const edge = dark ? 'rgba(255,255,255,0)' : 'rgba(150,172,200,0)';
        g.addColorStop(0, core);
        g.addColorStop(0.55, dark ? `rgba(255,255,255,${f.alpha * 0.6})` : `rgba(170,190,215,${f.alpha * 0.55})`);
        g.addColorStop(1, edge);
        ctx.fillStyle = g;
        ctx.beginPath();
        ctx.arc(f.x, f.y, f.r * 1.6, 0, Math.PI * 2);
        ctx.fill();
      }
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
