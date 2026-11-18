import { useEffect, useRef } from 'react';
import { Home, Search, ShoppingCart, CircleUserRound } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useCart } from '../state/CartContext.js';
import { useCartFly } from '../state/CartFlyContext.js';

// The Orders tab (screens/Orders.tsx) is left out until ordering actually
// works — a tab that only says "coming soon" confused people.
export type MainTab = 'home' | 'search' | 'cart' | 'profile';

interface BottomTabBarProps {
  active: MainTab;
  onChange: (tab: MainTab) => void;
}

export function BottomTabBar({ active, onChange }: BottomTabBarProps) {
  const { t } = useLanguage();
  const { count } = useCart();
  const { registerCartTarget } = useCartFly();
  const barRef = useRef<HTMLDivElement>(null);

  // Publishes the tab bar's real (device-dependent, safe-area-inclusive)
  // height as a CSS var so other screens can pin content directly above it.
  useEffect(() => {
    const el = barRef.current;
    if (!el) return;
    const update = () => document.documentElement.style.setProperty('--tab-bar-height', `${el.offsetHeight}px`);
    update();
    const ro = new ResizeObserver(update);
    ro.observe(el);
    return () => ro.disconnect();
  }, []);

  const TABS: { id: MainTab; label: string; Icon: typeof Home; badge?: number }[] = [
    { id: 'home', label: t.tabs.home, Icon: Home },
    { id: 'search', label: t.tabs.search, Icon: Search },
    { id: 'cart', label: t.tabs.cart, Icon: ShoppingCart, badge: count },
    { id: 'profile', label: t.tabs.profile, Icon: CircleUserRound },
  ];

  return (
    <div className="tab-bar" ref={barRef}>
      {TABS.map(({ id, label, Icon, badge }) => (
        <button
          key={id}
          className={`tab-item${active === id ? ' active' : ''}`}
          onClick={() => onChange(id)}
        >
          <span className="tab-icon" ref={id === 'cart' ? registerCartTarget : undefined}>
            <Icon size={25} strokeWidth={active === id ? 2.3 : 2} />
            {!!badge && <span className="tab-badge">{badge > 9 ? '9+' : badge}</span>}
          </span>
          <span>{label}</span>
        </button>
      ))}
    </div>
  );
}
