import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import { api, clearToken, getToken, setToken } from '../api.js';
import { getTelegramInitData, openTelegramChat, requestTelegramContact } from '../telegram.js';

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
  /** Inside Telegram: signs in again with the Telegram account (after "Chiqish"). */
  signInWithTelegram: () => Promise<boolean>;
  /** Browser: opens the bot, which sends a code; returns the id the code belongs to. */
  startCodeLogin: () => Promise<string | null>;
  verifyCode: (nonce: string, code: string) => Promise<'ok' | 'wrong' | 'error'>;
  logout: () => void;
}

export type SharePhoneResult = 'ok' | 'cancelled' | 'unsupported' | 'error';

// Set by "Chiqish" so the app doesn't sign the person straight back in from
// Telegram's data on the next open; cleared when they sign in again.
const SIGNED_OUT_KEY = 'arzonbor_signed_out';
const signedOut = () => {
  try {
    return localStorage.getItem(SIGNED_OUT_KEY) === '1';
  } catch {
    return false;
  }
};
const setSignedOut = (on: boolean) => {
  try {
    if (on) localStorage.setItem(SIGNED_OUT_KEY, '1');
    else localStorage.removeItem(SIGNED_OUT_KEY);
  } catch {
    // private mode: nothing to keep
  }
};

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
      if (signedOut()) {
        setLoading(false);
        return;
      }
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
        try {
          setUser(await api.me());
        } catch {
          clearToken();
        }
      }
      setLoading(false);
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

  const signInWithTelegram = async (): Promise<boolean> => {
    const initData = getTelegramInitData();
    if (!initData) return false;
    try {
      const res = await api.authTelegram(initData);
      setToken(res.token);
      setUser(res.user);
      setSignedOut(false);
      return true;
    } catch {
      return false;
    }
  };

  const startCodeLogin = async (): Promise<string | null> => {
    try {
      const { nonce, link } = await api.codeStart();
      openTelegramChat(link);
      return nonce;
    } catch {
      return null;
    }
  };

  const verifyCode = async (nonce: string, code: string): Promise<'ok' | 'wrong' | 'error'> => {
    try {
      const res = await api.codeVerify(nonce, code);
      setToken(res.token);
      setUser(res.user);
      setSignedOut(false);
      return 'ok';
    } catch (e) {
      const status = (e as { status?: number }).status;
      return status === 401 || status === 400 ? 'wrong' : 'error';
    }
  };

  const logout = () => {
    clearToken();
    setUser(null);
    setSignedOut(true);
  };

  return (
    <AuthContext.Provider value={{ user, loading, sharePhone, signInWithTelegram, startCodeLogin, verifyCode, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
