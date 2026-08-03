import { useEffect, useRef, useState } from 'react';
import { ChevronLeft } from 'lucide-react';
import { useTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';

const CODE_LENGTH = 6;
const RESEND_SECONDS = 56;

export function OtpEntry({
  phone,
  onVerify,
  onResend,
  onBack,
}: {
  phone: string;
  onVerify: (otp: string) => Promise<void>;
  onResend: () => Promise<void>;
  onBack: () => void;
}) {
  const [digits, setDigits] = useState<string[]>(Array(CODE_LENGTH).fill(''));
  const [secondsLeft, setSecondsLeft] = useState(RESEND_SECONDS);
  const [error, setError] = useState<string | null>(null);
  const inputRefs = useRef<(HTMLInputElement | null)[]>([]);
  const { t } = useLanguage();

  useTelegramBackButton(onBack, true);

  useEffect(() => {
    if (secondsLeft <= 0) return;
    const timer = setTimeout(() => setSecondsLeft((s) => s - 1), 1000);
    return () => clearTimeout(timer);
  }, [secondsLeft]);

  const handleChange = (index: number, value: string) => {
    const digit = value.replace(/\D/g, '').slice(-1);
    const next = [...digits];
    next[index] = digit;
    setDigits(next);
    setError(null);

    if (digit && index < CODE_LENGTH - 1) inputRefs.current[index + 1]?.focus();

    if (next.every((d) => d !== '')) {
      onVerify(next.join('')).catch(() => setError(t.otp.wrongCode));
    }
  };

  const handleKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace' && !digits[index] && index > 0) {
      inputRefs.current[index - 1]?.focus();
    }
  };

  const minutes = Math.floor(secondsLeft / 60);
  const seconds = String(secondsLeft % 60).padStart(2, '0');

  return (
    <div className="screen">
      <div style={{ padding: '20px 24px 0' }}>
        <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
          <ChevronLeft size={22} />
        </button>
      </div>
      <div style={{ padding: '20px 24px 26px', flex: 1, display: 'flex', flexDirection: 'column' }}>
        <h1 style={{ fontSize: 26, fontWeight: 900, margin: '0 0 10px' }}>{t.otp.title}</h1>
        <div style={{ fontSize: 14, color: 'var(--color-muted)' }}>{t.otp.subtitle}</div>
        <div style={{ fontSize: 16, fontWeight: 900, marginTop: 2 }}>{phone}</div>

        <div style={{ display: 'flex', gap: 10, marginTop: 22 }}>
          {digits.map((digit, i) => (
            <input
              key={i}
              ref={(el) => (inputRefs.current[i] = el)}
              value={digit}
              onChange={(e) => handleChange(i, e.target.value)}
              onKeyDown={(e) => handleKeyDown(i, e)}
              inputMode="numeric"
              maxLength={1}
              style={{
                width: 44,
                height: 56,
                borderRadius: 14,
                textAlign: 'center',
                fontSize: 20,
                fontWeight: 800,
                border: i === 0 || digit ? '2px solid var(--color-primary)' : 'none',
                background: i === 0 || digit ? 'var(--color-surface)' : 'var(--color-surface-alt)',
                outline: 'none',
              }}
            />
          ))}
        </div>

        {error && <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 700, marginTop: 12 }}>{error}</div>}

        <div style={{ marginTop: 'auto', textAlign: 'center', fontSize: 14, color: 'var(--color-muted)', fontWeight: 700 }}>
          {secondsLeft > 0
            ? t.otp.resendLabel(`${minutes}:${seconds}`)
            : null}
        </div>
        {secondsLeft <= 0 && (
          <button
            onClick={() => {
              setSecondsLeft(RESEND_SECONDS);
              onResend().catch(() => setError(t.loginPhone.sendError));
            }}
            className="pill"
            style={{ textAlign: 'center', marginTop: 14, background: 'var(--color-surface-alt)', border: 'none', padding: 12, fontWeight: 800, fontSize: 14 }}
          >
            {t.otp.resendButton}
          </button>
        )}
      </div>
    </div>
  );
}
