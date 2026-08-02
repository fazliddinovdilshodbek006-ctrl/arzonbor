import { useState } from 'react';
import { ChevronLeft, Search as SearchIcon, ShoppingBag, BookmarkCheck } from 'lucide-react';
import { UzbekistanFlag } from '../components/Flags.js';
import { useTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';

const BENEFIT_ICONS = [SearchIcon, BookmarkCheck, ShoppingBag];

export function LoginPhone({
  onSubmit,
  onBack,
}: {
  onSubmit: (phone: string) => Promise<void>;
  onBack: () => void;
}) {
  const [phone, setPhone] = useState('');
  const [sending, setSending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const { t } = useLanguage();
  const benefits = t.loginPhone.benefits.map((b, i) => ({ ...b, Icon: BENEFIT_ICONS[i] }));

  useTelegramBackButton(onBack, true);

  return (
    <div className="screen">
      <div style={{ padding: '16px 24px 0' }}>
        <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
          <ChevronLeft size={22} />
        </button>
      </div>
      <div style={{ flex: 1, padding: '0 24px' }}>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '0 0 8px', lineHeight: 1.25 }}>
          {t.loginPhone.title}
        </h1>
        <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          {t.loginPhone.body}
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, marginTop: 20 }}>
          {benefits.map(({ Icon, title, body }) => (
            <div key={title} style={{ display: 'flex', gap: 12 }}>
              <div className="icon-tile" style={{ width: 40, height: 40, flex: 'none' }}>
                <Icon size={18} />
              </div>
              <div>
                <div style={{ fontWeight: 800, fontSize: 15 }}>{title}</div>
                <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 3, lineHeight: 1.4 }}>{body}</div>
              </div>
            </div>
          ))}
        </div>

        <div style={{ fontSize: 14, fontWeight: 800, marginTop: 22, marginBottom: 8 }}>{t.loginPhone.phoneLabel}</div>
        <div style={{ height: 56, background: 'var(--color-surface-alt)', borderRadius: 16, display: 'flex', alignItems: 'center', padding: '0 16px', gap: 8 }}>
          <UzbekistanFlag width={24} height={16} />
          <span style={{ fontSize: 16, fontWeight: 700 }}>+998</span>
          <input
            value={phone}
            onChange={(e) => setPhone(e.target.value.replace(/\D/g, '').slice(0, 9))}
            placeholder={t.loginPhone.phonePlaceholder}
            inputMode="numeric"
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 16, flex: 1, color: 'var(--color-ink)' }}
          />
        </div>
      </div>
      <div style={{ padding: '16px 24px 26px' }}>
        {error && (
          <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 700, marginBottom: 10 }}>{error}</div>
        )}
        <button
          className="btn btn-primary"
          disabled={phone.length < 9 || sending}
          onClick={async () => {
            setError(null);
            setSending(true);
            try {
              await onSubmit(`+998${phone}`);
            } catch {
              setError(t.loginPhone.sendError);
            } finally {
              setSending(false);
            }
          }}
        >
          {t.loginPhone.submit}
        </button>
      </div>
    </div>
  );
}
