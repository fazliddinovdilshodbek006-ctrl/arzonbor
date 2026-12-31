import { ArrowDown, ArrowUp } from 'lucide-react';
import type { PriceChangeDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatPercent } from '../i18n/format.js';

/**
 * The small corner mark on a product photo (David, 16 Dec 2026): an arrow and
 * the percent, green when the price went down, red when it went up. Nothing
 * when the price never changed. The amounts and the day it is compared with
 * are on the big product card.
 *
 * On small photos (lists, cart) the mark is just the arrow in a dot: the
 * percent covered half of a 56px photo and ran into the "i" mark (design
 * review, 31 Dec 2026). Lists show the percent next to the price instead.
 */
export function PriceChangeCorner({ change, compact }: { change: PriceChangeDto | null | undefined; compact?: boolean }) {
  const { t, language } = useLanguage();
  if (!change) return null;
  const down = change.direction === 'down';
  const Arrow = down ? ArrowDown : ArrowUp;
  const pct = formatPercent(change.percent, language);
  return (
    <span
      className={`price-corner ${down ? 'price-corner-down' : 'price-corner-up'}${compact ? ' price-corner-compact' : ''}`}
      aria-label={`${down ? t.common.priceDownBadge : t.common.priceUpBadge} ${down ? '−' : '+'}${pct}%`}
    >
      <Arrow size={11} strokeWidth={3} />
      {!compact && <>{pct}%</>}
    </span>
  );
}

/** "↓ 37,5%" as a small coloured word, for list rows where the photo only shows the arrow. */
export function PriceChangeText({ change }: { change: PriceChangeDto | null | undefined }) {
  const { language } = useLanguage();
  if (!change) return null;
  const down = change.direction === 'down';
  return (
    <span style={{ fontWeight: 600, color: down ? 'var(--color-primary)' : 'var(--color-danger)', whiteSpace: 'nowrap' }}>
      {down ? '↓' : '↑'} {formatPercent(change.percent, language)}%
    </span>
  );
}
