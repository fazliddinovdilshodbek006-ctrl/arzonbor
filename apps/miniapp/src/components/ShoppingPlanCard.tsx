import { MapPin } from 'lucide-react';
import type { StoreDto } from '@arzonbor/shared';
import type { PlanResult, ShoppingPlan } from '../shoppingPlan.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatQuantityNumber, formatSum } from '../i18n/format.js';
import { distanceKm, type Coords } from '../state/LocationContext.js';
import { StoreLogo } from '../components/StoreLogo.js';

const fmtKm = (km: number) => (km < 10 ? km.toFixed(1) : Math.round(km).toString());

export function ShoppingPlanCard({
  plan,
  loading,
  stores,
  coords,
  nameById,
  onEnableLocation,
}: {
  onEnableLocation: () => void;
  plan: PlanResult | null;
  loading: boolean;
  stores: StoreDto[];
  coords: Coords | null;
  nameById: Record<string, string>;
}) {
  const { t, language } = useLanguage();
  const cur = t.common.currency;

  if (loading) {
    return <div className="card" style={{ padding: 16, fontSize: 13, color: 'var(--color-muted)', textAlign: 'center' }}>{t.cart.comparing}</div>;
  }
  if (!plan) {
    return <div className="card" style={{ padding: 16, fontSize: 13, color: 'var(--color-muted)', textAlign: 'center' }}>{t.cart.noPrices}</div>;
  }

  const { recommended: r } = plan;
  // With a single partner store there is no choice to make, so the
  // "recommended / buy everything at one store" wording would only mislead.
  const onlyOneStore = stores.filter((s) => s.status === 'ACTIVE').length <= 1 && r.stops.length === 1;
  const storeDistance = (storeId: string) => {
    const s = stores.find((x) => x.id === storeId);
    return coords && s?.lat != null && s?.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null;
  };
  // Totals shown to the user are product prices only. Travel distance is
  // used behind the scenes so far-away stores don't get recommended first.
  const farthestKm = (p: ShoppingPlan) =>
    Math.max(0, ...p.stops.map((s) => storeDistance(s.storeId) ?? 0));
  const alt = (p: ShoppingPlan, title: string) => {
    const diff = p.productsTotal - r.productsTotal;
    const note =
      p.missingProductIds.length > r.missingProductIds.length
        ? t.cart.missingLabel(p.missingProductIds.map((id) => nameById[id] ?? '—').join(', '))
        : diff < 0 && plan.travelKnown
          ? t.cart.altCheaperButFar(fmtKm(farthestKm(p)))
          : undefined;
    return (
      <div style={{ display: 'flex', justifyContent: 'space-between', gap: 10, padding: '10px 0', borderTop: '1px solid var(--color-border-alt)' }}>
        <div style={{ minWidth: 0 }}>
          <div style={{ fontSize: 13, fontWeight: 600 }}>{title}</div>
          {note && <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>{note}</div>}
        </div>
        <div style={{ textAlign: 'right', flex: 'none' }}>
          <div style={{ fontSize: 13, fontWeight: 600 }}>{formatSum(p.productsTotal)} {cur}</div>
          {diff !== 0 && (
            <div style={{ fontSize: 12, fontWeight: 600, color: diff > 0 ? 'var(--color-danger)' : 'var(--color-primary)' }}>
              {diff > 0 ? t.cart.altMore(formatSum(diff)) : t.cart.altLess(formatSum(-diff))}
            </div>
          )}
        </div>
      </div>
    );
  };

  return (
    <div className="card" style={{ padding: 16 }}>
      {onlyOneStore ? (
        // Nothing to recommend or compare yet — just say whose prices these are.
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <StoreLogo storeId={r.stops[0].storeId} size={24} />
          <span style={{ fontSize: 15, fontWeight: 700, flex: 1, minWidth: 0 }}>{t.cart.planOnlyStore(r.stops[0].storeName)}</span>
          {storeDistance(r.stops[0].storeId) != null && (
            <span style={{ flex: 'none', fontSize: 12, fontWeight: 600, color: 'var(--color-muted)', display: 'flex', alignItems: 'center', gap: 2 }}>
              <MapPin size={12} /> {t.cart.distanceAway(fmtKm(storeDistance(r.stops[0].storeId) as number))}
            </span>
          )}
        </div>
      ) : (
        <>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
            <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted-dark)' }}>{t.cart.planTitle}</div>
            <span style={{ background: 'var(--color-primary-tint)', color: 'var(--color-primary)', borderRadius: 999, padding: '2px 8px', fontSize: 11, fontWeight: 700 }}>
              {t.cart.recommended}
            </span>
          </div>
          <div style={{ fontSize: 16, fontWeight: 700, marginTop: 4 }}>
            {r.stops.length === 1 ? t.cart.planSingle : t.cart.planSplit(r.stops.length)}
          </div>
        </>
      )}

      {/* The rows above already list every product and the bar below shows the
          total, so the per-store breakdown only appears when it adds something:
          the cart is split across several stores. */}
      {!onlyOneStore && (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginTop: 12 }}>
        {r.stops.map((stop) => {
          const split = r.stops.length > 1;
          const km = storeDistance(stop.storeId);
          return (
            <div key={stop.storeId} style={{ background: 'var(--color-surface-alt)', borderRadius: 12, padding: '10px 12px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                <StoreLogo storeId={stop.storeId} size={22} />
                <span style={{ fontSize: 14, fontWeight: 700, flex: 1, minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{stop.storeName}</span>
                {km != null && (
                  <span style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)', display: 'flex', alignItems: 'center', gap: 2 }}>
                    <MapPin size={11} /> {t.cart.distanceAway(fmtKm(km))}
                  </span>
                )}
              </div>
              {split && (
                <>
                  <div style={{ fontSize: 12, color: 'var(--color-muted-dark)', marginTop: 4, lineHeight: 1.45 }}>
                    {stop.items.map((i) => (i.quantity !== 1 ? `${i.name} ×${formatQuantityNumber(i.quantity, language)}` : i.name)).join(', ')}
                  </div>
                  <div style={{ fontSize: 13, fontWeight: 700, marginTop: 4 }}>{formatSum(stop.subtotal)} {cur}</div>
                </>
              )}
            </div>
          );
        })}
      </div>
      )}

      {r.missingProductIds.length > 0 && (
        <div style={{ fontSize: 12, fontWeight: 500, color: 'var(--color-danger)', marginTop: 8 }}>
          {t.cart.missingLabel(r.missingProductIds.map((id) => nameById[id] ?? '—').join(', '))}
        </div>
      )}
      {!plan.travelKnown && (
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, marginTop: 8 }}>
          <span style={{ fontSize: 12, color: 'var(--color-muted)' }}>{t.cart.travelHint}</span>
          <button
            onClick={onEnableLocation}
            style={{ flex: 'none', background: 'var(--color-primary-tint)', color: 'var(--color-primary)', border: 'none', borderRadius: 999, padding: '6px 10px', fontSize: 12, fontWeight: 600 }}
          >
            {t.cart.enableLocation}
          </button>
        </div>
      )}

      {(plan.singleStore || plan.cheapestProducts) && (
        <div style={{ marginTop: 10 }}>
          {plan.singleStore && alt(plan.singleStore, t.cart.altSingle(plan.singleStore.stops[0].storeName))}
          {plan.cheapestProducts && alt(plan.cheapestProducts, t.cart.altCheapest(plan.cheapestProducts.stops.length))}
        </div>
      )}
    </div>
  );
}
