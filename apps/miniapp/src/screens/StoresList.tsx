import { useEffect, useMemo, useState } from 'react';
import { ChevronLeft, Clock, MapPin, Navigation, Search as SearchIcon } from 'lucide-react';
import type { StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useTelegramBackButton } from '../telegram.js';

interface StoresListProps {
  onBack: () => void;
}

export function StoresList({ onBack }: StoresListProps) {
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [query, setQuery] = useState('');
  const { t } = useLanguage();

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  useTelegramBackButton(onBack, true);

  const visibleStores = useMemo(() => {
    const active = stores.filter((s) => s.status === 'ACTIVE');
    const q = query.trim().toLowerCase();
    if (!q) return active;
    return active.filter((s) => s.name.toLowerCase().includes(q) || s.address.toLowerCase().includes(q));
  }, [stores, query]);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="top-header">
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
      </div>

      <div style={{ flex: 1, padding: '14px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {visibleStores.length === 0 ? (
          <div style={{ fontSize: 13, color: 'var(--color-muted)', textAlign: 'center', marginTop: 24 }}>
            {t.storesList.noResults}
          </div>
        ) : (
          visibleStores.map((s) => (
            <div key={s.id} className="card" style={{ padding: 14 }}>
              <div style={{ fontSize: 14, fontWeight: 800 }}>{s.name}</div>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 6, marginTop: 6 }}>
                <MapPin size={13} color="var(--color-muted)" style={{ flex: 'none', marginTop: 2 }} />
                <span style={{ fontSize: 12, color: 'var(--color-muted)' }}>{s.address}</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: 'var(--color-muted-dark)', fontWeight: 700 }}>
                  <Clock size={13} /> {t.home.workingHoursLabel(s.workingHoursStart, s.workingHoursEnd)}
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
            </div>
          ))
        )}
      </div>
    </div>
  );
}
