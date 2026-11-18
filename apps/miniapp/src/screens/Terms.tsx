import { useState } from 'react';
import { ChevronRight, ShieldCheck } from 'lucide-react';
import { ProgressDots } from '../components/ProgressDots.js';
import { useTelegramBackButton } from '../telegram.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { LegalDocument, type LegalDocKind } from './LegalDocument.js';
import { useScrollReset } from '../hooks/useScrollReset.js';

function CheckboxRow({ label, checked, onOpen }: { label: string; checked: boolean; onOpen: () => void }) {
  return (
    <button
      onClick={onOpen}
      style={{
        width: '100%',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        background: 'var(--color-surface-alt)',
        border: 'none',
        borderRadius: 16,
        padding: '14px 16px',
      }}
    >
      <span style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
        <span
          style={{
            width: 24,
            height: 24,
            borderRadius: '50%',
            border: checked ? 'none' : '2px solid var(--color-border-strong)',
            background: checked ? 'var(--color-primary)' : 'var(--color-surface)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: 'var(--color-on-primary)',
            fontSize: 12,
            flex: 'none',
          }}
        >
          {checked && '✓'}
        </span>
        <span style={{ fontWeight: 700, fontSize: 15, color: 'var(--color-ink)', textAlign: 'left' }}>{label}</span>
      </span>
      <ChevronRight size={16} color="var(--color-muted)" />
    </button>
  );
}

export function Terms({ onNext, onBack }: { onNext: () => void; onBack: () => void }) {
  const [acceptedTerms, setAcceptedTerms] = useState(false);
  const [acceptedPrivacy, setAcceptedPrivacy] = useState(false);
  const [openDoc, setOpenDoc] = useState<LegalDocKind | null>(null);
  const canContinue = acceptedTerms && acceptedPrivacy;
  const { t } = useLanguage();

  useScrollReset([openDoc]);

  useTelegramBackButton(onBack, openDoc === null);

  if (openDoc) {
    return (
      <LegalDocument
        kind={openDoc}
        onBack={() => setOpenDoc(null)}
        onAgree={() => {
          if (openDoc === 'terms') setAcceptedTerms(true);
          else setAcceptedPrivacy(true);
          setOpenDoc(null);
        }}
      />
    );
  }

  return (
    <div className="screen">
      <div style={{ flex: 1, padding: '36px 24px 0', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div className="icon-tile" style={{ width: 64, height: 64 }}>
          <ShieldCheck size={26} />
        </div>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '16px 0 20px' }}>{t.onboarding.terms.title}</h1>
        <div style={{ width: '100%', textAlign: 'left', fontSize: 14, fontWeight: 800, marginBottom: 10 }}>
          {t.onboarding.terms.sectionLabel}
        </div>
        <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 10 }}>
          <CheckboxRow
            label={t.onboarding.terms.termsRow}
            checked={acceptedTerms}
            onOpen={() => setOpenDoc('terms')}
          />
          <CheckboxRow
            label={t.onboarding.terms.privacyRow}
            checked={acceptedPrivacy}
            onOpen={() => setOpenDoc('privacy')}
          />
        </div>
        <p style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 20, lineHeight: 1.5 }}>
          {t.onboarding.terms.footnote}
        </p>
      </div>

      <ProgressDots total={4} activeIndex={2} />
      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" disabled={!canContinue} onClick={onNext}>
          {t.onboarding.terms.next}
        </button>
      </div>
    </div>
  );
}
