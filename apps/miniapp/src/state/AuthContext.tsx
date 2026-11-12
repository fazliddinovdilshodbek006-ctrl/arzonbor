import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import { api, clearToken, getToken, markAuthReady, setToken } from '../api.js';
import { getTelegramInitData, requestTelegramContact } from '../telegram.js';

interface AuthUser {
  id: string;
  firstName: string | null;
  lastName: string | null;
  phone: string | null;
}

interface AuthContextValue {
  user: AuthUser | null;
  loading: boolean;
  /** Asks Telegram for the user's own phone number and saves it. */
  sharePhone: () => Promise<SharePhoneResult>;
  logout: () => void;
}

export type SharePhoneResult = 'ok' | 'cancelled' | 'unsupported' | 'error';

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    (async () => {
      // Prefer Telegram's built-in identity — the user is already
      // authenticated inside Telegram, so this happens silently with no
      // extra screen (see README platform notes on screens 10-11).
      const initData = getTelegramInitData();
      if (initData) {
        try {
          const res = await api.authTelegram(initData);
          setToken(res.token);
          setUser(res.user);
          setLoading(false);
          markAuthReady();
          return;
        } catch {
          // Fall through to the existing-token / logged-out path below —
          // the UI will offer the phone/OTP fallback (screens 10-11).
        }
      }
      const existingToken = getToken();
      if (existingToken) {
        try {
          setUser(await api.me());
        } catch {
          clearToken();
        }
      }
      setLoading(false);
      markAuthReady();
    })();
  }, []);

  const sharePhone = async (): Promise<SharePhoneResult> => {
    const initData = getTelegramInitData();
    const result = await requestTelegramContact();
    if (result.status !== 'shared' || !initData) return result.status === 'shared' ? 'unsupported' : result.status;

    // The signed response normally confirms the number straight away. If it
    // is missing, the bot receives the same contact in its chat a moment
    // later, so retry for a few seconds while that arrives.
    for (let attempt = 0; attempt < 6; attempt++) {
      try {
        const res = await api.shareContact(initData, result.signed);
        setToken(res.token);
        setUser(res.user);
        return 'ok';
      } catch {
        await sleep(1500);
      }
    }
    return 'error';
  };

  const logout = () => {
    clearToken();
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, loading, sharePhone, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
