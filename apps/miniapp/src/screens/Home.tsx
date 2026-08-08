import { useEffect, useMemo, useRef, useState } from 'react';
import { ChevronDown, Clock, MapPin, Navigation, Pencil, Search as SearchIcon, Store } from 'lucide-react';
import { getRegionCenter, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { useLocation, distanceKm } from '../state/LocationContext.js';
import { StoreMap, type StoreMapHandle } from '../components/StoreMap.js';
import { ProductImage } from '../components/ProductImage.js';

interface HomeProps {
  cityId: string;
  cityName: string;
  onOpenCityPicker: () => void;
  onGoToSearch: () => void;
}

export function Home({ cityId, cityName, onOpenCityPicker, onGoToSearch }: HomeProps) {
  const [products, setProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [productsLoading, setProductsLoading] = useState(true);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const { addToCart } = useCart();
  const { t } = useLanguage();
  const { coords } = useLocation();
  const mapRef = useRef<StoreMapHandle>(null);
  const mapSectionRef = useRef<HTMLDivElement>(null);
  const mapCenter = useMemo(() => getRegionCenter(cityId), [cityId]);

  useEffect(() => {
    api.getProducts()
      .then(setProducts)
      .catch(() => setProducts([]))
      .finally(() => setProductsLoading(false));
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  const nearbyStores = useMemo(() => {
    const active = stores.filter((s) => s.status === 'ACTIVE');
    if (!coords) return active;
    return [...active].sort((a, b) => {
      const da = a.lat != null && a.lng != null ? distanceKm(coords, { lat: a.lat, lng: a.lng }) : Infinity;
      const db = b.lat != null && b.lng != null ? distanceKm(coords, { lat: b.lat, lng: b.lng }) : Infinity;
      return da - db;
    });
  }, [stores, coords]);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="top-header">
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <button
            onClick={onOpenCityPicker}
            style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 800, fontSize: 15, background: 'none', border: 'none', color: 'var(--color-ink)' }}
          >
            <MapPin size={15} /> {cityName} <ChevronDown size={12} strokeWidth={2.4} />
          </button>
          <button
            style={{ width: 34, height: 34, background: 'var(--color-surface-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}
          >
            <Pencil size={16} />
          </button>
        </div>

        <button className="search-field" style={{ width: '100%', marginTop: 14, textAlign: 'left' }} onClick={onGoToSearch}>
          <SearchIcon size={17} color="var(--color-primary)" />
          <span style={{ fontSize: 14, fontWeight: 800, color: 'var(--color-primary)' }}>{t.home.searchLabelPrefix}</span>
          <span style={{ fontSize: 14, color: 'var(--color-muted)' }}>{t.home.searchLabelValue}</span>
        </button>
      </div>

      <div style={{ flex: 1, padding: '16px 20px 20px', display: 'flex', flexDirection: 'column', gap: 14 }}>
        <div className="card">
          <div style={{ fontSize: 20, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
          <div style={{ fontSize: 17, fontWeight: 800, marginTop: 8 }}>{t.home.tagline}</div>
          <div style={{ fontSize: 13, color: 'var(--color-muted)', marginTop: 2 }}>{t.home.taglineSub}</div>
          <button
            onClick={onGoToSearch}
            style={{ width: '100%', height: 48, marginTop: 14, background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 14, fontWeight: 800, fontSize: 14, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8 }}
          >
            <SearchIcon size={15} /> {t.home.searchByName}
          </button>
        </div>

        <div style={{ fontSize: 16, fontWeight: 900 }}>{t.home.popular}</div>
        <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
          {productsLoading && Array.from({ length: 5 }).map((_, i) => (
            <div key={i} style={{ width: 168, flex: 'none', background: 'var(--color-surface)', borderRadius: 20, padding: 14 }}>
              <div className="skeleton" style={{ width: 148, height: 148, borderRadius: 14 }} />
              <div className="skeleton" style={{ width: '90%', height: 13, borderRadius: 6, marginTop: 10 }} />
              <div className="skeleton" style={{ width: '60%', height: 13, borderRadius: 6, marginTop: 6 }} />
              <div className="skeleton" style={{ width: '100%', height: 40, borderRadius: 12, marginTop: 10 }} />
            </div>
          ))}
          {!productsLoading && products.map((p) => (
            <div key={p.id} style={{ width: 168, flex: 'none', display: 'flex', flexDirection: 'column', background: 'var(--color-surface)', borderRadius: 20, padding: 14 }}>
              <div style={{ flex: 1 }}>
                <ProductImage src={p.imageUrl} alt={p.name} isApproximate={p.isApproximate} size={148} radius={14} />
                <div style={{ fontSize: 14, fontWeight: 800, marginTop: 9, lineHeight: 1.3 }}>{p.name}</div>
                {p.isApproximate && (
                  <div style={{ fontSize: 10, color: '#B87A0E', fontWeight: 700, marginTop: 3, lineHeight: 1.3 }}>
                    {t.common.approximateNote}
                  </div>
                )}
                <div style={{ fontSize: 15, fontWeight: 900, marginTop: 6 }}>
                  {p.fromPrice ? t.common.fromPrice(formatSum(p.fromPrice)) : t.common.noPrice}
                </div>
              </div>
              <button
                onClick={() => addToCart(p)}
                style={{ width: '100%', height: 40, marginTop: 8, background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 12, fontWeight: 800, fontSize: 13 }}
              >
                {t.common.addToCart}
              </button>
            </div>
          ))}
        </div>

        <div className="card" style={{ display: 'flex', gap: 14, alignItems: 'center', padding: 16, borderRadius: 18 }}>
          <div style={{ width: 64, height: 64, background: 'var(--color-border-alt)', borderRadius: 14, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}>
            <Store size={26} />
          </div>
          <div>
            <div style={{ fontSize: 14, fontWeight: 900 }}>{t.home.storesCardTitle}</div>
            <div style={{ fontSize: 12, color: 'var(--color-primary)', fontWeight: 800, marginTop: 4 }}>{t.home.allStores}</div>
          </div>
        </div>

        <div ref={mapSectionRef}>
          <StoreMap ref={mapRef} stores={nearbyStores} center={mapCenter} />
        </div>

        <div style={{ fontSize: 16, fontWeight: 900 }}>
          {coords ? t.home.nearbyStoresTitle : t.home.storesSectionTitle}
        </div>
        {nearbyStores.length === 0 ? (
          <div style={{ fontSize: 13, color: 'var(--color-muted)' }}>{t.home.noStores}</div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {nearbyStores.map((s) => {
              const dist = coords && s.lat != null && s.lng != null ? distanceKm(coords, { lat: s.lat, lng: s.lng }) : null;
              return (
                <div key={s.id} className="card" style={{ padding: 14 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 8 }}>
                    <div style={{ fontSize: 14, fontWeight: 800 }}>{s.name}</div>
                    {dist != null && (
                      <div style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', flex: 'none' }}>
                        {t.home.distanceLabel(dist < 10 ? dist.toFixed(1) : Math.round(dist).toString())}
                      </div>
                    )}
                  </div>
                  <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 4 }}>{s.address}</div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10 }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-muted-dark)', fontWeight: 700 }}>
                      <Clock size={13} /> {t.home.workingHoursLabel(s.workingHoursStart, s.workingHoursEnd)}
                    </div>
                    {s.lat != null && s.lng != null && (
                      <button
                        onClick={() => {
                          mapSectionRef.current?.scrollIntoView({ behavior: 'smooth', block: 'center' });
                          mapRef.current?.flyTo([s.lng as number, s.lat as number]);
                        }}
                        style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', background: 'none', border: 'none', padding: 0 }}
                      >
                        <Navigation size={13} /> {t.home.viewOnMap}
                      </button>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
