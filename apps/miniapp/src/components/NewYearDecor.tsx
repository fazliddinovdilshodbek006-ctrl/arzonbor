/**
 * Quiet holiday touch for the Home header: a few snowflakes drifting down and
 * a garland of small lights along the bottom edge. Purely decorative — it
 * never takes taps and stands still for people who turned motion off.
 */
const FLAKES = Array.from({ length: 14 }, (_, i) => ({
  left: (i * 37 + 11) % 100,
  delay: -((i * 1.7) % 9),
  duration: 7 + ((i * 3) % 6),
  size: 3 + (i % 3) * 1.5,
}));

const BULBS = 18;

export function NewYearDecor() {
  return (
    <div className="ny-decor" aria-hidden>
      {FLAKES.map((f, i) => (
        <span
          key={i}
          className="ny-flake"
          style={{ left: `${f.left}%`, width: f.size, height: f.size, animationDelay: `${f.delay}s`, animationDuration: `${f.duration}s` }}
        />
      ))}
      <div className="ny-garland">
        {Array.from({ length: BULBS }, (_, i) => (
          <span key={i} className={`ny-bulb ny-bulb-${i % 4}`} style={{ animationDelay: `${(i % 4) * 0.45}s` }} />
        ))}
      </div>
    </div>
  );
}
