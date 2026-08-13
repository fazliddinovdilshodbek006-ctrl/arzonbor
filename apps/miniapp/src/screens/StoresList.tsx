import { useEffect, useMemo, useRef, useState } from 'react';
import { ChevronLeft, Clock, List, Map as MapIcon, MapPin, Navigation, Search as SearchIcon } from 'lucide-react';
import { getRegionCenter, localizedProductName, type ProductPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { useLocation, distanceKm } from '../state/LocationContext.js';
import { useCart } from '../state/CartContext.js';
import { computeStoreOptions } from '../cartCompare.js';
import { StoreMap } from '../components/StoreMap.js';
import { ProductImage } from '../components/ProductImage.js';
import { useTelegramBackButton } from '../telegram.js';

interface StoresListProps {
  cityId: string;
  onBack: () => void;
}

function isOpenNow(store: StoreDto): boolean {
  const now = new Date();
  const minutesNow = now.getHours() * 60 + now.getMinutes();
  const [startH, startM] = store.workingHoursStart.split(':').map(Number);
  const [endH, endM] = store.workingHoursEnd.split(':').map(Number);
  const start = startH * 60 + startM;
  const end = endH * 60 + endM;
  if (end <= start) return minutesNow >= start || minutesNow < end; // overnight hours (e.g. 24/7-ish wraparound)
  return minutesNow >= start && minutesNow < end;
}

export function StoresList({ cityId, onBack }: StoresListProps) {
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [query, setQuery] = useState('');
  const [view, setView] = useState<'list' | 'map'>('list');
  const [sortMode, setSortMode] = useState<'nearest' | 'cheapest'>('nearest');
  const [openNowOnly, setOpenNowOnly] = useState(false);
  const { t, language } = useLanguage();
  const { coords } = useLocation();
  const { items: cartItems, selectStore } = useCart();
  const [pricesByProduct, setPricesByProduct] = useState<Record<string, ProductPriceDto[]>>({});
  const mapCenter = useMemo(() => getRegionCenter(cityId), [cityId]);
  const mapWrapRef = useRef<HTMLDivElement>(null);
  const [mapHeight, setMapHeight] = useState(0);

  const hasCartItems = cartItems.length > 0;
  const cartItemsKey = cartItems.map((i) => `${i.product.id}:${i.quantity}`).join(',');
  const productsById = useMemo(() => new Map(cartItems.map((i) => [i.product.id, i.product])), [cartItems]);

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  useEffect(() => {
    if (cartItems.length === 0) {
      setPricesByProduct({});
      return;
    }
    let cancelled = false;
    Promise.all(
      cartItems.map((i) =>
        api
          .getProductPrices(i.product.id)
          .then((prices) => [i.product.id, prices] as const)
          .catch(() => [i.product.id, []] as const),
      ),
    ).then((entries) => {
      if (!cancelled) setPricesByProduct(Object.fromEntries(entries));
    });
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [cartItemsKey]);

  const storeOptions = useMemo(() => computeStoreOptions(cartItems, pricesByProduct), [cartItems, pricesByProduct]);
  const storeOptionsById = useMemo(() => new Map(storeOptions.map((o) => [o.storeId, o])), [storeOptions]);

  useTelegramBackButton(onBack, true);

  useEffect(() => {
    if (view !== 'map' || !mapWrapRef.current) return;
    const el = mapWrapRef.current;
    const update = () => setMapHeight(el.clientHeight);
    update();
    const ro = new ResizeObserver(update);
    ro.observe(el);
    return () => ro.disconnect();
  }, [view]);

  const visibleStores = useMemo(() => {
    let list = stores.filter((s) => s.status === 'ACTIVE');
    if (hasCartItems) list = list.filter((s) => storeOptionsById.has(s.id));
    const q = query.trim().toLowerCase();
    if (q) list = list.filter((s) => s.name.toLowerCase().includes(q) || s.address.toLowerCase().includes(q));
    if (openNowOnly) list = list.filter(isOpenNow);
    if (hasCartItems && sortMode === 'cheapest') {
      list = [...list].sort((a, b) => (storeOptionsById.get(a.id)?.total ?? Infinity) - (storeOptionsById.get(b.id)?.total ?? Infinity));
    } else if (sortMode === 'nearest' && coords) {
      list = [...list].sort((a, b) => {
        const da = a.lat != null && a.lng != null ? distanceKm(coords, { lat: a.lat, lng: a.lng }) : Infinity;
        const db = b.lat != null && b.lng != null ? distanceKm(coords, { lat: b.lat, lng: b.lng }) : Infinity;
        return da - db;
      });
    } else {
      list = [...list].sort((a, b) => a.name.localeCompare(b.name));
    }
    return list;
  }, [stores, query, openNowOnly, sortMode, coords, hasCartItems, storeOptionsById]);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)', height: '100vh', overflow: 'hidden' }}>
      <div className="top-header" style={{ position: 'static' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 14 }}>
          <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
            <ChevronLeft size={22} />
          </button>
          <h1 style={{ fontSize: 18, fontWeight: 900, margin: 0 }}>{t.storesList.title}</h1>
        </div>
        <div className="search-field">
          <SearchIcon size={17} color="var(--color-primary)" />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t.storesList.searchPlaceholder}
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 14, flex: 1, color: 'var(--color-ink)' }}
          />
        </div>

        <div style={{ display: 'flex', gap: 8, marginTop: 12 }}>
          <div style={{ display: 'flex', background: 'var(--color-surface-alt)', borderRadius: 999, padding: 3 }}>
            {(['list', 'map'] as const).map((v) => (
              <button
                key={v}
                onClick={() => setView(v)}
                style={{
                  display: 'flex', alignItems: 'center', gap: 5, padding: '7px 12px', borderRadius: 999, border: 'none',
                  background: view === v ? 'var(--color-primary)' : 'transparent',
                  color: view === v ? 'var(--color-on-primary)' : 'var(--color-muted-dark)',
                  fontWeight: 800, fontSize: 12,
                }}
              >
                {v === 'list' ? <List size={13} /> : <MapIcon size={13} />}
                {v === 'list' ? t.storesList.listView : t.storesList.mapView}
              </button>
            ))}
          </div>
          <button
            onClick={() => setSortMode('nearest')}
            className="pill"
            style={{
              padding: '7px 12px', fontWeight: 800, fontSize: 12, border: sortMode === 'nearest' ? '1.5px solid var(--color-primary)' : 'none',
              background: sortMode === 'nearest' ? 'var(--color-primary-tint)' : 'var(--color-surface-alt)',
              color: sortMode === 'nearest' ? 'var(--color-primary)' : 'var(--color-muted-dark)',
            }}
          >
            {t.storesList.nearestSort}
          </button>
          {hasCartItems && (
            <button
              onClick={() => setSortMode('cheapest')}
              className="pill"
              style={{
                padding: '7px 12px', fontWeight: 800, fontSize: 12, border: sortMode === 'cheapest' ? '1.5px solid var(--color-primary)' : 'none',
                background: sortMode === 'cheapest' ? 'var(--color-primary-tint)' : 'var(--color-surface-alt)',
                color: sortMode === 'cheapest' ? 'var(--color-primary)' : 'var(--color-muted-dark)',
              }}
            >
              {t.storesList.cheapestSort}
            </button>
          )}
          <button
            onClick={() => setOpenNowOnly((v) => !v)}
            className="pill"
            style={{
              padding: '7px 12px', fontWeight: 800, fontSize: 12, border: openNowOnly ? '1.5px solid var(--color-primary)' : 'none',
              background: openNowOnly ? 'var(--color-primary-tint)' : 'var(--color-surface-alt)',
              color: openNowOnly ? 'var(--color-primary)' : 'var(--color-muted-dark)',
            }}
          >
            {t.storesList.openNow}
          </button>
        </div>
      </div>

      {view === 'map' ? (
        <div ref={mapWrapRef} style={{ flex: 1, minHeight: 0 }}>
          {mapHeight > 0 && <StoreMap stores={visibleStores} center={mapCenter} height={mapHeight} radius={0} />}
        </div>
      ) : (
        <div style={{ flex: 1, minHeight: 0, overflowY: 'auto', padding: '14px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {visibleStores.length === 0 ? (
            <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 24 }}>
              {t.storesList.noResults}
            </div>
          ) : (
            visibleStores.map((s, idx) => {
              const dist = coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null;
              const option = storeOptionsById.get(s.id);
              const isBestPrice = hasCartItems && sortMode === 'cheapest' && idx === 0 && !!option;
              return (
                <div
                  key={s.id}
                  className="card"
                  style={{ padding: 0, overflow: 'hidden', border: isBestPrice ? '2px solid var(--color-amber)' : undefined }}
                >
                  {isBestPrice && (
                    <div style={{ background: 'var(--color-amber)', color: '#fff', textAlign: 'center', fontWeight: 800, fontSize: 12.5, padding: 8 }}>
                      {t.storesList.bestPriceBadge}
                    </div>
                  )}
                  <div style={{ padding: 14 }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 8 }}>
                      <div style={{ fontSize: 14, fontWeight: 800 }}>{s.name}</div>
                      {dist != null && (
                        <div style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', flex: 'none' }}>
                          {t.home.distanceLabel(dist < 10 ? dist.toFixed(1) : Math.round(dist).toString())}
                        </div>
                      )}
                    </div>
                    <div style={{ display: 'flex', alignItems: 'flex-start', gap: 6, marginTop: 6 }}>
                      <MapPin size={13} color="var(--color-muted)" style={{ flex: 'none', marginTop: 2 }} />
                      <span style={{ fontSize: 12, color: 'var(--color-muted)' }}>{s.address}</span>
                    </div>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-muted-dark)', fontWeight: 700 }}>
                        <Clock size={13} /> {t.home.workingHoursLabel(s.workingHoursStart, s.workingHoursEnd)}
                        {isOpenNow(s) && <span style={{ color: 'var(--color-primary)' }}>· {t.storesList.openNow}</span>}
                      </div>
                      {s.lat != null && s.lng != null && (
                        <a
                          href={`https://maps.google.com/?q=${s.lat},${s.lng}`}
                          target="_blank"
                          rel="noreferrer"
                          style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', textDecoration: 'none' }}
                        >
                          <Navigation size={13} /> {t.storesList.directions}
                        </a>
                      )}
                    </div>

                    {option && (
                      <>
                        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginTop: 12, paddingTop: 12, borderTop: '1px dashed var(--color-border-alt)' }}>
                          {option.items.map((item) => {
                            const product = productsById.get(item.productId);
                            const displayName = product ? localizedProductName(product, language) : item.productName;
                            return (
                              <div key={item.productId} style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                                <ProductImage src={product?.imageUrl ?? null} alt={displayName} size={40} radius={9} />
                                <div style={{ flex: 1, minWidth: 0 }}>
                                  <div style={{ fontSize: 12.5, fontWeight: 800, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{displayName}</div>
                                  <div style={{ fontSize: 11, color: 'var(--color-muted)', fontWeight: 700, marginTop: 2 }}>
                                    {item.quantity} x {formatSum(item.amount)}
                                  </div>
                                </div>
                              </div>
                            );
                          })}
                        </div>
                        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 14 }}>
                          <div style={{ fontSize: 17, fontWeight: 900 }}>
                            {formatSum(option.total)} {t.common.currency}
                          </div>
                          <button
                            onClick={() => {
                              selectStore({ storeId: s.id, storeName: s.name, total: option.total });
                              onBack();
                            }}
                            style={{ height: 42, padding: '0 22px', background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 12, fontWeight: 800, fontSize: 13.5 }}
                          >
                            {t.storesList.selectStore}
                          </button>
                        </div>
                      </>
                    )}
                  </div>
                </div>
              );
            })
          )}
        </div>
      )}
    </div>
  );
}
