import { Home, Search, ShoppingCart, ClipboardList, CircleUserRound } from 'lucide-react';

export type MainTab = 'home' | 'search' | 'cart' | 'orders' | 'profile';

const TABS: { id: MainTab; label: string; Icon: typeof Home }[] = [
  { id: 'home', label: 'Asosiy', Icon: Home },
  { id: 'search', label: 'Qidiruv', Icon: Search },
  { id: 'cart', label: 'Savat', Icon: ShoppingCart },
  { id: 'orders', label: 'Buyurtmalar', Icon: ClipboardList },
  { id: 'profile', label: 'Profil', Icon: CircleUserRound },
];

interface BottomTabBarProps {
  active: MainTab;
  onChange: (tab: MainTab) => void;
}

export function BottomTabBar({ active, onChange }: BottomTabBarProps) {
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
