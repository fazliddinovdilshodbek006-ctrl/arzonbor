import { useEffect, useState } from 'react';
import { AuthProvider } from './state/AuthContext.js';
import { CartProvider } from './state/CartContext.js';
import { CartFlyProvider } from './state/CartFlyContext.js';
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
import { CityPicker } from './screens/CityPicker.js';
import { Search } from './screens/Search.js';
import { Cart } from './screens/Cart.js';
import { StoresList } from './screens/StoresList.js';
import { Orders } from './screens/Orders.js';
import { Profile } from './screens/Profile.js';
import { LoginPhone } from './screens/LoginPhone.js';
import { OtpEntry } from './screens/OtpEntry.js';
import { useAuth } from './state/AuthContext.js';

type OnboardingStep = 'language' | 'welcome' | 'terms' | 'location';
type Screen = { kind: 'onboarding'; step: OnboardingStep } | { kind: 'main' } | { kind: 'login-phone' } | { kind: 'otp'; phone: string };

const ONBOARDING_KEY = 'arzonbor_onboarding_complete';
const DEFAULT_CITY = { id: 'toshkent-shahri', name: 'Toshkent' };

function AppShell() {
  const [screen, setScreen] = useState<Screen>(() =>
    localStorage.getItem(ONBOARDING_KEY) === 'true' ? { kind: 'main' } : { kind: 'onboarding', step: 'language' },
  );
  const { setLanguage } = useLanguage();
  const { refresh: refreshLocation } = useLocation();
  const [tab, setTab] = useState<MainTab>('home');
  const [cityPickerOpen, setCityPickerOpen] = useState(false);
  const [storesListOpen, setStoresListOpen] = useState(false);
  const [city, setCity] = useState(DEFAULT_CITY);
  const { sendPhoneOtp, loginWithPhone } = useAuth();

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
    return (
      <LoginPhone
        onSubmit={async (phone) => {
          await sendPhoneOtp(phone);
          setScreen({ kind: 'otp', phone });
        }}
        onBack={() => setScreen({ kind: 'main' })}
      />
    );
  }

  if (screen.kind === 'otp') {
    return (
      <OtpEntry
        phone={screen.phone}
        onVerify={async (otp) => {
          await loginWithPhone(screen.phone, otp);
          setTab('orders');
          setScreen({ kind: 'main' });
        }}
        onResend={() => sendPhoneOtp(screen.phone).then(() => undefined)}
        onBack={() => setScreen({ kind: 'login-phone' })}
      />
    );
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
      {tab === 'orders' && <Orders onLogin={() => setScreen({ kind: 'login-phone' })} />}
      {tab === 'profile' && <Profile />}

      <BottomTabBar active={tab} onChange={setTab} />

      {cityPickerOpen && (
        <CityPicker
          selectedRegionId={city.id}
          onClose={() => setCityPickerOpen(false)}
          onSelect={(region) => {
            setCity(region);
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
