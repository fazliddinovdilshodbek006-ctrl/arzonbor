import { ClipboardList, CircleUserRound } from 'lucide-react';
import { useAuth } from '../state/AuthContext.js';

export function Orders({ onLogin }: { onLogin: () => void }) {
  const { user } = useAuth();

  return (
    <div className="screen" style={{ background: 'var(--color-surface-alt)' }}>
      <div style={{ background: '#fff', padding: '10px 20px 18px', borderRadius: '0 0 20px 20px' }}>
        <h2 style={{ fontSize: 22, fontWeight: 900, margin: 0 }}>Buyurtmalar</h2>
      </div>

      {!user ? (
        <div style={{ flex: 1, padding: '24px 20px 0' }}>
          <div className="card" style={{ padding: '28px 24px', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
            <div className="icon-tile" style={{ width: 76, height: 76, borderRadius: '50%' }}>
              <CircleUserRound size={30} />
            </div>
            <h3 style={{ fontSize: 20, fontWeight: 900, margin: '16px 0 8px' }}>Tizimga kirmagansiz</h3>
            <p style={{ fontSize: 13, color: 'var(--color-muted)', lineHeight: 1.5 }}>
              Telefon raqamingiz orqali kiring — bu bir daqiqadan kamroq vaqt oladi.
            </p>
            <button
              onClick={onLogin}
              style={{ width: '100%', height: 52, marginTop: 16, background: 'var(--color-primary)', color: '#fff', border: 'none', borderRadius: 16, fontWeight: 800, fontSize: 15 }}
            >
              Kirish
            </button>
          </div>
        </div>
      ) : (
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 32px', textAlign: 'center' }}>
          <div className="icon-tile" style={{ width: 96, height: 96, borderRadius: '50%' }}>
            <ClipboardList size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: '18px 0 10px' }}>Hali buyurtmalar yo'q</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
            Birinchi buyurtmangizni berganingizdan so'ng, u shu yerda ko'rinadi.
          </p>
        </div>
      )}
    </div>
  );
}
