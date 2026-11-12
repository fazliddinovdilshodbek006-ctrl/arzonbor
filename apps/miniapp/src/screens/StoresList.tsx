import { useEffect, useMemo, useRef, useState } from 'react';
import { ChevronLeft, ChevronRight, Clock, List, Map as MapIcon, MapPin, Search as SearchIcon } from 'lucide-react';
import { getRegionCenter, localizedProductName, type ProductPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatQuantityNumber, formatSum, isWeighedUnit, unitShortLabel } from '../i18n/format.js';
import { useLocation, distanceKm } from '../state/LocationContext.js';
import { useCart } from '../state/CartContext.js';
import { computeStoreComparisonTable } from '../cartCompare.js';
import { StoreMap } from '../components/StoreMap.js';
import { ProductImage } from '../components/ProductImage.js';
import { useTelegramBackButton } from '../telegram.js';
import { StoreSheet } from '../components/StoreSheet.js';
import { formatKm, isOpenNow } from '../stores.js';

interface StoresListProps {
  cityId: string;
  onBack: () => void;
}

export function StoresList({ cityId, onBack }: StoresListProps) {
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [query, setQuery] = useState('');
  const [view, setView] = useState<'list' | 'map'>('list');
  const [sortMode, setSortMode] = useState<'nearest' | 'cheapest'>('nearest');
  const [openNowOnly, setOpenNowOnly] = useState(false);
  const { t, language } = useLanguage();
  const { coords } = useLocation();
  const { items: cartItems, selectStore, selectedStore } = useCart();
  const [sheetStoreId, setSheetStoreId] = useState<string | null>(null);
  const [pricesByProduct, setPricesByProduct] = useState<Record<string, ProductPriceDto[]>>({});
  const mapCenter = useMemo(() => getRegionCenter(cityId), [cityId]);
  const mapWrapRef = useRef<HTMLDivElement>(null);
  const [mapHeight, setMapHeight] = useState(0);

  const hasCartItems = cartItems.length > 0;
  const cartItemsKey = cartItems.map((i) => `${i.product.id}:${i.quantity}`).join(',');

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
          .then((prices) => [i.product.id, prices.filter((p) => p.inStock !== false)] as const)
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

  const comparisonRows = useMemo(() => computeStoreComparisonTable(cartItems, pricesByProduct), [cartItems, pricesByProduct]);
  const comparisonRowsById = useMemo(() => new Map(comparisonRows.map((r) => [r.storeId, r])), [comparisonRows]);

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
    if (hasCartItems) list = list.filter((s) => comparisonRowsById.has(s.id));
    const q = query.trim().toLowerCase();
    if (q) list = list.filter((s) => s.name.toLowerCase().includes(q) || s.address.toLowerCase().includes(q));
    if (openNowOnly) list = list.filter(isOpenNow);
    if (hasCartItems && sortMode === 'cheapest') {
      // Stores that have more of the cart come first — a store missing an item
      // only looks cheaper because that item isn't counted.
      list = [...list].sort((a, b) => {
        const ra = comparisonRowsById.get(a.id);
        const rb = comparisonRowsById.get(b.id);
        return (rb?.availableCount ?? 0) - (ra?.availableCount ?? 0) || (ra?.total ?? Infinity) - (rb?.total ?? Infinity);
      });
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
  }, [stores, query, openNowOnly, sortMode, coords, hasCartItems, comparisonRowsById]);

  const cheapestStoreId = useMemo(() => {
    if (!hasCartItems) return null;
    let best: { id: string; total: number; available: number } | null = null;
    for (const s of visibleStores) {
      const row = comparisonRowsById.get(s.id);
      if (!row) continue;
      // Most of the cart first, then the lowest total — otherwise a store that
      // lacks an item wins just because that item isn't in its total.
      if (!best || row.availableCount > best.available || (row.availableCount === best.available && row.total < best.total)) {
        best = { id: s.id, total: row.total, available: row.availableCount };
      }
    }
    return best?.id ?? null;
  }, [hasCartItems, visibleStores, comparisonRowsById]);

  const sheetStore = sheetStoreId ? stores.find((st) => st.id === sheetStoreId) ?? null : null;
  const sheetRow = sheetStore && hasCartItems ? comparisonRowsById.get(sheetStore.id) ?? null : null;

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)', height: 'var(--tg-viewport-stable-height, 100vh)', overflow: 'hidden' }}>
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

        <div className="pill-row" style={{ marginTop: 12 }}>
          <div style={{ display: 'flex', background: 'var(--color-surface-alt)', borderRadius: 999, padding: 3 }}>
            {(['list', 'map'] as const).map((v) => (
              <button
                key={v}
                onClick={() => setView(v)}
                style={{
                  display: 'flex', alignItems: 'center', gap: 5, padding: '6px 12px', borderRadius: 999, border: 'none',
                  background: view === v ? 'var(--color-primary)' : 'transparent',
                  color: view === v ? 'var(--color-on-primary)' : 'var(--color-muted-dark)',
                  fontWeight: 800, fontSize: 12.5, whiteSpace: 'nowrap',
                }}
              >
                {v === 'list' ? <List size={13} /> : <MapIcon size={13} />}
                {v === 'list' ? t.storesList.listView : t.storesList.mapView}
              </button>
            ))}
          </div>
          <button onClick={() => setSortMode('nearest')} className={`filter-pill${sortMode === 'nearest' ? ' active' : ''}`}>
            {t.storesList.nearestSort}
          </button>
          {hasCartItems && (
            <button onClick={() => setSortMode('cheapest')} className={`filter-pill${sortMode === 'cheapest' ? ' active' : ''}`}>
              {t.storesList.cheapestSort}
            </button>
          )}
          <button onClick={() => setOpenNowOnly((v) => !v)} className={`filter-pill${openNowOnly ? ' active' : ''}`}>
            {t.storesList.openNow}
          </button>
        </div>
      </div>

      {view === 'map' ? (
        <div ref={mapWrapRef} style={{ flex: 1, minHeight: 0 }}>
          {mapHeight > 0 && (
            <StoreMap
              stores={visibleStores}
              center={mapCenter}
              height={mapHeight}
              radius={0}
              userCoords={coords}
              highlightStoreId={cheapestStoreId}
              onSelectStore={(st) => setSheetStoreId(st.id)}
            />
          )}
        </div>
      ) : hasCartItems ? (
        <div style={{ flex: 1, minHeight: 0, overflowY: 'auto', padding: '14px 20px 20px' }}>
          {visibleStores.length === 0 ? (
            <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 24 }}>
              {t.storesList.noResults}
            </div>
          ) : (
            <div className="card no-scrollbar" style={{ padding: 0, overflow: 'auto' }}>
              <table style={{ borderCollapse: 'separate', borderSpacing: 0, width: '100%', minWidth: 'max-content' }}>
                <thead>
                  <tr>
                    <th
                      style={{
                        position: 'sticky', left: 0, zIndex: 2, background: 'var(--color-surface)',
                        textAlign: 'left', padding: '12px 14px', minWidth: 128, maxWidth: 128,
                        borderBottom: '1px solid var(--color-border-alt)', fontSize: 11.5, fontWeight: 800, color: 'var(--color-muted-dark)',
                      }}
                    >
                      {t.storesList.productColumn}
                    </th>
                    {visibleStores.map((s) => {
                      const isCheapest = s.id === cheapestStoreId;
                      const dist = coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null;
                      return (
                        <th
                          key={s.id}
                          style={{
                            minWidth: 108, padding: '10px 10px', textAlign: 'center', verticalAlign: 'bottom',
                            background: isCheapest ? 'var(--color-amber-tint)' : 'var(--color-surface)',
                            borderBottom: '1px solid var(--color-border-alt)', borderLeft: '1px solid var(--color-border-alt)',
                          }}
                        >
                          {isCheapest && (
                            <div style={{ background: 'var(--color-amber)', color: 'var(--color-on-amber)', borderRadius: 999, padding: '2px 8px', fontSize: 10, fontWeight: 900, display: 'inline-block', marginBottom: 4 }}>
                              {t.storesList.bestPriceBadge}
                            </div>
                          )}
                          <div style={{ fontSize: 12.5, fontWeight: 900, color: isCheapest ? 'var(--color-on-amber)' : 'var(--color-ink)' }}>{s.name}</div>
                          {dist != null && (
                            <div style={{ fontSize: 10.5, fontWeight: 700, color: isCheapest ? 'var(--color-on-amber)' : 'var(--color-muted)', marginTop: 2 }}>
                              {t.home.distanceLabel(formatKm(dist))}
                            </div>
                          )}
                        </th>
                      );
                    })}
                  </tr>
                </thead>
                <tbody>
                  {cartItems.map(({ product, quantity }) => {
                    const displayName = localizedProductName(product, language);
                    const qtyLabel = isWeighedUnit(product.unit)
                      ? `${formatQuantityNumber(quantity, language)} ${unitShortLabel(product.unit, t)}`
                      : `${formatQuantityNumber(quantity, language)} ${t.qty.pcs}`;
                    return (
                      <tr key={product.id}>
                        <td
                          style={{
                            position: 'sticky', left: 0, zIndex: 1, background: 'var(--color-surface)',
                            padding: '10px 14px', borderBottom: '1px solid var(--color-border-alt)',
                          }}
                        >
                          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                            <ProductImage src={product.imageUrl} alt={displayName} size={30} radius={8} />
                            <div style={{ minWidth: 0 }}>
                              <div style={{ fontSize: 11.5, fontWeight: 800, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', maxWidth: 78 }}>{displayName}</div>
                              <div style={{ fontSize: 10.5, fontWeight: 700, color: 'var(--color-muted)', marginTop: 1 }}>{qtyLabel}</div>
                            </div>
                          </div>
                        </td>
                        {visibleStores.map((s) => {
                          const isCheapest = s.id === cheapestStoreId;
                          const price = comparisonRowsById.get(s.id)?.priceByProductId[product.id] ?? null;
                          return (
                            <td
                              key={s.id}
                              style={{
                                textAlign: 'center', padding: '10px 10px', borderBottom: '1px solid var(--color-border-alt)', borderLeft: '1px solid var(--color-border-alt)',
                                background: isCheapest ? 'var(--color-amber-tint-soft)' : undefined,
                              }}
                            >
                              {price != null ? (
                                <span style={{ fontSize: 12.5, fontWeight: 800, color: isCheapest ? 'var(--color-on-amber)' : 'var(--color-ink)' }}>{formatSum(Math.round(price * quantity))}</span>
                              ) : (
                                <span style={{ fontSize: 12, color: 'var(--color-muted)' }}>{t.storesList.outOfStock}</span>
                              )}
                            </td>
                          );
                        })}
                      </tr>
                    );
                  })}
                  <tr>
                    <td
                      style={{
                        position: 'sticky', left: 0, zIndex: 1, background: 'var(--color-surface-alt)',
                        padding: '12px 14px', fontSize: 13, fontWeight: 900,
                      }}
                    >
                      {t.storesList.totalRow}
                    </td>
                    {visibleStores.map((s) => {
                      const isCheapest = s.id === cheapestStoreId;
                      const row = comparisonRowsById.get(s.id);
                      if (!row) return <td key={s.id} />;
                      return (
                        <td
                          key={s.id}
                          style={{
                            textAlign: 'center', padding: '10px 10px', verticalAlign: 'top', borderLeft: '1px solid var(--color-border-alt)',
                            background: isCheapest ? 'var(--color-amber-tint)' : 'var(--color-surface-alt)',
                          }}
                        >
                          <div style={{ fontSize: 13, fontWeight: 900, color: isCheapest ? 'var(--color-on-amber)' : 'var(--color-ink)' }}>
                            {formatSum(row.total)} {t.common.currency}
                          </div>
                          <div style={{ fontSize: 10.5, fontWeight: 700, color: isCheapest ? 'var(--color-on-amber)' : 'var(--color-muted-dark)', marginTop: 2 }}>
                            {t.storesList.availableCount(row.availableCount, cartItems.length)}
                          </div>
                          <button
                            onClick={() => {
                              selectStore({ storeId: s.id, storeName: s.name, total: row.total });
                              setSheetStoreId(s.id);
                            }}
                            style={{
                              marginTop: 8, height: 32, padding: '0 12px', width: '100%',
                              background: isCheapest ? 'var(--color-amber)' : 'var(--color-primary)',
                              color: isCheapest ? 'var(--color-on-amber)' : 'var(--color-on-primary)',
                              border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12,
                            }}
                          >
                            {t.storesList.selectStore}
                          </button>
                        </td>
                      );
                    })}
                  </tr>
                </tbody>
              </table>
            </div>
          )}
        </div>
      ) : (
        <div style={{ flex: 1, minHeight: 0, overflowY: 'auto', padding: '14px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {visibleStores.length === 0 ? (
            <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 24 }}>
              {t.storesList.noResults}
            </div>
          ) : (
            visibleStores.map((s) => {
              const dist = coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null;
              return (
                <button key={s.id} className="card" onClick={() => setSheetStoreId(s.id)} style={{ padding: 14, textAlign: 'left', width: '100%', border: 'none', display: 'block' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 8 }}>
                    <div style={{ fontSize: 15, fontWeight: 900 }}>{s.name}</div>
                    {dist != null && (
                      <div style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', flex: 'none' }}>
                        {t.home.distanceLabel(formatKm(dist))}
                      </div>
                    )}
                  </div>
                  <div style={{ display: 'flex', alignItems: 'flex-start', gap: 6, marginTop: 6 }}>
                    <MapPin size={13} color="var(--color-muted)" style={{ flex: 'none', marginTop: 2 }} />
                    <span style={{ fontSize: 12.5, color: 'var(--color-muted)' }}>{s.address}</span>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10 }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-muted-dark)', fontWeight: 700 }}>
                      <Clock size={13} /> {t.home.workingHoursLabel(s.workingHoursStart, s.workingHoursEnd)}
                      <span className={`status-chip ${isOpenNow(s) ? 'open' : 'closed'}`} style={{ fontSize: 11, padding: '2px 8px' }}>
                        {isOpenNow(s) ? t.store.openNow : t.store.closedNow}
                      </span>
                    </div>
                    <span style={{ display: 'flex', alignItems: 'center', gap: 2, fontSize: 12, fontWeight: 800, color: 'var(--color-primary)' }}>
                      {t.store.details} <ChevronRight size={14} />
                    </span>
                  </div>
                </button>
              );
            })
          )}
        </div>
      )}
      {sheetStore && (
        <StoreSheet
          store={sheetStore}
          coords={coords}
          cart={sheetRow ? { total: sheetRow.total, availableCount: sheetRow.availableCount, itemCount: cartItems.length } : null}
          isSelected={selectedStore?.storeId === sheetStore.id}
          onChoose={() => sheetRow && selectStore({ storeId: sheetStore.id, storeName: sheetStore.name, total: sheetRow.total })}
          onBackToCart={onBack}
          onClose={() => setSheetStoreId(null)}
        />
      )}
    </div>
  );
}
