import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import {
  arabicPluralCategory,
  buildI18nHelpers,
  type I18nHelpers,
  type LocaleCode,
  type LocalePreference,
  type TranslationKey,
} from './helpers';

export { arabicPluralCategory, buildI18nHelpers };
export type { I18nHelpers, LocaleCode, LocalePreference, TranslationKey };

const LOCALE_STORAGE_KEY = 'yalafix_locale';

const dictionaryCache = new Map<LocaleCode, Record<string, string>>();
const pendingLoads = new Map<LocaleCode, Promise<Record<string, string>>>();

export async function loadLocaleDictionary(
  locale: LocaleCode,
): Promise<Record<string, string>> {
  const cached = dictionaryCache.get(locale);
  if (cached) return cached;

  const existing = pendingLoads.get(locale);
  if (existing) return existing;

  const promise = (locale === 'ar' ? import('./ar.json') : import('./en.json'))
    .then((mod) => {
      const dict = mod.default as Record<string, string>;
      dictionaryCache.set(locale, dict);
      return dict;
    })
    .finally(() => {
      pendingLoads.delete(locale);
    });

  pendingLoads.set(locale, promise);
  return promise;
}

function resolveSystemLocale(): LocaleCode {
  if (typeof navigator === 'undefined') return 'en';
  const langs = navigator.languages?.length ? navigator.languages : [navigator.language];
  for (const lang of langs) {
    if (lang?.toLowerCase().startsWith('ar')) return 'ar';
    if (lang?.toLowerCase().startsWith('en')) return 'en';
  }
  return 'en';
}

function readStoredPreference(): LocalePreference {
  try {
    const val = localStorage.getItem(LOCALE_STORAGE_KEY);
    if (val === 'ar' || val === 'en') return val;
    return null;
  } catch {
    return null;
  }
}

const LocaleContext = createContext<I18nHelpers | null>(null);

export const LocaleProvider: React.FC<{
  children: React.ReactNode;
  initialLocale?: LocaleCode;
  initialDictionary?: Record<string, string>;
}> = ({ children, initialLocale, initialDictionary }) => {
  const [preference, setPrefState] = useState<LocalePreference>(() =>
    initialLocale !== undefined ? initialLocale : readStoredPreference(),
  );
  const targetLocale: LocaleCode = preference ?? resolveSystemLocale();

  const [loadedState, setLoadedState] = useState<{
    locale: LocaleCode;
    dict: Record<string, string>;
  } | null>(() => {
    if (initialLocale && initialDictionary) {
      dictionaryCache.set(initialLocale, initialDictionary);
      return { locale: initialLocale, dict: initialDictionary };
    }
    const cached = dictionaryCache.get(targetLocale);
    return cached ? { locale: targetLocale, dict: cached } : null;
  });

  const [loadError, setLoadError] = useState<Error | null>(null);
  const requestIdRef = useRef(0);

  if (loadError) {
    throw loadError;
  }

  const cachedTargetDict = dictionaryCache.get(targetLocale);

  useEffect(() => {
    if (dictionaryCache.get(targetLocale)) {
      return;
    }

    const reqId = ++requestIdRef.current;
    loadLocaleDictionary(targetLocale)
      .then((dict) => {
        if (requestIdRef.current === reqId) {
          setLoadedState({ locale: targetLocale, dict });
        }
      })
      .catch((err) => {
        if (requestIdRef.current === reqId) {
          setLoadError(err instanceof Error ? err : new Error('Failed to load locale resources.'));
        }
      });
  }, [targetLocale]);

  const setPreference = useCallback((pref: LocalePreference) => {
    setPrefState(pref);
    try {
      if (pref === null) {
        localStorage.removeItem(LOCALE_STORAGE_KEY);
      } else {
        localStorage.setItem(LOCALE_STORAGE_KEY, pref);
      }
    } catch {
      // Ignore storage errors in restricted browsing modes.
    }
  }, []);

  const activeLocale = cachedTargetDict ? targetLocale : (loadedState?.locale ?? targetLocale);
  const activeDict = cachedTargetDict ?? loadedState?.dict;

  useEffect(() => {
    document.documentElement.lang = activeLocale;
    document.documentElement.dir = activeLocale === 'ar' ? 'rtl' : 'ltr';
    if (activeDict?.appTitle) {
      document.title = activeDict.appTitle;
    }
  }, [activeLocale, activeDict]);

  const value = useMemo(() => {
    if (!activeDict) return null;
    return buildI18nHelpers(
      activeLocale,
      preference,
      activeDict,
      dictionaryCache.get('en'),
      setPreference,
    );
  }, [activeLocale, activeDict, preference, setPreference]);

  if (!value) {
    const isRtl = targetLocale === 'ar';
    return (
      <div
        dir={isRtl ? 'rtl' : 'ltr'}
        role="status"
        aria-live="polite"
        aria-label={isRtl ? 'جاري التحميل' : 'Loading'}
        className="app-viewport flex min-h-dvh items-center justify-center bg-white"
      >
        <div className="h-10 w-10 animate-spin rounded-full border-[3px] border-[#DFE5F1] border-t-[#254A9B]" />
      </div>
    );
  }

  return <LocaleContext.Provider value={value}>{children}</LocaleContext.Provider>;
};

export function useI18n(): I18nHelpers {
  const ctx = useContext(LocaleContext);
  if (!ctx) throw new Error('useI18n must be used within LocaleProvider');
  return ctx;
}
