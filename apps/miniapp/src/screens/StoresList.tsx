import { useEffect, useMemo, useRef, useState } from 'react';
import { ChevronLeft, ChevronRight, Clock, List, Map as MapIcon, MapPin, Search as SearchIcon } from 'lucide-react';
import { getRegionCenter, type ProductPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useLocation, distanceKm } from '../state/LocationContext.js';
import { useCart } from '../state/CartContext.js';
import { computeStoreComparisonTable } from '../cartCompare.js';
import { StoreMap } from '../components/LazyStoreMap.js';
import { StoreCompareCard } from '../components/StoreCompareCard.js';
import { useTelegramBackButton, usesTelegramBackButton } from '../telegram.js';
import { StoreSheet } from '../components/StoreSheet.js';
import { formatKm, isOpenNow } from '../stores.js';
import { StoreLogo } from '../components/StoreLogo.js';

interface StoresListProps {
  cityId: string;
  onBack: () => void;
}

export function StoresList({ cityId, onBack }: StoresListProps) {
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [query, setQuery] = useState('');
  const [view, setView] = useState<'list' | 'map'>('list');

  const [openNowOnly, setOpenNowOnly] = useState(false);
  const { t } = useLanguage();
  const { coords } = useLocation();
  // Only the ticked cart lines: an unticked one isn't part of this shopping trip.
  const { activeItems: cartItems, selectStore, selectedStore } = useCart();
  const [sheetStoreId, setSheetStoreId] = useState<string | null>(null);
  const [pricesByProduct, setPricesByProduct] = useState<Record<string, ProductPriceDto[]>>({});
  // The cart's prices have arrived (until then every store would look like it has none of the cart).
  const [pricesReady, setPricesReady] = useState(false);
  const mapCenter = useMemo(() => getRegionCenter(cityId), [cityId]);
  const mapWrapRef = useRef<HTMLDivElement>(null);
  const [mapHeight, setMapHeight] = useState(0);

  const hasCartItems = cartItems.length > 0;
  // Coming here with a cart means "where is it cheapest?" — start with that order.
  const [sortMode, setSortMode] = useState<'nearest' | 'cheapest'>(hasCartItems ? 'cheapest' : 'nearest');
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
      if (cancelled) return;
      setPricesByProduct(Object.fromEntries(entries));
      setPricesReady(true);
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

  const kmOf = (s: StoreDto) => (coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : Infinity);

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
        // Same items and same total: the nearer store first.
        return (rb?.availableCount ?? 0) - (ra?.availableCount ?? 0) || (ra?.total ?? Infinity) - (rb?.total ?? Infinity) || (kmOf(a) - kmOf(b) || 0);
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
      // (a tie on both goes to the nearer store, which the list above already puts first)
      if (!best || row.availableCount > best.available || (row.availableCount === best.available && row.total < best.total)) {
        best = { id: s.id, total: row.total, available: row.availableCount };
      }
    }
    return best?.id ?? null;
  }, [hasCartItems, visibleStores, comparisonRowsById]);

  // "Cheapest" only means something when there is another store to compare with.
  const canCompare = hasCartItems && comparisonRows.length > 1;

  const sheetStore = sheetStoreId ? stores.find((st) => st.id === sheetStoreId) ?? null : null;
  const sheetRow = sheetStore && hasCartItems ? comparisonRowsById.get(sheetStore.id) ?? null : null;

  // One store as a plain card (no cart, or a store that has none of the cart's items).
  const plainCard = (s: StoreDto) => {
    const dist = coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null;
    return (
      <button key={s.id} className="card" onClick={() => setSheetStoreId(s.id)} style={{ padding: 14, textAlign: 'left', width: '100%', border: 'none', display: 'block' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 8 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, minWidth: 0 }}>
            <StoreLogo storeId={s.id} size={36} />
            <div style={{ fontSize: 15, fontWeight: 700 }}>{s.name}</div>
          </div>
          {dist != null && (
            <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-primary)', flex: 'none' }}>
              {t.home.distanceLabel(formatKm(dist))}
            </div>
          )}
        </div>
        <div style={{ display: 'flex', alignItems: 'flex-start', gap: 6, marginTop: 6 }}>
          <MapPin size={13} color="var(--color-muted)" style={{ flex: 'none', marginTop: 2 }} />
          <span style={{ fontSize: 13, color: 'var(--color-muted)' }}>{s.address}</span>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-muted-dark)', fontWeight: 500 }}>
            <Clock size={13} /> {t.home.workingHoursLabel(s.workingHoursStart, s.workingHoursEnd)}
            <span className={`status-chip ${isOpenNow(s) ? 'open' : 'closed'}`} style={{ fontSize: 11, padding: '2px 8px' }}>
              {isOpenNow(s) ? t.store.openNow : t.store.closedNow}
            </span>
          </div>
          <span style={{ display: 'flex', alignItems: 'center', gap: 2, fontSize: 12, fontWeight: 600, color: 'var(--color-primary)' }}>
            {t.store.details} <ChevronRight size={14} />
          </span>
        </div>
      </button>
    );
  };

  // With a cart, stores that sell none of its items used to vanish from the list
  // (and with only unpriced items the list was empty): they now come after the
  // comparison, under their own heading.
  const otherStores = hasCartItems && pricesReady ? stores.filter((st) => st.status === 'ACTIVE' && !comparisonRowsById.has(st.id) && (!openNowOnly || isOpenNow(st)) && (!query.trim() || st.name.toLowerCase().includes(query.trim().toLowerCase()) || st.address.toLowerCase().includes(query.trim().toLowerCase()))) : [];

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)', position: 'fixed', inset: 0, maxWidth: 480, marginInline: 'auto', minHeight: 0, overflow: 'hidden', paddingBottom: 'var(--safe-bottom)' }}>
      <div className="top-header" style={{ position: 'relative' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 14 }}>
          {!usesTelegramBackButton() && (
            <button onClick={onBack} aria-label={t.storesList.title} style={{ background: 'none', border: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', width: 44, height: 44, margin: '-11px -6px -11px -14px', padding: 0, color: 'var(--color-ink)' }}>
              <ChevronLeft size={22} />
            </button>
          )}
          <h1 style={{ fontSize: 22, fontWeight: 700, margin: 0 }}>{t.storesList.title}</h1>
        </div>
        <div className="search-field">
          <SearchIcon size={17} color="var(--color-primary)" />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t.storesList.searchPlaceholder}
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 16, minWidth: 0, flex: 1, color: 'var(--color-ink)' }}
          />
        </div>

        {/* List / map as one full-width switch, and the sorting pills on their
            own row under it: in one row they ran off the right edge. */}
        <div className="segmented" style={{ marginTop: 12 }}>
          {(['list', 'map'] as const).map((v) => (
            <button key={v} onClick={() => setView(v)} className={view === v ? 'active' : undefined} aria-pressed={view === v}>
              {v === 'list' ? <List size={14} /> : <MapIcon size={14} />}
              {v === 'list' ? t.storesList.listView : t.storesList.mapView}
            </button>
          ))}
        </div>
        <div className="pill-row" style={{ marginTop: 10 }}>
          <button onClick={() => setSortMode('nearest')} className={`filter-pill${sortMode === 'nearest' ? ' active' : ''}`}>
            {t.storesList.nearestSort}
          </button>
          {canCompare && (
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
              highlightStoreId={canCompare ? cheapestStoreId : null}
              onSelectStore={(st) => setSheetStoreId(st.id)}
            />
          )}
        </div>
      ) : hasCartItems ? (
        <div style={{ flex: 1, minHeight: 0, overflowY: 'auto', padding: '14px 20px 20px' }}>
          {visibleStores.length === 0 ? (
            !pricesReady ? (
              // Was "Do'kon topilmadi" for a moment while the cart's prices loaded.
              <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                {[0, 1, 2].map((i) => (
                  <div key={i} className="skeleton" style={{ height: 120, borderRadius: 20 }} />
                ))}
              </div>
            ) : (
              otherStores.length === 0 && (
                <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 24 }}>
                  {t.storesList.noResults}
                </div>
              )
            )
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              {visibleStores.map((s) => {
                const row = comparisonRowsById.get(s.id);
                if (!row) return null;
                const best = cheapestStoreId ? comparisonRowsById.get(cheapestStoreId) : undefined;
                return (
                  <StoreCompareCard
                    key={s.id}
                    store={s}
                    row={row}
                    cartItems={cartItems}
                    distanceKm={coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null}
                    isCheapest={canCompare && s.id === cheapestStoreId}
                    // Only a fair comparison when both stores have the same number of items.
                    extraOverCheapest={canCompare && best && best.availableCount === row.availableCount ? row.total - best.total : null}
                    isSelected={selectedStore?.storeId === s.id}
                    defaultExpanded={visibleStores.length === 1}
                    onChoose={() => {
                      selectStore({ storeId: s.id, storeName: s.name, total: row.total });
                      setSheetStoreId(s.id);
                    }}
                    onOpenDetails={() => setSheetStoreId(s.id)}
                  />
                );
              })}
            </div>
          )}
          {otherStores.length > 0 && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginTop: visibleStores.length > 0 ? 18 : 0 }}>
              <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)', padding: '0 2px' }}>{t.storesList.otherStores}</div>
              {otherStores.map(plainCard)}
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
            visibleStores.map(plainCard)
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
