import { useState } from 'react';
import { Check, Globe } from 'lucide-react';
import { UzbekistanFlag, RussiaFlag, UkFlag } from '../components/Flags.js';
import { ProgressDots } from '../components/ProgressDots.js';
import { translations, type Language } from '../i18n/translations.js';

const OPTIONS: { id: Language; label: string; Flag: typeof UzbekistanFlag }[] = [
  { id: 'uz', label: "O'zbekcha", Flag: UzbekistanFlag },
  { id: 'ru', label: 'Русский', Flag: RussiaFlag },
  { id: 'en', label: 'English', Flag: UkFlag },
];

export function LanguageSelect({ onContinue }: { onContinue: (lang: Language) => void }) {
  const [selected, setSelected] = useState<Language>('uz');

  return (
    <div className="screen">
      <div style={{ flex: 1, padding: '52px 24px 0', display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
        <div className="icon-tile" style={{ width: 64, height: 64 }}>
          <Globe size={28} />
        </div>
        <h1 style={{ fontSize: 26, fontWeight: 900, margin: '18px 0 6px' }}>Tilni tanlang</h1>
        <div style={{ fontSize: 13, color: 'var(--color-muted)' }}>Tilni tanlang · Choose a language</div>

        <div style={{ width: '100%', marginTop: 28, display: 'flex', flexDirection: 'column', gap: 12 }}>
          {OPTIONS.map(({ id, label, Flag }) => {
            const isSelected = selected === id;
            return (
              <button
                key={id}
                className={`option-row${isSelected ? ' selected' : ''}`}
                onClick={() => setSelected(id)}
                style={{ color: isSelected ? 'var(--color-primary)' : 'var(--color-ink)' }}
              >
                <span style={{ display: 'flex', alignItems: 'center', gap: 12, fontWeight: 800, fontSize: 16 }}>
                  <Flag />
                  {label}
                </span>
                {isSelected && (
                  <span
                    style={{
                      width: 22,
                      height: 22,
                      background: 'var(--color-primary)',
                      borderRadius: '50%',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                    }}
                  >
                    <Check size={12} color="var(--color-on-primary)" strokeWidth={3} />
                  </span>
                )}
              </button>
            );
          })}
        </div>
      </div>

      <ProgressDots total={4} activeIndex={0} />
      <div style={{ padding: '0 20px 26px' }}>
        <button className="btn btn-primary" onClick={() => onContinue(selected)}>
          {translations[selected].onboarding.language.continue}
        </button>
      </div>
    </div>
  );
}
