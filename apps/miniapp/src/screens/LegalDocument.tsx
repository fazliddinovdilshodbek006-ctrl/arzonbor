import { ChevronLeft } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';
import { PRIVACY_POLICY, TERMS_OF_USE } from '../legal/content.js';
import { deepToCyrillic } from '../i18n/cyrillic.js';
import { useTelegramBackButton, usesTelegramBackButton } from '../telegram.js';

export type LegalDocKind = 'terms' | 'privacy';

export function LegalDocument({
  kind,
  onBack,
  onAgree,
}: {
  kind: LegalDocKind;
  onBack: () => void;
  onAgree?: () => void;
}) {
  const { language, choice, t } = useLanguage();
  const docs = kind === 'terms' ? TERMS_OF_USE : PRIVACY_POLICY;
  const doc = choice === 'uz-cyrl' ? deepToCyrillic(docs.uz) : docs[language];

  useTelegramBackButton(onBack, true);

  return (
    <div className="screen">
      <div style={{ padding: '16px 20px 0', display: 'flex', alignItems: 'center', gap: 8 }}>
        {!usesTelegramBackButton() && (
          <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
            <ChevronLeft size={22} />
          </button>
        )}
        <h1 style={{ fontSize: 18, fontWeight: 700, margin: 0 }}>{doc.title}</h1>
      </div>

      <div style={{ flex: 1, overflowY: 'auto', padding: '16px 20px 20px' }}>
        <div style={{ fontSize: 12, color: 'var(--color-muted)', marginBottom: 14 }}>{doc.effectiveDate}</div>
        <p style={{ fontSize: 14, color: 'var(--color-muted-dark)', lineHeight: 1.55, marginBottom: 18 }}>{doc.intro}</p>

        {doc.sections.map((section) => (
          <div key={section.heading} style={{ marginBottom: 16 }}>
            <div style={{ fontSize: 14, fontWeight: 600, marginBottom: 4 }}>{section.heading}</div>
            <p style={{ fontSize: 14, color: 'var(--color-muted-dark)', lineHeight: 1.55, margin: 0 }}>{section.body}</p>
          </div>
        ))}

        <p style={{ fontSize: 13, fontWeight: 500, marginTop: 10 }}>{doc.contact}</p>
      </div>

      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" onClick={() => (onAgree ? onAgree() : onBack())}>
          {onAgree ? t.legal.agree : t.legal.close}
        </button>
      </div>
    </div>
  );
}
