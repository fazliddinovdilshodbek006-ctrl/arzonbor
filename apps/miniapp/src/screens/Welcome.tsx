import { LogoMark } from '../components/Logo.js';
import { ProgressDots } from '../components/ProgressDots.js';

export function Welcome({ onNext, onSkip }: { onNext: () => void; onSkip: () => void }) {
  return (
    <div className="screen">
      <div style={{ display: 'flex', justifyContent: 'flex-end', padding: '6px 20px' }}>
        <button
          onClick={onSkip}
          style={{ background: 'none', border: 'none', fontSize: 14, fontWeight: 700, color: 'var(--color-muted)' }}
        >
          O'tkazib yuborish
        </button>
      </div>

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 28px', textAlign: 'center' }}>
        <LogoMark size={120} />
        <div style={{ marginTop: 20, fontSize: 28, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '22px 0 10px', lineHeight: 1.25 }}>
          ArzonBor'ga xush kelibsiz!
        </h1>
        <p style={{ fontSize: 15, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          O'zbekistondagi eng yirik oziq-ovqat narxi qidirish xizmati. Yaqinrog'ini va arzonrog'ini izlash uchun
          2 500 dan ortiq do'kondagi narxlarni solishtiramiz.
        </p>
      </div>

      <ProgressDots total={4} activeIndex={1} />
      <div style={{ padding: '14px 20px 26px' }}>
        <button className="btn btn-primary" onClick={onNext}>
          Keyingisi
        </button>
      </div>
    </div>
  );
}
