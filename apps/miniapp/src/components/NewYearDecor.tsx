/**
 * Quiet holiday touch for the Home header: a garland of small lights along
 * the bottom edge (the snow itself falls over the whole app, see Snowfall).
 * Purely decorative — it never takes taps.
 */

const BULBS = 18;

export function NewYearDecor() {
  return (
    <div className="ny-decor" aria-hidden>
      <div className="ny-garland">
        {Array.from({ length: BULBS }, (_, i) => (
          <span key={i} className={`ny-bulb ny-bulb-${i % 4}`} style={{ animationDelay: `${(i % 4) * 0.45}s` }} />
        ))}
      </div>
    </div>
  );
}
