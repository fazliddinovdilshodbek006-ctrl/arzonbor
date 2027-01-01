import { lazy, Suspense, useEffect, useRef, useState } from 'react';
import type { ProductCategoryId } from '@arzonbor/shared';
import { AuthProvider } from './state/AuthContext.js';
import { CartProvider } from './state/CartContext.js';
import { CartFlyProvider } from './state/CartFlyContext.js';
import { ProductDetailsProvider, useProductDetails } from './state/ProductDetailsContext.js';
import { Snowfall } from './components/Snowfall.js';
import { DESIGN_PANEL } from './designPrefs.js';
import { isNewYearLook } from './seasonal.js';
import { LanguageProvider, useLanguage } from './i18n/LanguageContext.js';
import { LocationProvider, useLocation } from './state/LocationContext.js';
import { ThemeProvider } from './state/ThemeContext.js';
import { initTelegram, takeStartProductId } from './telegram.js';
import { api } from './api.js';
import { track, trackSessionStart } from './track.js';
import { useScrollReset } from './hooks/useScrollReset.js';
import { BottomTabBar, type MainTab } from './components/BottomTabBar.js';
import { LanguageSelect } from './screens/LanguageSelect.js';
import { Welcome } from './screens/Welcome.js';
import { Terms } from './screens/Terms.js';
import { LocationPermission } from './screens/LocationPermission.js';
import { Home } from './screens/Home.js';
import { Search } from './screens/Search.js';
import { Cart } from './screens/Cart.js';
import { StoresList } from './screens/StoresList.js';
import { Profile } from './screens/Profile.js';
import { LoginPhone } from './screens/LoginPhone.js';
import { Login } from './screens/Login.js';

// Preview builds only (see vite.config.ts); the live app never loads it.
const DesignPanel = __DESIGN_PANEL__ ? lazy(() => import('./components/DesignPanel.js').then((m) => ({ default: m.DesignPanel }))) : null;

type OnboardingStep = 'language' | 'welcome' | 'terms' | 'location';
type Screen = { kind: 'onboarding'; step: OnboardingStep } | { kind: 'main' } | { kind: 'login-phone' } | { kind: 'login' };

const ONBOARDING_KEY = 'arzonbor_onboarding_complete';
// For now ArzonBor only works in Namangan city, so that is the only place
// (the city picker offered every district of the region, none of which has a
// store yet; bring it back from screens/CityPicker.tsx when one does).
const CITY = { id: 'namangan-viloyati--namangan-shahri', name: 'Namangan shahri' };

function AppShell() {
  const [screen, setScreen] = useState<Screen>(() =>
    localStorage.getItem(ONBOARDING_KEY) === 'true' ? { kind: 'main' } : { kind: 'onboarding', step: 'language' },
  );
  const { setChoice } = useLanguage();
  const { refresh: refreshLocation } = useLocation();
  const [tab, setTab] = useState<MainTab>('home');
  // How Search was opened from the home screen (search box or a category
  // shortcut); null when it was opened from the tab bar.
  const [searchStart, setSearchStart] = useState<{ focus: boolean; category: ProductCategoryId | null } | null>(null);
  // Search stays mounted once opened, so going to the cart and back finds the
  // same results, pages and scroll position. A fresh start from Home (search
  // box) gets a new screen via searchKey.
  const [searchKey, setSearchKey] = useState(0);
  const [searchVisited, setSearchVisited] = useState(false);
  const searchScrollY = useRef(0);
  const changeTab = (next: MainTab) => {
    if (tab === 'search') searchScrollY.current = window.scrollY;
    setSearchStart(null);
    setTab(next);
    if (next !== tab) track('screen', { text: next });
  };
  const [storesListOpen, setStoresListOpen] = useState(false);
  const city = CITY;

  useScrollReset([screen.kind, screen.kind === 'onboarding' ? screen.step : null, tab, storesListOpen]);
  useEffect(() => {
    if (tab !== 'search') return;
    setSearchVisited(true);
    // Back on Search from another tab: return to where the list was.
    if (!searchStart && searchScrollY.current > 0) {
      const y = searchScrollY.current;
      requestAnimationFrame(() => window.scrollTo(0, y));
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [tab]);

  useEffect(() => {
    trackSessionStart();
    initTelegram();
    // Silent on repeat opens: Telegram's LocationManager only re-prompts the
    // user if permission hasn't already been granted/denied.
    refreshLocation();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // Opened from a shared product link or a price-drop message: show that
  // product as soon as the main screen is up (after onboarding for a newcomer).
  const { openProduct } = useProductDetails();
  const startProduct = useRef(takeStartProductId());
  useEffect(() => {
    if (screen.kind !== 'main' || !startProduct.current) return;
    const id = startProduct.current;
    startProduct.current = null;
    api
      .getProductsByIds([id])
      .then((list) => {
        if (list[0]) openProduct(list[0]);
      })
      .catch(() => {});
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [screen.kind]);

  const completeOnboarding = () => {
    localStorage.setItem(ONBOARDING_KEY, 'true');
    setScreen({ kind: 'main' });
  };

  if (screen.kind === 'onboarding') {
    switch (screen.step) {
      case 'language':
        return (
          <LanguageSelect
            onContinue={(lang) => {
              setChoice(lang);
              setScreen({ kind: 'onboarding', step: 'welcome' });
            }}
          />
        );
      case 'welcome':
        return (
          <Welcome onNext={() => setScreen({ kind: 'onboarding', step: 'terms' })} />
        );
      case 'terms':
        return (
          <Terms
            onNext={() => setScreen({ kind: 'onboarding', step: 'location' })}
            onBack={() => setScreen({ kind: 'onboarding', step: 'welcome' })}
          />
        );
      case 'location':
        return (
          <LocationPermission
            onStart={completeOnboarding}
            onBack={() => setScreen({ kind: 'onboarding', step: 'terms' })}
          />
        );
    }
  }

  if (screen.kind === 'login') {
    return <Login onDone={() => setScreen({ kind: 'main' })} onBack={() => setScreen({ kind: 'main' })} />;
  }

  if (screen.kind === 'login-phone') {
    return <LoginPhone onDone={() => setScreen({ kind: 'main' })} onBack={() => setScreen({ kind: 'main' })} />;
  }

  if (storesListOpen) {
    return <StoresList cityId={city.id} onBack={() => setStoresListOpen(false)} />;
  }

  return (
    <>
      {tab === 'home' && (
        <Home
          cityId={city.id}
          cityName={city.name}
          onGoToSearch={() => {
            setSearchStart({ focus: true, category: null });
            setSearchKey((k) => k + 1);
            searchScrollY.current = 0;
            setTab('search');
          }}
          onGoToProfile={() => changeTab('profile')}
          onOpenStoresList={() => {
            track('stores_view');
            setStoresListOpen(true);
          }}
        />
      )}
      {(tab === 'search' || searchVisited) && (
        <div style={{ display: tab === 'search' ? 'contents' : 'none' }}>
          <Search
            key={searchKey}
            active={tab === 'search'}
            autoFocus={searchStart?.focus}
            initialCategory={searchStart?.category}
            onBackToHome={() => changeTab('home')}
          />
        </div>
      )}
      {tab === 'cart' && <Cart onGoToSearch={() => changeTab('search')} onOpenStoresList={() => setStoresListOpen(true)} />}
      {tab === 'profile' && <Profile onConnectPhone={() => setScreen({ kind: 'login-phone' })} onLogin={() => setScreen({ kind: 'login' })} />}

      <BottomTabBar active={tab} onChange={changeTab} />
      {DESIGN_PANEL && DesignPanel && (
        <Suspense fallback={null}>
          <DesignPanel />
        </Suspense>
      )}
      {/* Holiday snow only on Home: over the search box, lists and the cart it
          was just moving dots on top of the text (design review, 31 Dec 2026). */}
      {tab === 'home' && isNewYearLook() && <Snowfall />}

    </>
  );
}

export function App() {
  return (
    <ThemeProvider>
      <LanguageProvider>
        <LocationProvider>
          <AuthProvider>
            <CartProvider>
              <CartFlyProvider>
                <ProductDetailsProvider>
                  <div className="app-shell">
                    <AppShell />
                  </div>
                </ProductDetailsProvider>
              </CartFlyProvider>
            </CartProvider>
          </AuthProvider>
        </LocationProvider>
      </LanguageProvider>
    </ThemeProvider>
  );
}
