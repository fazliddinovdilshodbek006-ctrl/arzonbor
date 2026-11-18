interface LogoProps {
  size?: number;
}

export function LogoMark({ size = 120 }: LogoProps) {
  const iconSize = Math.round(size * 0.52);
  return (
    <div
      className="icon-tile"
      style={{ width: size, height: size, background: 'var(--color-primary)', borderRadius: size * 0.27 }}
    >
      {/* Basket outline (white) with an amber coin dropping into it — "arzon" (cheap) + "xarid" (shopping). */}
      <svg width={iconSize} height={iconSize} viewBox="0 0 24 24" fill="none">
        <path d="M7.3 11.8C7.3 8.2 9.9 6 13 6" stroke="#fff" strokeWidth="1.7" strokeLinecap="round" />
        <path d="M4.8 11.8h13.4l-1.35 8.3a1.4 1.4 0 0 1-1.4 1.2H7.55a1.4 1.4 0 0 1-1.4-1.2L4.8 11.8z" stroke="#fff" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" />
        <path d="M7.6 14.6l.65 5.4M14.9 14.6l-.65 5.4" stroke="#fff" strokeWidth="1.4" strokeLinecap="round" />
        <circle cx="13.2" cy="8.6" r="3.1" fill="var(--color-amber)" stroke="var(--color-primary)" strokeWidth="1" />
      </svg>
    </div>
  );
}
