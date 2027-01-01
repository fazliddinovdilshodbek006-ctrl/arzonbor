import { BrandLogo } from '../components/Logo.js';
import { ProgressDots } from '../components/ProgressDots.js';
import { useLanguage } from '../i18n/LanguageContext.js';

export function Welcome({ onNext }: { onNext: () => void }) {
  const { t } = useLanguage();

  return (
    <div className="screen">
      {/* No "O'tkazib yuborish" here: it led to the same next screen as "Keyingisi". */}

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 28px', textAlign: 'center' }}>
        <BrandLogo height={118} />
        <h1 style={{ fontSize: 24, fontWeight: 700, margin: '22px 0 10px', lineHeight: 1.25 }}>
          {t.onboarding.welcome.title}
        </h1>
        <p style={{ fontSize: 15, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          {t.onboarding.welcome.body}
        </p>
      </div>

      <ProgressDots total={4} activeIndex={1} />
      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" onClick={onNext}>
          {t.onboarding.welcome.next}
        </button>
      </div>
    </div>
  );
}
