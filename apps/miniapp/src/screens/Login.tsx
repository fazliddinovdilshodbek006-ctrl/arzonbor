import { useState } from 'react';
import { ChevronLeft, Send } from 'lucide-react';
import { getTelegramInitData, useTelegramBackButton, usesTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useAuth } from '../state/AuthContext.js';

/**
 * Sign-in (David, 1 Jan 2027: "a code that arrives in Telegram").
 * Inside Telegram it is one tap with the Telegram account. In a browser the
 * ArzonBor bot sends a 6-digit code to the person's Telegram, typed here.
 */
export function Login({ onDone, onBack }: { onDone: () => void; onBack: () => void }) {
  const { t } = useLanguage();
  const { signInWithTelegram, startCodeLogin, verifyCode } = useAuth();
  const inTelegram = Boolean(getTelegramInitData());
  const [busy, setBusy] = useState(false);
  const [nonce, setNonce] = useState<string | null>(null);
  const [code, setCode] = useState('');
  const [error, setError] = useState<string | null>(null);

  useTelegramBackButton(onBack, true);

  const telegram = async () => {
    setBusy(true);
    setError(null);
    const ok = await signInWithTelegram();
    setBusy(false);
    if (ok) onDone();
    else setError(t.login.failed);
  };

  const getCode = async () => {
    setBusy(true);
    setError(null);
    const n = await startCodeLogin();
    setBusy(false);
    if (n) {
      setNonce(n);
      setCode('');
    } else setError(t.login.failed);
  };

  const submit = async () => {
    if (!nonce || code.length !== 6) return;
    setBusy(true);
    setError(null);
    const res = await verifyCode(nonce, code);
    setBusy(false);
    if (res === 'ok') onDone();
    else setError(res === 'wrong' ? t.login.wrongCode : t.login.failed);
  };

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div style={{ padding: '16px 20px 0' }}>
        {!usesTelegramBackButton() && (
          <button onClick={onBack} aria-label="back" style={{ background: 'none', border: 'none', display: 'flex', padding: 0, color: 'var(--color-ink)' }}>
            <ChevronLeft size={24} />
          </button>
        )}
      </div>
      <div style={{ flex: 1, padding: '8px 24px 0' }}>
        <div className="icon-tile" style={{ width: 52, height: 52, borderRadius: 16, marginBottom: 18 }}>
          <Send size={22} />
        </div>
        <h1 style={{ fontSize: 26, fontWeight: 700, margin: '0 0 10px', letterSpacing: '-0.02em' }}>{t.login.title}</h1>
        <p style={{ fontSize: 15, color: 'var(--color-muted-dark)', lineHeight: 1.5, margin: 0 }}>
          {inTelegram ? t.login.telegramBody : t.login.webBody}
        </p>

        {!inTelegram && nonce && (
          <div style={{ marginTop: 26 }}>
            <label htmlFor="login-code" style={{ display: 'block', fontSize: 13, fontWeight: 600, color: 'var(--color-muted-dark)', marginBottom: 8 }}>
              {t.login.codeLabel}
            </label>
            <input
              id="login-code"
              className="code-input"
              inputMode="numeric"
              autoComplete="one-time-code"
              maxLength={6}
              value={code}
              autoFocus
              onChange={(e) => setCode(e.target.value.replace(/\D/g, '').slice(0, 6))}
              onKeyDown={(e) => e.key === 'Enter' && void submit()}
              placeholder="••••••"
            />
            <p style={{ fontSize: 13, color: 'var(--color-muted)', lineHeight: 1.45, margin: '10px 0 0' }}>{t.login.codeHint}</p>
          </div>
        )}
      </div>
      <div style={{ padding: '16px 24px 26px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {error && <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 500 }}>{error}</div>}
        {inTelegram ? (
          <button className="btn btn-primary" disabled={busy} onClick={() => void telegram()}>
            {busy ? t.login.checking : t.login.telegramButton}
          </button>
        ) : nonce ? (
          <>
            <button className="btn btn-primary" disabled={busy || code.length !== 6} onClick={() => void submit()}>
              {busy ? t.login.checking : t.login.submit}
            </button>
            <button className="btn btn-secondary" disabled={busy} onClick={() => void getCode()}>
              {t.login.again}
            </button>
          </>
        ) : (
          <button className="btn btn-primary" disabled={busy} onClick={() => void getCode()} style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8 }}>
            <Send size={18} />
            {t.login.getCode}
          </button>
        )}
      </div>
    </div>
  );
}
