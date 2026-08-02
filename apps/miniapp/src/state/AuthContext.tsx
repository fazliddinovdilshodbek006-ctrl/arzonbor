import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import { api, clearToken, getToken, setToken } from '../api.js';
import { getTelegramInitData, getTelegramUser } from '../telegram.js';

interface AuthUser {
  id: string;
  firstName: string | null;
  lastName: string | null;
  phone: string | null;
}

interface AuthContextValue {
  user: AuthUser | null;
  loading: boolean;
  sendPhoneOtp: (phone: string) => Promise<'telegram' | 'dev'>;
  loginWithPhone: (phone: string, otp: string) => Promise<void>;
  logout: () => void;
}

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
          return;
        } catch {
          // Fall through to the existing-token / logged-out path below —
          // the UI will offer the phone/OTP fallback (screens 10-11).
        }
      }
      const existingToken = getToken();
      if (existingToken) {
        // We don't have a "whoami" endpoint; a stored token from a prior
        // phone-auth session is enough to keep the user logged in client-side.
        const tgUser = getTelegramUser();
        setUser({
          id: 'cached',
          firstName: tgUser?.first_name ?? null,
          lastName: tgUser?.last_name ?? null,
          phone: null,
        });
      }
      setLoading(false);
    })();
  }, []);

  const sendPhoneOtp = async (phone: string) => {
    const res = await api.sendPhoneOtp(phone, getTelegramInitData());
    return res.delivery;
  };

  const loginWithPhone = async (phone: string, otp: string) => {
    const res = await api.authPhone(phone, otp, getTelegramInitData());
    setToken(res.token);
    setUser(res.user);
  };

  const logout = () => {
    clearToken();
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, loading, sendPhoneOtp, loginWithPhone, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
