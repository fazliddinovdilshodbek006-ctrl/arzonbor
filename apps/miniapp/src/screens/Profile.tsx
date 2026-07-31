import { CircleUserRound, Globe, LogOut } from 'lucide-react';
import { useAuth } from '../state/AuthContext.js';

/**
 * Not detailed in the design handoff — the bottom tab bar includes Profil
 * but no screen for it was mocked. Built minimally here, matching the
 * README's own convention for stubbed areas (e.g. Katalog/Foydalanuvchilar
 * in the admin panel): Telegram user identity + language + logout.
 */
export function Profile({ language }: { language: string }) {
  const { user, logout } = useAuth();

  const languageLabel = { uz: "O'zbekcha", ru: 'Русский', en: 'English' }[language] ?? language;

  return (
    <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
      <div style={{ background: '#fff', padding: '10px 20px 18px', borderRadius: '0 0 20px 20px' }}>
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>Profil</h2>
      </div>
      <div style={{ flex: 1, padding: '20px' }}>
        <div className="card" style={{ display: 'flex', alignItems: 'center', gap: 14, padding: 20 }}>
          <div className="icon-tile" style={{ width: 56, height: 56, borderRadius: '50%' }}>
            <CircleUserRound size={26} />
          </div>
          <div>
            <div style={{ fontSize: 16, fontWeight: 900 }}>
              {user ? [user.firstName, user.lastName].filter(Boolean).join(' ') || 'Foydalanuvchi' : 'Mehmon'}
            </div>
            <div style={{ fontSize: 13, color: 'var(--color-muted)', marginTop: 2 }}>
              {user?.phone ?? (user ? 'Telegram orqali' : 'Tizimga kirmagansiz')}
            </div>
          </div>
        </div>

        <div style={{ marginTop: 14, display: 'flex', flexDirection: 'column', gap: 10 }}>
          <div className="card" style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16 }}>
            <Globe size={18} color="var(--color-primary)" />
            <span style={{ fontWeight: 700, fontSize: 14 }}>Til</span>
            <span style={{ marginLeft: 'auto', fontSize: 14, color: 'var(--color-muted)' }}>{languageLabel}</span>
          </div>
          {user && (
            <button
              onClick={logout}
              className="card"
              style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, border: 'none', textAlign: 'left', color: 'var(--color-danger)' }}
            >
              <LogOut size={18} />
              <span style={{ fontWeight: 800, fontSize: 14 }}>Chiqish</span>
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
