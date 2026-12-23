import { useState } from 'react';
import { Check, Globe } from 'lucide-react';
import { UzbekistanFlag, RussiaFlag, UkFlag } from '../components/Flags.js';
import { ProgressDots } from '../components/ProgressDots.js';
import { translations } from '../i18n/translations.js';
import { LANGUAGE_CHOICE_LABELS, type LanguageChoice } from '../i18n/LanguageContext.js';
import { uzbekToCyrillic } from '../i18n/cyrillic.js';
import { getTelegramUser } from '../telegram.js';

// Uzbek comes in two scripts; the whole app (texts and product names) follows the choice.
const OPTIONS: { id: LanguageChoice; label: string; hint?: string; Flag: typeof UzbekistanFlag }[] = [
  { id: 'uz', label: LANGUAGE_CHOICE_LABELS.uz, hint: 'Lotin', Flag: UzbekistanFlag },
  { id: 'uz-cyrl', label: LANGUAGE_CHOICE_LABELS['uz-cyrl'], hint: 'Кирилл', Flag: UzbekistanFlag },
  { id: 'ru', label: LANGUAGE_CHOICE_LABELS.ru, Flag: RussiaFlag },
  { id: 'en', label: LANGUAGE_CHOICE_LABELS.en, Flag: UkFlag },
];

function continueLabel(choice: LanguageChoice): string {
  if (choice === 'uz-cyrl') return uzbekToCyrillic(translations.uz.onboarding.language.continue);
  return translations[choice].onboarding.language.continue;
}

/** Starts on the language the person's Telegram is set to; Uzbek (Latin) otherwise. */
function telegramLanguage(): LanguageChoice {
  const code = getTelegramUser()?.language_code?.toLowerCase() ?? '';
  if (code.startsWith('ru')) return 'ru';
  if (code.startsWith('en')) return 'en';
  return 'uz';
}

export function LanguageSelect({ onContinue }: { onContinue: (choice: LanguageChoice) => void }) {
  const [selected, setSelected] = useState<LanguageChoice>(telegramLanguage);

  return (
    <div className="screen">
      <div style={{ flex: 1, padding: '52px 24px 0', display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
        <div className="icon-tile" style={{ width: 64, height: 64 }}>
          <Globe size={28} />
        </div>
        <h1 style={{ fontSize: 26, fontWeight: 900, margin: '18px 0 6px' }}>Tilni tanlang</h1>
        <div style={{ fontSize: 13, color: 'var(--color-muted)' }}>Tilni tanlang · Choose a language</div>

        <div style={{ width: '100%', marginTop: 28, display: 'flex', flexDirection: 'column', gap: 12 }}>
          {OPTIONS.map(({ id, label, hint, Flag }) => {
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
                  {hint && <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--color-muted)' }}>{hint}</span>}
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
          {continueLabel(selected)}
        </button>
      </div>
    </div>
  );
}
