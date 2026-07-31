import { useState } from 'react';
import { MapPin, RotateCw } from 'lucide-react';
import { ProgressDots } from '../components/ProgressDots.js';
import { requestTelegramLocation, useTelegramBackButton } from '../telegram.js';

type CheckState = 'idle' | 'checking' | 'granted' | 'unavailable';

export function LocationPermission({ onStart, onBack }: { onStart: () => void; onBack: () => void }) {
  const [state, setState] = useState<CheckState>('idle');

  useTelegramBackButton(onBack, true);

  const checkLocation = async () => {
    setState('checking');
    const location = await requestTelegramLocation();
    setState(location ? 'granted' : 'unavailable');
  };

  return (
    <div className="screen">
      <div style={{ flex: 1, padding: '36px 24px 0', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div className="icon-tile" style={{ width: 80, height: 80, borderRadius: '50%' }}>
          <MapPin size={32} />
        </div>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '18px 0 10px' }}>Yaqin atrofdagi do'konlar</h1>
        <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          Geolokatsiya eng yaqin va eng arzon do'konlarni topishga yordam beradi.
        </p>

        {state !== 'granted' && (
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
            Telegram'da <strong>@Arzon_bor_bot</strong> botini oching va bot sozlamalarida geolokatsiyaga ruxsat
            bering.
          </div>
        )}

        {state === 'checking' && (
          <div style={{ marginTop: 20, color: 'var(--color-muted)', fontSize: 14, fontWeight: 700, display: 'flex', alignItems: 'center', gap: 6 }}>
            <RotateCw size={16} className="spin" /> Tanlovingiz kutilmoqda…
          </div>
        )}
        {state === 'granted' && (
          <div style={{ marginTop: 20, color: 'var(--color-primary)', fontSize: 14, fontWeight: 800 }}>
            Joylashuv aniqlandi
          </div>
        )}

        <button
          onClick={checkLocation}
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
          Geolokatsiyani tekshirish
        </button>
      </div>

      <ProgressDots total={3} activeIndex={2} />
      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" onClick={onStart}>
          Boshlash
        </button>
      </div>
    </div>
  );
}
