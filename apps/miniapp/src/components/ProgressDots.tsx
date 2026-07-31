export function ProgressDots({ total, activeIndex }: { total: number; activeIndex: number }) {
  return (
    <div className="progress-dots">
      {Array.from({ length: total }).map((_, i) => (
        <div key={i} className={`progress-dot${i === activeIndex ? ' active' : ''}`} />
      ))}
    </div>
  );
}
