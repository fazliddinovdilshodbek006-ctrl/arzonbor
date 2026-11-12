import { CheckCircle2, ClipboardList } from 'lucide-react';
import { useAuth } from '../state/AuthContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';

/**
 * Ordering / reservations aren't live until stores are connected, so this
 * tab says so plainly instead of showing a login wall that leads nowhere.
 */
export function Orders({ onConnectPhone }: { onConnectPhone: () => void }) {
  const { user } = useAuth();
  const { t } = useLanguage();

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="page-header">
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.orders.title}</h2>
      </div>

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 28px', textAlign: 'center' }}>
        <div className="icon-tile" style={{ width: 96, height: 96, borderRadius: '50%' }}>
          <ClipboardList size={38} />
        </div>
        <h2 style={{ fontSize: 21, fontWeight: 900, margin: '18px 0 10px' }}>{t.orders.comingSoonTitle}</h2>
        <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>{t.orders.comingSoonBody}</p>

        {user?.phone ? (
          <div style={{ marginTop: 18, display: 'flex', alignItems: 'center', gap: 6, fontSize: 13, fontWeight: 800, color: 'var(--color-primary)' }}>
            <CheckCircle2 size={16} /> {t.orders.phoneConnected(user.phone)}
          </div>
        ) : (
          <div className="card" style={{ marginTop: 20, padding: 16, width: '100%' }}>
            <p style={{ fontSize: 13, color: 'var(--color-muted-dark)', lineHeight: 1.5, margin: 0 }}>{t.orders.phoneHint}</p>
            <button
              onClick={onConnectPhone}
              style={{ width: '100%', height: 48, marginTop: 12, background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 14, fontWeight: 800, fontSize: 14 }}
            >
              {t.orders.connectPhone}
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
