import { Check, X } from 'lucide-react';
import { UzbekistanFlag, RussiaFlag, UkFlag } from './Flags.js';
import { useLanguage, type Language } from '../i18n/LanguageContext.js';

const OPTIONS: { id: Language; label: string; Flag: typeof UzbekistanFlag }[] = [
  { id: 'uz', label: "O'zbekcha", Flag: UzbekistanFlag },
  { id: 'ru', label: 'Русский', Flag: RussiaFlag },
  { id: 'en', label: 'English', Flag: UkFlag },
];

export function LanguagePicker({ onClose }: { onClose: () => void }) {
  const { language, setLanguage, t } = useLanguage();

  return (
    <>
      <div className="sheet-scrim" onClick={onClose} />
      <div className="sheet" style={{ top: 'auto', bottom: 0, height: 'auto', borderRadius: '26px 26px 0 0' }}>
        <div style={{ width: 44, height: 5, background: 'var(--color-drag-handle)', borderRadius: 3, margin: '0 auto 14px' }} />
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
          <h2 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>{t.profile.languageLabel}</h2>
          <button
            onClick={onClose}
            style={{ width: 30, height: 30, background: 'var(--color-border-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
          >
            <X size={14} strokeWidth={2.4} />
          </button>
        </div>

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
      </div>
    </>
  );
}
