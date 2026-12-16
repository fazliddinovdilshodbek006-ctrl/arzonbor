import { useState } from 'react';
import { averagePriceSteps, changePercent, type ProductPriceHistoryDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatDay, formatPercent, formatSum } from '../i18n/format.js';

/** The chart shows at most this many prices; the list under it shows them all. */
const CHART_STEPS = 6;
const W = 320;
const H = 150;
const PAD_X = 30;
const TOP = 24;
const BOTTOM = 30;

const AVERAGE = '__average';

/**
 * Price over time on the big product card (David, 16 Dec 2026): the average
 * across stores, or one store at a time, each price as a step on the chart
 * with its date, and under it how each new price moved against the one before
 * (so'm and %). The average view also shows where each store stands against
 * today's average. Shown only when some price has changed.
 */
export function PriceHistoryChart({ histories, unitSuffix }: { histories: ProductPriceHistoryDto[]; unitSuffix: string }) {
  const { t, language } = useLanguage();
  const [picked, setPicked] = useState<string | null>(null);
  const inStock = histories.filter((h) => h.inStock && h.steps.length > 0);
  const average: ProductPriceHistoryDto | null =
    inStock.length >= 2
      ? { storeId: AVERAGE, storeName: t.product.averagePrice, inStock: true, steps: averagePriceSteps(inStock.map((h) => h.steps)) }
      : null;
  const usable = [...(average ? [average] : []), ...histories.filter((h) => h.steps.length >= 2)].filter((h) => h.steps.length >= 2);
  if (usable.length === 0) return null;
  const current = usable.find((h) => h.storeId === picked) ?? usable[0];
  const avgNow = average?.steps[average.steps.length - 1]?.amount ?? null;

  const steps = current.steps.slice(-CHART_STEPS);
  const amounts = steps.map((s) => s.amount);
  const min = Math.min(...amounts);
  const max = Math.max(...amounts);
  const span = max - min || 1;
  const x = (i: number) => PAD_X + (i * (W - 2 * PAD_X)) / (steps.length - 1);
  const y = (a: number) => TOP + (1 - (a - min) / span) * (H - TOP - BOTTOM);
  const color = (s: (typeof steps)[number]) =>
    !s.change ? 'var(--color-muted)' : s.change.direction === 'down' ? 'var(--color-primary)' : 'var(--color-danger)';
  const day = (iso: string) => formatDay(iso, t.common.dayMonth) ?? '';

  return (
    <>
      <div className="product-sheet-heading">{t.product.priceHistory}</div>
      {usable.length > 1 && (
        <div className="price-history-stores">
          {usable.map((h) => (
            <button
              key={h.storeId}
              className={`price-history-store${h.storeId === current.storeId ? ' active' : ''}`}
              onClick={() => setPicked(h.storeId)}
            >
              {h.storeName}
            </button>
          ))}
        </div>
      )}
      <div className="product-sheet-list" style={{ padding: '8px 8px 4px' }}>
        <svg viewBox={`0 0 ${W} ${H}`} width="100%" role="img" aria-label={t.product.priceHistory} style={{ display: 'block' }}>
          <line x1={PAD_X - 14} x2={W - PAD_X + 14} y1={H - BOTTOM + 8} y2={H - BOTTOM + 8} style={{ stroke: 'var(--color-border-strong)' }} strokeWidth={1} />
          {steps.map((s, i) =>
            i === 0 ? null : (
              <g key={`seg-${i}`}>
                {/* The old price runs on until the change, then the line moves to the new price. */}
                <line x1={x(i - 1)} x2={x(i)} y1={y(steps[i - 1].amount)} y2={y(steps[i - 1].amount)} style={{ stroke: 'var(--color-muted)' }} strokeWidth={2} strokeLinecap="round" />
                <line x1={x(i)} x2={x(i)} y1={y(steps[i - 1].amount)} y2={y(s.amount)} style={{ stroke: color(s) }} strokeWidth={2.5} strokeLinecap="round" />
              </g>
            ),
          )}
          {steps.map((s, i) => (
            <g key={`pt-${i}`}>
              <circle cx={x(i)} cy={y(s.amount)} r={4} style={{ fill: color(s), stroke: 'var(--color-surface)' }} strokeWidth={1.5} />
              <text x={x(i)} y={y(s.amount) - 9} textAnchor="middle" fontSize={10} fontWeight={800} style={{ fill: 'var(--color-ink)' }}>
                {formatSum(s.amount)}
              </text>
              <text x={x(i)} y={H - 6} textAnchor="middle" fontSize={9} fontWeight={700} style={{ fill: 'var(--color-muted)' }}>
                {day(s.startedAt)}
              </text>
            </g>
          ))}
        </svg>
      </div>
      <div className="product-sheet-list" style={{ marginTop: 8 }}>
        {[...current.steps].reverse().map((s, i) => (
          <div key={s.startedAt + i} className="product-sheet-row" style={{ padding: '8px 0' }}>
            <div style={{ flex: 1, fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
              {day(s.startedAt)}
              {i === 0 && <span style={{ color: 'var(--color-muted)' }}> · {t.product.priceNow}</span>}
            </div>
            <div style={{ textAlign: 'right' }}>
              <div style={{ fontSize: 14, fontWeight: 900 }}>
                {formatSum(s.amount)} <span style={{ fontSize: 11, fontWeight: 700 }}>{t.common.currency}{unitSuffix}</span>
              </div>
              <div style={{ fontSize: 11, fontWeight: 800, color: color(s) }}>
                {!s.change
                  ? t.product.firstPrice
                  : s.change.direction === 'down'
                    ? t.common.priceDownBy(formatSum(s.change.amount), formatPercent(s.change.percent, language))
                    : t.common.priceUpBy(formatSum(s.change.amount), formatPercent(s.change.percent, language))}
              </div>
            </div>
          </div>
        ))}
      </div>
      {current.storeId === AVERAGE && avgNow && (
        <>
          <div style={{ fontSize: 13, fontWeight: 900, margin: '12px 2px 6px' }}>{t.product.storesNow}</div>
          <div className="product-sheet-list">
            {inStock
              .map((h) => ({ h, now: h.steps[h.steps.length - 1].amount }))
              .sort((a, b) => a.now - b.now)
              .map(({ h, now }) => {
                const pct = formatPercent(changePercent(avgNow, now), language);
                const tone = now < avgNow ? 'var(--color-primary)' : now > avgNow ? 'var(--color-danger)' : 'var(--color-muted)';
                return (
                  <div key={h.storeId} className="product-sheet-row" style={{ padding: '8px 0' }}>
                    <div style={{ flex: 1, minWidth: 0, fontSize: 13, fontWeight: 800, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{h.storeName}</div>
                    <div style={{ textAlign: 'right' }}>
                      <div style={{ fontSize: 14, fontWeight: 900 }}>
                        {formatSum(now)} <span style={{ fontSize: 11, fontWeight: 700 }}>{t.common.currency}{unitSuffix}</span>
                      </div>
                      <div style={{ fontSize: 11, fontWeight: 800, color: tone }}>
                        {now < avgNow ? t.product.belowAverage(pct) : now > avgNow ? t.product.aboveAverage(pct) : t.product.atAverage}
                      </div>
                    </div>
                  </div>
                );
              })}
          </div>
        </>
      )}
    </>
  );
}
