import { useState } from 'react';
import { ChevronLeft, Search as SearchIcon, ShoppingBag, BookmarkCheck } from 'lucide-react';
import { UzbekistanFlag } from '../components/Flags.js';
import { useTelegramBackButton } from '../telegram.js';

const BENEFITS = [
  { Icon: SearchIcon, title: 'Kunlik qidiruvlar ko\'proq', body: "Ro'yxatdan o'tgan foydalanuvchilar kuniga ko'proq mahsulot qidirish imkoniyatiga ega bo'ladilar." },
  { Icon: BookmarkCheck, title: "Ro'yxatlaringizni saqlang", body: "Savatingiz va mahsulotlar ro'yxati o'chib ketmaydi hamda har qanday qurilmada foydalanish mumkin bo'ladi." },
  { Icon: ShoppingBag, title: 'Mahsulotlarni bron qiling', body: "Buyurtmalarni o'zingizga qulay do'kondan navbatlarsiz olib keting." },
];

export function LoginPhone({ onSubmit, onBack }: { onSubmit: (phone: string) => void; onBack: () => void }) {
  const [phone, setPhone] = useState('');

  useTelegramBackButton(onBack, true);

  return (
    <div className="screen">
      <div style={{ padding: '16px 24px 0' }}>
        <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
          <ChevronLeft size={22} />
        </button>
      </div>
      <div style={{ flex: 1, padding: '0 24px' }}>
        <h1 style={{ fontSize: 24, fontWeight: 900, margin: '0 0 8px', lineHeight: 1.25 }}>
          Tizimga kirish yoki Ro'yxatdan o'tish
        </h1>
        <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
          Telefon raqamingiz orqali kiring — bu bir daqiqadan kamroq vaqt oladi.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, marginTop: 20 }}>
          {BENEFITS.map(({ Icon, title, body }) => (
            <div key={title} style={{ display: 'flex', gap: 12 }}>
              <div className="icon-tile" style={{ width: 40, height: 40, flex: 'none' }}>
                <Icon size={18} />
              </div>
              <div>
                <div style={{ fontWeight: 800, fontSize: 15 }}>{title}</div>
                <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 3, lineHeight: 1.4 }}>{body}</div>
              </div>
            </div>
          ))}
        </div>

        <div style={{ fontSize: 14, fontWeight: 800, marginTop: 22, marginBottom: 8 }}>Telefon raqami</div>
        <div style={{ height: 56, background: 'var(--color-surface-alt)', borderRadius: 16, display: 'flex', alignItems: 'center', padding: '0 16px', gap: 8 }}>
          <UzbekistanFlag width={24} height={16} />
          <span style={{ fontSize: 16, fontWeight: 700 }}>+998</span>
          <input
            value={phone}
            onChange={(e) => setPhone(e.target.value.replace(/\D/g, '').slice(0, 9))}
            placeholder="90 123 45 67"
            inputMode="numeric"
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 16, flex: 1, color: 'var(--color-ink)' }}
          />
        </div>
      </div>
      <div style={{ padding: '16px 24px 26px' }}>
        <button
          className="btn btn-primary"
          disabled={phone.length < 9}
          onClick={() => onSubmit(`+998${phone}`)}
        >
          Kirish
        </button>
      </div>
    </div>
  );
}
