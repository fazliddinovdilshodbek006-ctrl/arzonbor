import { Store } from 'lucide-react';

/**
 * Each store's own logo (files in public/store-logos, made from the logos the
 * stores use on Instagram; sources in the project's dokon-logolar folder).
 * Branches share their brand's logo. A store without a logo keeps the plain
 * shop icon.
 */
const LOGO_KEYS: [prefix: string, file: string][] = [
  ['anora', 'anora'],
  ['best-market', 'best-market'],
  ['bisyor', 'bisyor'],
  ['rayhon', 'rayhon'],
  ['roshen', 'roshen'],
  ['vodiy-market', 'vodiy-market'],
  ['zelen', 'zelen'],
];

export function storeLogoUrl(storeId: string | null | undefined): string | null {
  if (!storeId) return null;
  const hit = LOGO_KEYS.find(([prefix]) => storeId === prefix || storeId.startsWith(`${prefix}-`));
  return hit ? `/store-logos/${hit[1]}.webp` : null;
}

export function StoreLogo({ storeId, size = 40 }: { storeId: string | null | undefined; size?: number }) {
  const url = storeLogoUrl(storeId);
  if (!url) {
    return (
      <div className="icon-tile" style={{ width: size, height: size, borderRadius: Math.round(size * 0.3), flex: 'none' }}>
        <Store size={Math.round(size * 0.46)} />
      </div>
    );
  }
  return <img className="store-logo" src={url} alt="" width={size} height={size} loading="lazy" style={{ width: size, height: size }} />;
}
