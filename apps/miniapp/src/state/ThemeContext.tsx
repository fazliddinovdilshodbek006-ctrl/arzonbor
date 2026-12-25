import { createContext, useContext, useState, type ReactNode } from 'react';
import { getTelegramWebApp, syncTelegramColors } from '../telegram.js';

export type Theme = 'light' | 'dark';

const THEME_KEY = 'arzonbor_theme';

function applyTheme(theme: Theme): void {
  document.documentElement.setAttribute('data-theme', theme);
  syncTelegramColors();
}

/**
 * Resolution order: explicit user choice (localStorage) > Telegram client's
 * own color scheme > OS-level prefers-color-scheme > light. Applied
 * immediately (side effect in this initializer, not an effect) so the
 * correct theme is set before first paint — no light-then-dark flash.
 */
function readInitialTheme(): Theme {
  const stored = localStorage.getItem(THEME_KEY);
  const theme: Theme =
    stored === 'dark' || stored === 'light'
      ? stored
      : getTelegramWebApp()?.colorScheme ??
        (window.matchMedia?.('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
  applyTheme(theme);
  return theme;
}

interface ThemeContextValue {
  theme: Theme;
  toggleTheme: () => void;
}

const ThemeContext = createContext<ThemeContextValue | null>(null);

export function ThemeProvider({ children }: { children: ReactNode }) {
  const [theme, setThemeState] = useState<Theme>(readInitialTheme);

  const toggleTheme = () => {
    const next: Theme = theme === 'dark' ? 'light' : 'dark';
    localStorage.setItem(THEME_KEY, next);
    applyTheme(next);
    setThemeState(next);
  };

  return <ThemeContext.Provider value={{ theme, toggleTheme }}>{children}</ThemeContext.Provider>;
}

export function useTheme(): ThemeContextValue {
  const ctx = useContext(ThemeContext);
  if (!ctx) throw new Error('useTheme must be used within a ThemeProvider');
  return ctx;
}
