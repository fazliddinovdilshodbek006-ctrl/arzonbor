import { useState } from 'react';
import { ChevronLeft, Phone, ShieldCheck, ShoppingBag } from 'lucide-react';
import { useTelegramBackButton, usesTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useAuth, type SharePhoneResult } from '../state/AuthContext.js';

const BENEFIT_ICONS = [ShieldCheck, ShoppingBag];

/**
 * Links the user's phone number through Telegram's own "Share phone number"
 * dialog. There is no typed number and no code: Telegram hands over the
 * number of the account that is using the app, so it can't be someone else's.
 */
export function LoginPhone({ onDone, onBack }: { onDone: () => void; onBack: () => void }) {
  const [sharing, setSharing] = useState(false);
  const [result, setResult] = useState<SharePhoneResult | null>(null);
  const { t } = useLanguage();
  const { sharePhone } = useAuth();
  const benefits = t.loginPhone.benefits.map((b, i) => ({ ...b, Icon: BENEFIT_ICONS[i] }));

  useTelegramBackButton(onBack, true);

  const message =
    result === 'cancelled' ? t.loginPhone.cancelled
    : result === 'unsupported' ? t.loginPhone.unsupported
    : result === 'error' ? t.loginPhone.error
    : null;

  return (
    <div className="screen">
      <div style={{ padding: '16px 24px 0' }}>
        {!usesTelegramBackButton() && (
          <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
            <ChevronLeft size={22} />
          </button>
        )}
      </div>
      <div style={{ flex: 1, padding: '0 24px' }}>
        <h1 style={{ fontSize: 24, fontWeight: 700, margin: '0 0 8px', lineHeight: 1.25 }}>{t.loginPhone.title}</h1>
        <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>{t.loginPhone.body}</p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, marginTop: 20 }}>
          {benefits.map(({ Icon, title, body }) => (
            <div key={title} style={{ display: 'flex', gap: 12 }}>
              <div className="icon-tile" style={{ width: 40, height: 40, flex: 'none' }}>
                <Icon size={18} />
              </div>
              <div>
                <div style={{ fontWeight: 600, fontSize: 15 }}>{title}</div>
                <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 3, lineHeight: 1.4 }}>{body}</div>
              </div>
            </div>
          ))}
        </div>
      </div>
      <div style={{ padding: '16px 24px 26px' }}>
        {message && (
          <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 500, marginBottom: 10 }}>{message}</div>
        )}
        <button
          className="btn btn-primary"
          disabled={sharing}
          style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8 }}
          onClick={async () => {
            setResult(null);
            setSharing(true);
            const res = await sharePhone();
            setSharing(false);
            if (res === 'ok') onDone();
            else setResult(res);
          }}
        >
          <Phone size={18} />
          {sharing ? t.loginPhone.sharing : t.loginPhone.shareButton}
        </button>
      </div>
    </div>
  );
}
