import { Check } from 'lucide-react';
import { UzbekistanFlag, RussiaFlag, UkFlag } from './Flags.js';
import { LANGUAGE_CHOICE_LABELS, useLanguage, type LanguageChoice } from '../i18n/LanguageContext.js';
import { Sheet } from './Sheet.js';

const OPTIONS: { id: LanguageChoice; label: string; hint?: string; Flag: typeof UzbekistanFlag }[] = [
  { id: 'uz', label: LANGUAGE_CHOICE_LABELS.uz, hint: 'Lotin', Flag: UzbekistanFlag },
  { id: 'uz-cyrl', label: LANGUAGE_CHOICE_LABELS['uz-cyrl'], hint: 'Кирилл', Flag: UzbekistanFlag },
  { id: 'ru', label: LANGUAGE_CHOICE_LABELS.ru, Flag: RussiaFlag },
  { id: 'en', label: LANGUAGE_CHOICE_LABELS.en, Flag: UkFlag },
];

export function LanguagePicker({ onClose }: { onClose: () => void }) {
  const { choice, setChoice, t } = useLanguage();

  return (
    <Sheet title={t.profile.languageLabel} onClose={onClose} size="auto">
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10, paddingBottom: 8 }}>
        {OPTIONS.map(({ id, label, hint, Flag }) => {
          const isSelected = choice === id;
          return (
            <button
              key={id}
              className={`option-row${isSelected ? ' selected' : ''}`}
              onClick={() => {
                setChoice(id);
                onClose();
              }}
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
    </Sheet>
  );
}
