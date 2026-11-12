import { useEffect, useState } from 'react';
import { AuthProvider } from './state/AuthContext.js';
import { CartProvider } from './state/CartContext.js';
import { CartFlyProvider } from './state/CartFlyContext.js';
import { LanguageProvider, useLanguage } from './i18n/LanguageContext.js';
import { LocationProvider, useLocation } from './state/LocationContext.js';
import { ThemeProvider } from './state/ThemeContext.js';
import { initTelegram } from './telegram.js';
import { useScrollReset } from './hooks/useScrollReset.js';
import { ACCESS_EVENT } from './api.js';
import { BottomTabBar, type MainTab } from './components/BottomTabBar.js';
import { LanguageSelect } from './screens/LanguageSelect.js';
import { Welcome } from './screens/Welcome.js';
import { Terms } from './screens/Terms.js';
import { LocationPermission } from './screens/LocationPermission.js';
import { Home } from './screens/Home.js';
import { CityPicker } from './screens/CityPicker.js';
import { Search } from './screens/Search.js';
import { Cart } from './screens/Cart.js';
import { StoresList } from './screens/StoresList.js';
import { Orders } from './screens/Orders.js';
import { Profile } from './screens/Profile.js';
import { LoginPhone } from './screens/LoginPhone.js';

type OnboardingStep = 'language' | 'welcome' | 'terms' | 'location';
type Screen = { kind: 'onboarding'; step: OnboardingStep } | { kind: 'main' } | { kind: 'login-phone' };

const ONBOARDING_KEY = 'arzonbor_onboarding_complete';
// For now ArzonBor only works in Namangan, so that's the default and the
// only region offered in the city picker (see ACTIVE_REGION_IDS there).
const DEFAULT_CITY = { id: 'namangan-viloyati--namangan-shahri', name: 'Namangan shahri' };
const CITY_KEY = 'arzonbor_city';

function readStoredCity(): { id: string; name: string } {
  try {
    const raw = localStorage.getItem(CITY_KEY);
    const city = raw ? (JSON.parse(raw) as { id: string; name: string }) : null;
    return city && city.id.startsWith('namangan-viloyati') ? city : DEFAULT_CITY;
  } catch {
    return DEFAULT_CITY;
  }
}

function AppShell() {
  const [screen, setScreen] = useState<Screen>(() =>
    localStorage.getItem(ONBOARDING_KEY) === 'true' ? { kind: 'main' } : { kind: 'onboarding', step: 'language' },
  );
  const { setLanguage } = useLanguage();
  const { refresh: refreshLocation } = useLocation();
  const [tab, setTab] = useState<MainTab>('home');
  const [cityPickerOpen, setCityPickerOpen] = useState(false);
  const [storesListOpen, setStoresListOpen] = useState(false);
  const [city, setCity] = useState(readStoredCity);

  const { t } = useLanguage();
  const [accessNotice, setAccessNotice] = useState<string | null>(null);
  useEffect(() => {
    const onAccess = (e: Event) => {
      const kind = (e as CustomEvent<string>).detail;
      setAccessNotice(kind === 'blocked' ? t.common.accessBlocked : t.common.rateLimited);
      setTimeout(() => setAccessNotice(null), 5000);
    };
    window.addEventListener(ACCESS_EVENT, onAccess);
    return () => window.removeEventListener(ACCESS_EVENT, onAccess);
  }, [t]);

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
              setLanguage(lang);
              setScreen({ kind: 'onboarding', step: 'welcome' });
            }}
          />
        );
      case 'welcome':
        return (
          <Welcome
            onNext={() => setScreen({ kind: 'onboarding', step: 'terms' })}
            onSkip={() => setScreen({ kind: 'onboarding', step: 'terms' })}
          />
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
          onOpenCityPicker={() => setCityPickerOpen(true)}
          onGoToSearch={() => setTab('search')}
          onGoToProfile={() => setTab('profile')}
          onOpenStoresList={() => setStoresListOpen(true)}
        />
      )}
      {tab === 'search' && <Search />}
      {tab === 'cart' && <Cart onGoToSearch={() => setTab('search')} onOpenStoresList={() => setStoresListOpen(true)} />}
      {tab === 'orders' && <Orders onConnectPhone={() => setScreen({ kind: 'login-phone' })} />}
      {tab === 'profile' && <Profile onConnectPhone={() => setScreen({ kind: 'login-phone' })} />}

      <BottomTabBar active={tab} onChange={setTab} />

      {accessNotice && (
        <div
          role="status"
          style={{ position: 'fixed', left: 16, right: 16, bottom: 96, zIndex: 50, background: 'var(--color-ink)', color: 'var(--color-surface)', borderRadius: 14, padding: '12px 14px', fontSize: 13, fontWeight: 700, lineHeight: 1.4 }}
        >
          {accessNotice}
        </div>
      )}

      {cityPickerOpen && (
        <CityPicker
          selectedRegionId={city.id}
          onClose={() => setCityPickerOpen(false)}
          onSelect={(region) => {
            setCity(region);
            try {
              localStorage.setItem(CITY_KEY, JSON.stringify(region));
            } catch {
              // storage unavailable — the choice just won't survive a reload
            }
            setCityPickerOpen(false);
          }}
        />
      )}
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
                <div className="app-shell">
                  <AppShell />
                </div>
              </CartFlyProvider>
            </CartProvider>
          </AuthProvider>
        </LocationProvider>
      </LanguageProvider>
    </ThemeProvider>
  );
}
