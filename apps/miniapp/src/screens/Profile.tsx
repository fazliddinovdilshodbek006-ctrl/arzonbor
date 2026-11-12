import { useState } from 'react';
import { ChevronRight, CircleUserRound, Image as ImageIcon, Phone, FileText, Globe, LogOut, Moon, ShieldCheck, Sun } from 'lucide-react';
import { useAuth } from '../state/AuthContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { LANGUAGE_LABELS } from '../i18n/translations.js';
import { LegalDocument, type LegalDocKind } from './LegalDocument.js';
import { PhotoCredits } from './PhotoCredits.js';
import { LanguagePicker } from '../components/LanguagePicker.js';
import { useTheme } from '../state/ThemeContext.js';
import { useScrollReset } from '../hooks/useScrollReset.js';

export function Profile({ onConnectPhone }: { onConnectPhone: () => void }) {
  const { user, logout } = useAuth();
  const { language, t } = useLanguage();
  const { theme, toggleTheme } = useTheme();
  const [openDoc, setOpenDoc] = useState<LegalDocKind | null>(null);
  const [creditsOpen, setCreditsOpen] = useState(false);
  const [languagePickerOpen, setLanguagePickerOpen] = useState(false);

  useScrollReset([openDoc, creditsOpen]);

  if (creditsOpen) {
    return <PhotoCredits onBack={() => setCreditsOpen(false)} />;
  }

  if (openDoc) {
    return <LegalDocument kind={openDoc} onBack={() => setOpenDoc(null)} />;
  }

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="page-header" style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>{t.profile.title}</h2>
        <button
          onClick={toggleTheme}
          aria-label={t.profile.themeToggle}
          style={{ width: 36, height: 36, background: 'var(--color-surface-alt)', border: 'none', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-primary)' }}
        >
          {theme === 'dark' ? <Sun size={17} /> : <Moon size={17} />}
        </button>
      </div>
      <div style={{ flex: 1, padding: '20px' }}>
        <div className="card" style={{ display: 'flex', alignItems: 'center', gap: 14, padding: 20 }}>
          <div className="icon-tile" style={{ width: 56, height: 56, borderRadius: '50%' }}>
            <CircleUserRound size={26} />
          </div>
          <div>
            <div style={{ fontSize: 16, fontWeight: 900 }}>
              {user ? [user.firstName, user.lastName].filter(Boolean).join(' ') || t.common.user : t.common.guest}
            </div>
            <div style={{ fontSize: 13, color: 'var(--color-muted)', marginTop: 2 }}>
              {user?.phone ?? (user ? t.profile.viaTelegram : t.profile.guestSubtitle)}
            </div>
          </div>
        </div>

        <div style={{ marginTop: 14, display: 'flex', flexDirection: 'column', gap: 10 }}>
          {!user?.phone && (
            <button
              onClick={onConnectPhone}
              className="card"
              style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left', width: '100%' }}
            >
              <Phone size={18} color="var(--color-primary)" />
              <span style={{ fontWeight: 700, fontSize: 14 }}>{t.orders.connectPhone}</span>
              <ChevronRight size={16} color="var(--color-muted)" style={{ marginLeft: 'auto' }} />
            </button>
          )}
          <button
            onClick={() => setLanguagePickerOpen(true)}
            className="card"
            style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left', width: '100%' }}
          >
            <Globe size={18} color="var(--color-primary)" />
            <span style={{ fontWeight: 700, fontSize: 14 }}>{t.profile.languageLabel}</span>
            <span style={{ marginLeft: 'auto', display: 'flex', alignItems: 'center', gap: 4, fontSize: 14, color: 'var(--color-muted)' }}>
              {LANGUAGE_LABELS[language]}
              <ChevronRight size={16} color="var(--color-muted)" />
            </span>
          </button>

          <button
            onClick={() => setOpenDoc('terms')}
            className="card"
            style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left' }}
          >
            <FileText size={18} color="var(--color-primary)" />
            <span style={{ fontWeight: 700, fontSize: 14 }}>{t.profile.termsLink}</span>
          </button>

          <button
            onClick={() => setOpenDoc('privacy')}
            className="card"
            style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left' }}
          >
            <ShieldCheck size={18} color="var(--color-primary)" />
            <span style={{ fontWeight: 700, fontSize: 14 }}>{t.profile.privacyLink}</span>
          </button>

          <button
            onClick={() => setCreditsOpen(true)}
            className="card"
            style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left' }}
          >
            <ImageIcon size={18} color="var(--color-primary)" />
            <span style={{ fontWeight: 700, fontSize: 14 }}>{t.profile.photoCredits}</span>
          </button>

          {user && (
            <button
              onClick={logout}
              className="card"
              style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left', color: 'var(--color-danger)' }}
            >
              <LogOut size={18} />
              <span style={{ fontWeight: 800, fontSize: 14 }}>{t.profile.logout}</span>
            </button>
          )}
        </div>
      </div>
      {languagePickerOpen && <LanguagePicker onClose={() => setLanguagePickerOpen(false)} />}
    </div>
  );
}
