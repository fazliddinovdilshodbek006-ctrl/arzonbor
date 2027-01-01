import { useEffect, useState } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import { BarChart3, Store, LayoutGrid, ArrowLeftRight, Users, Languages, BookOpen, Upload, Combine, KeyRound, Menu, X } from 'lucide-react';
import { useAdminAuth } from '../state/AdminAuthContext.js';

const LINKS = [
  { to: '/', label: 'Statistika', Icon: BarChart3, end: true },
  { to: '/users', label: 'Foydalanuvchilar', Icon: Users, end: false },
  { to: '/stores', label: "Do'konlar", Icon: Store, end: false },
  { to: '/import', label: 'Fayl yuklash', Icon: Upload, end: false },
  { to: '/catalog', label: 'Katalog', Icon: LayoutGrid, end: false },
  { to: '/merges', label: 'Birlashtirilganlar', Icon: Combine, end: false },
  { to: '/prices', label: 'Narxlar', Icon: ArrowLeftRight, end: false },
  { to: '/names', label: 'Nomlarni tekshirish', Icon: Languages, end: false },
  { to: '/partners', label: 'Hamkorlar', Icon: KeyRound, end: false },
  { to: '/dictionary', label: "Lug'at va brendlar", Icon: BookOpen, end: false },
];

export function Sidebar() {
  const { logout } = useAdminAuth();
  const { pathname } = useLocation();
  /** Phones and tablets: the links open from the bar at the top. */
  const [open, setOpen] = useState(false);
  useEffect(() => {
    setOpen(false);
    window.scrollTo(0, 0);
  }, [pathname]);
  const current = LINKS.find((l) => (l.end ? l.to === pathname : pathname === l.to || pathname.startsWith(`${l.to}/`)))?.label;

  return (
    <div className={`sidebar${open ? ' open' : ''}`}>
      <div className="sidebar-head">
        <div style={{ width: 28, height: 28, background: 'var(--color-primary)', borderRadius: 9, display: 'flex', alignItems: 'center', justifyContent: 'center', flex: 'none' }}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M6 8h12l-1 12H7L6 8z" />
            <path d="M9 8a3 3 0 0 1 6 0" />
          </svg>
        </div>
        <div style={{ fontSize: 19, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
        <div className="sidebar-current">{current}</div>
        <button className="sidebar-toggle" onClick={() => setOpen(!open)} aria-expanded={open} aria-label={open ? 'Menyuni yopish' : 'Menyuni ochish'}>
          {open ? <X size={22} /> : <Menu size={22} />}
        </button>
      </div>

      <nav className="sidebar-nav">
      {LINKS.map(({ to, label, Icon, end }) => (
        <NavLink key={to} to={to} end={end} onClick={() => setOpen(false)} className={({ isActive }) => `sidebar-link${isActive ? ' active' : ''}`}>
          <Icon size={17} />
          {label}
        </NavLink>
      ))}

      <button onClick={logout} style={{ marginTop: 'auto', padding: '12px 14px', fontSize: 13, fontWeight: 800, color: 'var(--color-danger)', background: 'none', border: 'none', textAlign: 'left' }}>
        Chiqish
      </button>
      </nav>
    </div>
  );
}
