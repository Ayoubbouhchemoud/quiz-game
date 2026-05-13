import { Language, Translations, RawQuestion } from './types'
import { enTranslations, enQuestions } from './en'
import { deTranslations, deQuestions } from './de'
import { frTranslations, frQuestions } from './fr'
import { esTranslations, esQuestions } from './es'
import { arTranslations, arQuestions } from './ar'

const translationMap: Record<Language, Translations> = {
  en: enTranslations,
  de: deTranslations,
  fr: frTranslations,
  es: esTranslations,
  ar: arTranslations,
}

const questionMap: Record<Language, RawQuestion[]> = {
  en: enQuestions,
  de: deQuestions,
  fr: frQuestions,
  es: esQuestions,
  ar: arQuestions,
}

export function getTranslations(lang: Language): Translations {
  return translationMap[lang]
}

export function getQuestions(lang: Language): RawQuestion[] {
  return questionMap[lang]
}

export { LANGUAGE_LIST } from './types'
export type { Language, Translations, RawQuestion } from './types'
