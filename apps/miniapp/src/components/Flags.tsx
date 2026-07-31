interface FlagProps {
  width?: number;
  height?: number;
}

const flagStyle = { borderRadius: 3, boxShadow: '0 0 0 1px rgba(0,0,0,.12)' };

export function UzbekistanFlag({ width = 30, height = 20 }: FlagProps) {
  return (
    <svg width={width} height={height} viewBox="0 0 30 20" style={flagStyle}>
      <rect width="30" height="20" fill="#fff" />
      <rect width="30" height="6.2" fill="#0099B5" />
      <rect y="13.8" width="30" height="6.2" fill="#1EB53A" />
      <rect y="6.2" width="30" height="1" fill="#CE1126" />
      <rect y="12.8" width="30" height="1" fill="#CE1126" />
      <circle cx="5.4" cy="3.1" r="2.1" fill="#fff" />
      <circle cx="6.35" cy="3.1" r="1.75" fill="#0099B5" />
      <g fill="#fff">
        {[10.4, 12, 13.6, 15.2, 16.8].map((cx) => (
          <circle key={`a-${cx}`} cx={cx} cy={cx % 2 === 0 ? 1.05 : 1.4} r="0.42" />
        ))}
        {[10.4, 12, 13.6, 15.2, 16.8].map((cx) => (
          <circle key={`b-${cx}`} cx={cx} cy={cx % 2 === 0 ? 3.75 : 3.4} r="0.42" />
        ))}
        <circle cx="18.3" cy="2.2" r="0.42" />
        <circle cx="9" cy="2.2" r="0.42" />
      </g>
    </svg>
  );
}

export function RussiaFlag({ width = 30, height = 20 }: FlagProps) {
  return (
    <svg width={width} height={height} viewBox="0 0 30 20" style={flagStyle}>
      <rect width="30" height="20" fill="#fff" />
      <rect y="6.7" width="30" height="6.6" fill="#0039A6" />
      <rect y="13.3" width="30" height="6.7" fill="#D52B1E" />
    </svg>
  );
}

export function UkFlag({ width = 30, height = 20 }: FlagProps) {
  return (
    <svg width={width} height={height} viewBox="0 0 30 20" style={flagStyle}>
      <rect width="30" height="20" fill="#00247D" />
      <path d="M0 0L30 20M30 0L0 20" stroke="#fff" strokeWidth="3.4" />
      <path d="M0 0L13 9M30 0L17 9M0 20L13 11M30 20L17 11" stroke="#CF142B" strokeWidth="1.6" />
      <rect x="12" width="6" height="20" fill="#fff" />
      <rect y="7" width="30" height="6" fill="#fff" />
      <rect x="13.2" width="3.6" height="20" fill="#CF142B" />
      <rect y="8.2" width="30" height="3.6" fill="#CF142B" />
    </svg>
  );
}
