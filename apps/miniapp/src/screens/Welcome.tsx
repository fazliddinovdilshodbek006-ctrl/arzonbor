import { LogoMark } from '../components/Logo.js';
import { ProgressDots } from '../components/ProgressDots.js';
import { useLanguage } from '../i18n/LanguageContext.js';

export function Welcome({ onNext, onSkip }: { onNext: () => void; onSkip: () => void }) {
  const { t } = useLanguage();

  return (
    <div className="screen">
      <div style={{ display: 'flex', justifyContent: 'flex-end', padding: '6px 20px' }}>
        <button
          onClick={onSkip}
          style={{ background: 'none', border: 'none', fontSize: 14, fontWeight: 700, color: 'var(--color-muted)' }}
        >
          {t.onboarding.welcome.skip}
        </button>
      </div>

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 28px', textAlign: 'center' }}>
        <LogoMark size={120} />
        <div style={{ marginTop: 20, fontSize: 28, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '22px 0 10px', lineHeight: 1.25 }}>
          {t.onboarding.welcome.title}
        </h1>
        <p style={{ fontSize: 15, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          {t.onboarding.welcome.body}
        </p>
      </div>

      <ProgressDots total={4} activeIndex={1} />
      <div style={{ padding: '14px 20px 26px' }}>
        <button className="btn btn-primary" onClick={onNext}>
          {t.onboarding.welcome.next}
        </button>
      </div>
    </div>
  );
}
