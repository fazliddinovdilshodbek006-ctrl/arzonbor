import { useState } from 'react';
import { ChevronRight, ShieldCheck } from 'lucide-react';
import { ProgressDots } from '../components/ProgressDots.js';
import { useTelegramBackButton } from '../telegram.js';

function CheckboxRow({ label, checked, onToggle }: { label: string; checked: boolean; onToggle: () => void }) {
  return (
    <div
      style={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        background: 'var(--color-surface-alt)',
        borderRadius: 16,
        padding: '14px 16px',
      }}
    >
      <button
        onClick={onToggle}
        style={{ display: 'flex', alignItems: 'center', gap: 12, background: 'none', border: 'none', padding: 0 }}
      >
        <span
          style={{
            width: 24,
            height: 24,
            borderRadius: '50%',
            border: checked ? 'none' : '2px solid var(--color-border-strong)',
            background: checked ? 'var(--color-primary)' : '#fff',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: '#fff',
            fontSize: 12,
          }}
        >
          {checked && '✓'}
        </span>
        <span style={{ fontWeight: 700, fontSize: 15, color: 'var(--color-ink)' }}>{label}</span>
      </button>
      <ChevronRight size={16} color="var(--color-muted)" />
    </div>
  );
}

export function Terms({ onNext, onBack }: { onNext: () => void; onBack: () => void }) {
  const [acceptedTerms, setAcceptedTerms] = useState(false);
  const [acceptedPrivacy, setAcceptedPrivacy] = useState(false);
  const canContinue = acceptedTerms && acceptedPrivacy;

  useTelegramBackButton(onBack, true);

  return (
    <div className="screen">
      <div style={{ flex: 1, padding: '36px 24px 0', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div className="icon-tile" style={{ width: 64, height: 64 }}>
          <ShieldCheck size={26} />
        </div>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '16px 0 20px' }}>Xizmat qoidalari</h1>
        <div style={{ width: '100%', textAlign: 'left', fontSize: 14, fontWeight: 800, marginBottom: 10 }}>
          Qoidalarni qabul qilaman:
        </div>
        <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 10 }}>
          <CheckboxRow
            label="Xizmatdan foydalanish qoidalari"
            checked={acceptedTerms}
            onToggle={() => setAcceptedTerms((v) => !v)}
          />
          <CheckboxRow
            label="Maxfiylik siyosati"
            checked={acceptedPrivacy}
            onToggle={() => setAcceptedPrivacy((v) => !v)}
          />
        </div>
        <p style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 20, lineHeight: 1.5 }}>
          «Keyingisi» tugmasini bosish bilan siz bu hujjatlarga rozilik bildirasiz.
        </p>
      </div>

      <ProgressDots total={3} activeIndex={1} />
      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" disabled={!canContinue} onClick={onNext}>
          Keyingisi
        </button>
      </div>
    </div>
  );
}
