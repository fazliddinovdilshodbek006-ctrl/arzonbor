interface LogoProps {
  size?: number;
}

export function LogoMark({ size = 120 }: LogoProps) {
  const iconSize = Math.round(size * 0.48);
  return (
    <div
      className="icon-tile"
      style={{ width: size, height: size, background: 'var(--color-primary)', borderRadius: size * 0.27 }}
    >
      <svg width={iconSize} height={iconSize} viewBox="0 0 24 24" fill="none" stroke="#fff" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round">
        <path d="M6 8h12l-1 12H7L6 8z" />
        <path d="M9 8a3 3 0 0 1 6 0" />
        <path d="M9.5 12.5l1.8 1.8L15 11" />
      </svg>
    </div>
  );
}
