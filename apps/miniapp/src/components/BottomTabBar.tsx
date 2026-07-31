import { Home, Search, ShoppingCart, ClipboardList, CircleUserRound } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';

export type MainTab = 'home' | 'search' | 'cart' | 'orders' | 'profile';

interface BottomTabBarProps {
  active: MainTab;
  onChange: (tab: MainTab) => void;
}

export function BottomTabBar({ active, onChange }: BottomTabBarProps) {
  const { t } = useLanguage();

  const TABS: { id: MainTab; label: string; Icon: typeof Home }[] = [
    { id: 'home', label: t.tabs.home, Icon: Home },
    { id: 'search', label: t.tabs.search, Icon: Search },
    { id: 'cart', label: t.tabs.cart, Icon: ShoppingCart },
    { id: 'orders', label: t.tabs.orders, Icon: ClipboardList },
    { id: 'profile', label: t.tabs.profile, Icon: CircleUserRound },
  ];

  return (
    <div className="tab-bar">
      {TABS.map(({ id, label, Icon }) => (
        <button
          key={id}
          className={`tab-item${active === id ? ' active' : ''}`}
          onClick={() => onChange(id)}
        >
          <Icon size={20} strokeWidth={active === id ? 2 : 1.8} />
          <span>{label}</span>
        </button>
      ))}
    </div>
  );
}
