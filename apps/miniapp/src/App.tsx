import { useEffect, useState } from 'react';
import type { ProductCategoryId } from '@arzonbor/shared';
import { AuthProvider } from './state/AuthContext.js';
import { CartProvider } from './state/CartContext.js';
import { CartFlyProvider } from './state/CartFlyContext.js';
import { ProductDetailsProvider } from './state/ProductDetailsContext.js';
import { LanguageProvider, useLanguage } from './i18n/LanguageContext.js';
import { LocationProvider, useLocation } from './state/LocationContext.js';
import { ThemeProvider } from './state/ThemeContext.js';
import { initTelegram } from './telegram.js';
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

type OnboardingStep = 'language' | 'welcome' | 'terms' | 'location';
type Screen = { kind: 'onboarding'; step: OnboardingStep } | { kind: 'main' } | { kind: 'login-phone' };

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
  const changeTab = (next: MainTab) => {
    setSearchStart(null);
    setTab(next);
  };
  const [storesListOpen, setStoresListOpen] = useState(false);
  const city = CITY;

  useScrollReset([screen.kind, screen.kind === 'onboarding' ? screen.step : null, tab, storesListOpen]);

  useEffect(() => {
    initTelegram();
    // Silent on repeat opens: Telegram's LocationManager only re-prompts the
    // user if permission hasn't already been granted/denied.
    refreshLocation();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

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
            setTab('search');
          }}
          onOpenCategory={(id) => {
            setSearchStart({ focus: false, category: id });
            setTab('search');
          }}
          onGoToProfile={() => changeTab('profile')}
          onOpenStoresList={() => setStoresListOpen(true)}
        />
      )}
      {tab === 'search' && (
        <Search autoFocus={searchStart?.focus} initialCategory={searchStart?.category} onBackToHome={() => changeTab('home')} />
      )}
      {tab === 'cart' && <Cart onGoToSearch={() => changeTab('search')} onOpenStoresList={() => setStoresListOpen(true)} />}
      {tab === 'profile' && <Profile onConnectPhone={() => setScreen({ kind: 'login-phone' })} />}

      <BottomTabBar active={tab} onChange={changeTab} />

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
