import { useState } from 'react';
import type { PriceStep, ProductPriceHistoryDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatDay, formatPercent, formatSum } from '../i18n/format.js';

const W = 320;
const H = 150;
const PAD_X = 30;
const TOP = 24;
const BOTTOM = 30;
const DAY = 86_400_000;

type Period = 7 | 30 | 0;
const PERIODS: Period[] = [7, 30, 0];

/**
 * Price history on the big product card, built only from real recorded
 * changes (David, 22 Dec 2026: no fake chart; a store shows only once its own
 * price has changed at least once).
 *
 * The card itself stays small (David, 22 Dec 2026: "eng keraklisini va oz
 * qilib"): a tiny line and the last change. The full chart, 7 days / 30 days /
 * all, per store, with every change listed, opens behind "Batafsil".
 */
export function PriceHistoryChart({ histories, unitSuffix }: { histories: ProductPriceHistoryDto[]; unitSuffix: string }) {
  const { t, language } = useLanguage();
  const [open, setOpen] = useState(false);
  const [picked, setPicked] = useState<string | null>(null);
  const [period, setPeriod] = useState<Period>(30);
  const usable = histories.filter((h) => h.steps.length >= 2);
  if (usable.length === 0) return null;
  // Default store: the one whose price changed most recently.
  const latest = [...usable].sort((a, b) => b.steps[b.steps.length - 1].startedAt.localeCompare(a.steps[a.steps.length - 1].startedAt))[0];
  const current = usable.find((h) => h.storeId === picked) ?? latest;
  const last = current.steps[current.steps.length - 1];
  const day = (iso: string) => formatDay(iso, t.common.dayMonth) ?? '';
  const color = (s: PriceStep) => (!s.change ? 'var(--color-muted)' : s.change.direction === 'down' ? 'var(--color-primary)' : 'var(--color-danger)');
  const changeText = (s: PriceStep) =>
    !s.change
      ? t.product.firstPrice
      : s.change.direction === 'down'
        ? t.common.priceDownBy(formatSum(s.change.amount), formatPercent(s.change.percent, language))
        : t.common.priceUpBy(formatSum(s.change.amount), formatPercent(s.change.percent, language));

  if (!open) {
    return (
      <>
        <div className="product-sheet-heading">{t.product.priceHistory}</div>
        <button className="product-sheet-list price-history-compact" onClick={() => setOpen(true)}>
          <Sparkline steps={current.steps.slice(-8)} color={color(last)} />
          <span style={{ flex: 1, minWidth: 0, textAlign: 'left' }}>
            <span style={{ display: 'block', fontSize: 12, fontWeight: 800, color: 'var(--color-muted-dark)' }}>
              {current.storeName} · {day(last.startedAt)}
            </span>
            <span style={{ display: 'block', fontSize: 13, fontWeight: 900, color: color(last) }}>{changeText(last)}</span>
          </span>
          <span style={{ flex: 'none', fontSize: 12, fontWeight: 800, color: 'var(--color-primary)' }}>{t.product.historyDetails}</span>
        </button>
      </>
    );
  }

  const steps = inPeriod(current.steps, period);

  return (
    <>
      <div className="product-sheet-heading" style={{ display: 'flex', alignItems: 'center' }}>
        <span style={{ flex: 1 }}>{t.product.priceHistory}</span>
        <button className="price-history-store" onClick={() => setOpen(false)}>
          {t.product.historyHide}
        </button>
      </div>
      <div className="price-history-stores">
        {PERIODS.map((p) => (
          <button key={p} className={`price-history-store${p === period ? ' active' : ''}`} onClick={() => setPeriod(p)}>
            {p === 0 ? t.product.periodAll : t.product.periodDays(p)}
          </button>
        ))}
      </div>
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
      {steps.length < 2 ? (
        <div className="product-sheet-list" style={{ padding: 12, fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
          {t.product.noChangeInPeriod(formatSum(last.amount))}
        </div>
      ) : (
        <>
          <div className="product-sheet-list" style={{ padding: '8px 8px 4px' }}>
            <StepChart steps={steps.slice(-8)} color={color} day={day} label={t.product.priceHistory} />
          </div>
          <div className="product-sheet-list" style={{ marginTop: 8 }}>
            {[...steps].reverse().map((s, i) => (
              <div key={s.startedAt + i} className="product-sheet-row" style={{ padding: '8px 0' }}>
                <div style={{ flex: 1, fontSize: 13, fontWeight: 700, color: 'var(--color-muted-dark)' }}>
                  {day(s.startedAt)}
                  {i === 0 && <span style={{ color: 'var(--color-muted)' }}> · {t.product.priceNow}</span>}
                </div>
                <div style={{ textAlign: 'right' }}>
                  <div style={{ fontSize: 14, fontWeight: 900 }}>
                    {formatSum(s.amount)} <span style={{ fontSize: 11, fontWeight: 700 }}>{t.common.currency}{unitSuffix}</span>
                  </div>
                  <div style={{ fontSize: 11, fontWeight: 800, color: color(s) }}>{changeText(s)}</div>
                </div>
              </div>
            ))}
          </div>
        </>
      )}
    </>
  );
}

/** Steps inside the last `days` days, starting with the price that held when the window opened. 0 = all. */
function inPeriod(steps: PriceStep[], days: Period): PriceStep[] {
  if (days === 0) return steps;
  const from = Date.now() - days * DAY;
  const firstIn = steps.findIndex((s) => new Date(s.startedAt).getTime() >= from);
  if (firstIn === -1) return steps.slice(-1);
  return firstIn > 0 ? steps.slice(firstIn - 1) : steps.slice(firstIn);
}

function Sparkline({ steps, color }: { steps: PriceStep[]; color: string }) {
  const w = 64, h = 28;
  const amounts = steps.map((s) => s.amount);
  const min = Math.min(...amounts), span = Math.max(...amounts) - min || 1;
  const x = (i: number) => 2 + (i * (w - 4)) / (steps.length - 1);
  const y = (a: number) => 3 + (1 - (a - min) / span) * (h - 6);
  // Each price holds until the next change: a step line, not a slope.
  const d = steps.map((s, i) => (i === 0 ? `M${x(0)},${y(s.amount)}` : `H${x(i)}V${y(s.amount)}`)).join('');
  return (
    <svg viewBox={`0 0 ${w} ${h}`} width={w} height={h} aria-hidden style={{ flex: 'none' }}>
      <path d={d} fill="none" style={{ stroke: color }} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function StepChart({ steps, color, day, label }: { steps: PriceStep[]; color: (s: PriceStep) => string; day: (iso: string) => string; label: string }) {
  const amounts = steps.map((s) => s.amount);
  const min = Math.min(...amounts);
  const span = Math.max(...amounts) - min || 1;
  const x = (i: number) => PAD_X + (i * (W - 2 * PAD_X)) / (steps.length - 1);
  const y = (a: number) => TOP + (1 - (a - min) / span) * (H - TOP - BOTTOM);
  return (
    <svg viewBox={`0 0 ${W} ${H}`} width="100%" role="img" aria-label={label} style={{ display: 'block' }}>
      <line x1={PAD_X - 14} x2={W - PAD_X + 14} y1={H - BOTTOM + 8} y2={H - BOTTOM + 8} style={{ stroke: 'var(--color-border-strong)' }} strokeWidth={1} />
      {steps.map((s, i) =>
        i === 0 ? null : (
          <g key={`seg-${i}`}>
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
  );
}
