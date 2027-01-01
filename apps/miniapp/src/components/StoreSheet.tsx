import { useEffect, useRef, useState } from 'react';
import { track } from '../track.js';
import { Check, Clock, MapPin, Navigation, Phone, ShoppingBag } from 'lucide-react';
import type { StoreDto } from '@arzonbor/shared';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { distanceKm, type Coords } from '../state/LocationContext.js';
import { directionsLinks, formatKm, isOpenNow } from '../stores.js';
import { openExternalLink } from '../telegram.js';
import { Sheet } from './Sheet.js';
import { StoreMap } from './LazyStoreMap.js';
import { StoreLogo } from './StoreLogo.js';

export interface StoreCartSummary {
  total: number;
  availableCount: number;
  itemCount: number;
}

interface StoreSheetProps {
  store: StoreDto;
  coords: Coords | null;
  /** What the current cart costs here; omitted when the cart is empty. */
  cart?: StoreCartSummary | null;
  isSelected?: boolean;
  onChoose?: () => void;
  onBackToCart?: () => void;
  onClose: () => void;
}

/**
 * Everything needed to actually get to a store: where it is on the map,
 * one-tap routes in Yandex/Google/2GIS, hours, phone. Pre-ordering is
 * shown as "coming soon" so the spot for it is already in place.
 */
export function StoreSheet({ store, coords, cart, isSelected, onChoose, onBackToCart, onClose }: StoreSheetProps) {
  const { t } = useLanguage();
  const open = isOpenNow(store);
  useEffect(() => track('store_open', { storeId: store.id }), [store.id]);
  const dist = coords && store.lat != null && store.lng != null ? distanceKm(coords, { lat: store.lat, lng: store.lng }) : null;
  const links = directionsLinks(store, coords);
  const hasLocation = store.lat != null && store.lng != null;

  const mapBoxRef = useRef<HTMLDivElement>(null);
  const [mapWidth, setMapWidth] = useState(0);
  useEffect(() => {
    if (mapBoxRef.current) setMapWidth(mapBoxRef.current.clientWidth);
  }, []);

  const footer = cart ? (
    isSelected ? (
      <button className="btn btn-primary" onClick={onBackToCart ?? onClose}>
        {t.store.backToCart}
      </button>
    ) : (
      <button className="btn btn-primary" onClick={onChoose}>
        {t.store.chooseThis}
      </button>
    )
  ) : undefined;

  return (
    <Sheet title={store.name} onClose={onClose} footer={footer}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
        <StoreLogo storeId={store.id} size={44} />
        <span className={`status-chip ${open ? 'open' : 'closed'}`}>{open ? t.store.openNow : t.store.closedNow}</span>
        {dist != null && <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-muted-dark)' }}>{t.store.distanceFromYou(formatKm(dist))}</span>}
      </div>

      {cart && (
        <div
          style={{
            marginTop: 14,
            padding: '12px 14px',
            borderRadius: 16,
            background: isSelected ? 'var(--color-primary-tint)' : 'var(--color-amber-tint-soft)',
            border: `1.5px solid ${isSelected ? 'var(--color-primary)' : 'var(--color-amber-tint)'}`,
            display: 'flex',
            alignItems: 'center',
            gap: 10,
          }}
        >
          <div className="info-icon" style={{ background: 'var(--color-surface)' }}>
            {isSelected ? <Check size={17} strokeWidth={3} /> : <ShoppingBag size={17} />}
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted-dark)' }}>{isSelected ? t.store.selected : t.store.yourCartHere}</div>
            <div style={{ fontSize: 16, fontWeight: 700 }}>
              {formatSum(cart.total)} {t.common.currency}
              <span style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted-dark)', marginLeft: 6 }}>
                {t.storesList.availableCount(cart.availableCount, cart.itemCount)}
              </span>
            </div>
          </div>
        </div>
      )}

      <div style={{ fontSize: 15, fontWeight: 700, marginTop: 18, marginBottom: 10 }}>{t.store.directionsTitle}</div>
      {hasLocation ? (
        <>
          <div ref={mapBoxRef} style={{ borderRadius: 16, overflow: 'hidden', border: '1px solid var(--color-border)' }}>
            {mapWidth > 0 && <StoreMap stores={[store]} center={[store.lng as number, store.lat as number]} height={190} radius={0} userCoords={coords} compact />}
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: `repeat(${links.length}, 1fr)`, gap: 8, marginTop: 10 }}>
            {links.map((l) => (
              <button key={l.id} className="chip" style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 5, fontSize: 12, padding: '0 6px', whiteSpace: 'nowrap' }} onClick={() => openExternalLink(l.url)}>
                <Navigation size={14} color="var(--color-primary)" />
                {t.store.openIn(l.label)}
              </button>
            ))}
          </div>
        </>
      ) : (
        <div style={{ fontSize: 13, color: 'var(--color-muted)', background: 'var(--color-surface-alt)', borderRadius: 16, padding: 14 }}>{t.store.noLocation}</div>
      )}

      <div style={{ marginTop: 10 }}>
        <div className="info-row">
          <div className="info-icon">
            <MapPin size={17} />
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div className="info-label">{t.store.addressLabel}</div>
            <div className="info-value">{store.address}</div>
          </div>
        </div>
        <div className="info-row">
          <div className="info-icon">
            <Clock size={17} />
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div className="info-label">{t.store.hoursLabel}</div>
            <div className="info-value">{t.home.workingHoursLabel(store.workingHoursStart, store.workingHoursEnd)}</div>
          </div>
        </div>
        <div className="info-row">
          <div className="info-icon">
            <Phone size={17} />
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div className="info-label">{t.store.phoneLabel}</div>
            <div className="info-value" style={{ color: store.phone ? undefined : 'var(--color-muted)', fontWeight: store.phone ? undefined : 700 }}>
              {store.phone ?? t.store.phoneSoon}
            </div>
          </div>
          {store.phone && (
            <a className="add-btn" href={`tel:${store.phone.replace(/[^0-9+]/g, '')}`} style={{ height: 36, padding: '0 14px', display: 'flex', alignItems: 'center', textDecoration: 'none', alignSelf: 'center' }}>
              {t.store.call}
            </a>
          )}
        </div>
        <div className="info-row">
          <div className="info-icon" style={{ background: 'var(--color-surface-alt)', color: 'var(--color-muted)' }}>
            <ShoppingBag size={17} />
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div className="info-label" style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
              {t.store.preorderTitle}
              <span className="soon-badge">{t.store.soonBadge}</span>
            </div>
            <div className="info-value" style={{ color: 'var(--color-muted)', fontWeight: 500, fontSize: 13 }}>{t.store.preorderSoon}</div>
          </div>
        </div>
      </div>
    </Sheet>
  );
}
