'use client'

import { createContext, useContext, useState, ReactNode } from 'react'
import { Language, Translations, getTranslations, LANGUAGE_LIST } from '@/lib/i18n'

interface LanguageContextValue {
  lang: Language
  t: Translations
  setLang: (lang: Language) => void
  availableLangs: typeof LANGUAGE_LIST
}

const LanguageContext = createContext<LanguageContextValue | null>(null)

const STORAGE_KEY = 'quiz_language'

function getInitialLanguage(): Language {
  if (typeof window === 'undefined') return 'en'
  const stored = localStorage.getItem(STORAGE_KEY)
  if (stored === 'en' || stored === 'de' || stored === 'fr' || stored === 'es' || stored === 'ar') {
    return stored
  }
  const browserLang = navigator.language.slice(0, 2)
  if (browserLang === 'de' || browserLang === 'fr' || browserLang === 'es' || browserLang === 'ar') {
    return browserLang
  }
  return 'en'
}

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [lang, setLangState] = useState<Language>(() => getInitialLanguage())

  const setLang = (newLang: Language) => {
    setLangState(newLang)
    localStorage.setItem(STORAGE_KEY, newLang)
  }

  const t = getTranslations(lang)

  return (
    <LanguageContext.Provider value={{ lang, t, setLang, availableLangs: LANGUAGE_LIST }}>
      {children}
    </LanguageContext.Provider>
  )
}

export function useLanguage(): LanguageContextValue {
  const ctx = useContext(LanguageContext)
  if (!ctx) throw new Error('useLanguage must be used within LanguageProvider')
  return ctx
}
