import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';
import type { UzbekScript } from '@arzonbor/shared';
import { translations, type Language } from './translations.js';
import { deepToCyrillic } from './cyrillic.js';
import { setDisplayScript } from '../displayName.js';

export type { Language } from './translations.js';
export type { UzbekScript } from '@arzonbor/shared';

/** What the person picks on the language screen: Uzbek comes in two scripts. */
export type LanguageChoice = 'uz' | 'uz-cyrl' | 'ru' | 'en';

export const LANGUAGE_CHOICE_LABELS: Record<LanguageChoice, string> = {
  uz: "O'zbekcha",
  'uz-cyrl': 'Ўзбекча',
  ru: 'Русский',
  en: 'English',
};

const LANGUAGE_KEY = 'arzonbor_language';
const SCRIPT_KEY = 'arzonbor_uz_script';

function readStoredLanguage(): Language {
  try {
    const stored = localStorage.getItem(LANGUAGE_KEY);
    return stored === 'uz' || stored === 'ru' || stored === 'en' ? stored : 'uz';
  } catch {
    return 'uz';
  }
}

function readStoredScript(): UzbekScript {
  try {
    return localStorage.getItem(SCRIPT_KEY) === 'cyrillic' ? 'cyrillic' : 'latin';
  } catch {
    return 'latin';
  }
}

const uzCyrillic = deepToCyrillic(translations.uz);

interface LanguageContextValue {
  language: Language;
  /** Script for Uzbek; ignored for Russian/English. */
  script: UzbekScript;
  choice: LanguageChoice;
  setLanguage: (lang: Language) => void;
  setChoice: (choice: LanguageChoice) => void;
  t: (typeof translations)['uz'];
}

const LanguageContext = createContext<LanguageContextValue | null>(null);

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [language, setLanguageState] = useState<Language>(readStoredLanguage);
  const [script, setScriptState] = useState<UzbekScript>(readStoredScript);

  const setLanguage = (lang: Language) => {
    try {
      localStorage.setItem(LANGUAGE_KEY, lang);
    } catch {
      // private mode: the choice just isn't remembered
    }
    setLanguageState(lang);
  };

  const setChoice = (choice: LanguageChoice) => {
    const nextScript: UzbekScript = choice === 'uz-cyrl' ? 'cyrillic' : 'latin';
    if (choice === 'uz' || choice === 'uz-cyrl') {
      try {
        localStorage.setItem(SCRIPT_KEY, nextScript);
      } catch {
        // see above
      }
      setScriptState(nextScript);
    }
    setLanguage(choice === 'uz-cyrl' ? 'uz' : choice);
  };

  const cyrillic = language === 'uz' && script === 'cyrillic';
  // Product names drawn anywhere below follow the same script.
  setDisplayScript(cyrillic ? 'cyrillic' : 'latin');

  const value = useMemo<LanguageContextValue>(
    () => ({
      language,
      script,
      choice: cyrillic ? 'uz-cyrl' : language,
      setLanguage,
      setChoice,
      t: cyrillic ? uzCyrillic : translations[language],
    }),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [language, script],
  );

  return <LanguageContext.Provider value={value}>{children}</LanguageContext.Provider>;
}

export function useLanguage() {
  const ctx = useContext(LanguageContext);
  if (!ctx) throw new Error('useLanguage must be used within a LanguageProvider');
  return ctx;
}
