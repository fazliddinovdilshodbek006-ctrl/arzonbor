interface LogoProps {
  size?: number;
}

/** The app icon: "bor." with the gold "arzon" price tag above it (files in public/brand). */
export function LogoMark({ size = 120 }: LogoProps) {
  return <img src="/brand/belgi-ilova.svg" width={size} height={size} alt="ArzonBor" style={{ display: 'block', borderRadius: size * 0.23 }} />;
}

/** The full logo: gold "arzon" tag over "bor.". Day and night versions follow the app theme. */
export function BrandLogo({ height = 96 }: { height?: number }) {
  return (
    <span className="brand-logo" style={{ height }}>
      <img className="brand-logo-day" src="/brand/logo-kunduzgi.svg" height={height} alt="ArzonBor" />
      <img className="brand-logo-night" src="/brand/logo-tungi.svg" height={height} alt="ArzonBor" />
    </span>
  );
}
