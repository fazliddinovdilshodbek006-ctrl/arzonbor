import { Check } from 'lucide-react';
import { UzbekistanFlag, RussiaFlag, UkFlag } from './Flags.js';
import { useLanguage, type Language } from '../i18n/LanguageContext.js';
import { Sheet } from './Sheet.js';

const OPTIONS: { id: Language; label: string; Flag: typeof UzbekistanFlag }[] = [
  { id: 'uz', label: "O'zbekcha", Flag: UzbekistanFlag },
  { id: 'ru', label: 'Русский', Flag: RussiaFlag },
  { id: 'en', label: 'English', Flag: UkFlag },
];

export function LanguagePicker({ onClose }: { onClose: () => void }) {
  const { language, setLanguage, t } = useLanguage();

  return (
    <Sheet title={t.profile.languageLabel} onClose={onClose} size="auto">
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10, paddingBottom: 8 }}>
        {OPTIONS.map(({ id, label, Flag }) => {
          const isSelected = language === id;
          return (
            <button
              key={id}
              className={`option-row${isSelected ? ' selected' : ''}`}
              onClick={() => {
                setLanguage(id);
                onClose();
              }}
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
    </Sheet>
  );
}
