import { ArrowDown, ArrowUp } from 'lucide-react';
import type { PriceChangeDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatPercent } from '../i18n/format.js';

/**
 * The small corner mark on a product photo (David, 16 Dec 2026): an arrow and
 * the percent, green when the price went down, red when it went up. Nothing
 * when the price never changed. The amounts and the day it is compared with
 * are on the big product card.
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
      <Arrow size={compact ? 9 : 11} strokeWidth={3} />
      {pct}%
    </span>
  );
}
