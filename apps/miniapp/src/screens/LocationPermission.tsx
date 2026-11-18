import { useEffect } from 'react';
import { MapPin, RotateCw } from 'lucide-react';
import { ProgressDots } from '../components/ProgressDots.js';
import { useTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useLocation } from '../state/LocationContext.js';

export function LocationPermission({ onStart, onBack }: { onStart: () => void; onBack: () => void }) {
  const { t } = useLanguage();
  const { status, refresh } = useLocation();

  useTelegramBackButton(onBack, true);

  useEffect(() => {
    refresh();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div className="screen">
      <div style={{ flex: 1, padding: '36px 24px 0', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div className="icon-tile" style={{ width: 80, height: 80, borderRadius: '50%' }}>
          <MapPin size={32} />
        </div>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '18px 0 10px' }}>{t.onboarding.location.title}</h1>
        <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          {t.onboarding.location.body}
        </p>

        {status !== 'granted' && (
          <div
            style={{
              width: '100%',
              background: 'var(--color-surface-alt)',
              borderRadius: 16,
              padding: 16,
              marginTop: 20,
              fontSize: 13,
              color: 'var(--color-muted-dark)',
              lineHeight: 1.5,
              textAlign: 'left',
            }}
          >
            {t.onboarding.location.hint}
          </div>
        )}

        {status === 'checking' && (
          <div style={{ marginTop: 20, color: 'var(--color-muted)', fontSize: 14, fontWeight: 700, display: 'flex', alignItems: 'center', gap: 6 }}>
            <RotateCw size={16} className="spin" /> {t.onboarding.location.checking}
          </div>
        )}
        {status === 'granted' && (
          <div style={{ marginTop: 20, color: 'var(--color-primary)', fontSize: 14, fontWeight: 800 }}>
            {t.onboarding.location.granted}
          </div>
        )}

        {status === 'unavailable' && (
          <button
            onClick={refresh}
            className="pill"
            style={{
              marginTop: 14,
              background: 'var(--color-surface-alt)',
              border: 'none',
              padding: '12px 20px',
              fontWeight: 800,
              fontSize: 14,
            }}
          >
            {t.onboarding.location.checkButton}
          </button>
        )}
      </div>

      <ProgressDots total={4} activeIndex={3} />
      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" onClick={onStart}>
          {t.onboarding.location.start}
        </button>
      </div>
    </div>
  );
}
