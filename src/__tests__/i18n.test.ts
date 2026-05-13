import { getTranslations, getQuestions } from '@/lib/i18n'
import type { Language, Translations } from '@/lib/i18n'
import { TOTAL_ROUNDS } from '@/lib/questions'

const LANGUAGES: Language[] = ['en', 'de', 'fr', 'es', 'ar']

// All keys defined in the Translations interface
const REQUIRED_KEYS: (keyof Translations)[] = [
  'lang', 'label', 'dir',
  'homeTitle', 'homeSubtitle', 'create', 'join',
  'createGame', 'yourName', 'creating',
  'joinGame', 'roomCode', 'joining',
  'shareCode', 'players', 'host', 'startGame', 'waitingPlayers', 'waitingHost',
  'answered', 'timeRemaining',
  'correctAnswer', 'results', 'timeOut', 'you', 'pts', 'continue', 'nextRound',
  'gameOver', 'finalResults', 'playAgain', 'leaveRoom', 'waitingNewGame',
  'loading', 'gameNotFound', 'goHome', 'loadingResults', 'round', 'of',
  'settings', 'language',
  'failedCreateGame', 'failedCreatePlayer', 'somethingWentWrong',
  'gameAlreadyStarted', 'gameFull', 'nameTaken', 'failedJoin',
  'needPlayers', 'failedQuestions', 'failedStart',
  'settingsTitle', 'settingsSubtitle', 'selectLanguage',
  'categoryGeography', 'categoryHistory', 'categoryLiterature',
  'categoryLanguage', 'categoryArt', 'categoryPopCulture', 'categoryTechnology',
  'medal1st', 'medal2nd', 'medal3rd',
  'copyCode', 'copied',
]

describe('i18n — translation completeness', () => {
  for (const lang of LANGUAGES) {
    describe(`${lang}`, () => {
      const t = getTranslations(lang)

      it('has all required keys with non-empty string values', () => {
        for (const key of REQUIRED_KEYS) {
          const value = t[key]
          expect(typeof value).toBe('string')
          expect((value as string).length).toBeGreaterThan(0)
        }
      })

      it('lang field matches the requested language', () => {
        expect(t.lang).toBe(lang)
      })

      it('dir is ltr or rtl', () => {
        expect(['ltr', 'rtl']).toContain(t.dir)
      })

      it('nextRound contains {n} placeholder', () => {
        expect(t.nextRound).toContain('{n}')
      })
    })
  }
})

describe('i18n — question pool validity', () => {
  for (const lang of LANGUAGES) {
    describe(`${lang} questions`, () => {
      const questions = getQuestions(lang)

      it(`has at least ${TOTAL_ROUNDS} questions`, () => {
        expect(questions.length).toBeGreaterThanOrEqual(TOTAL_ROUNDS)
      })

      it('each question has exactly 4 options', () => {
        for (const q of questions) {
          expect(q.options).toHaveLength(4)
        }
      })

      it('each correctIndex is within bounds (0–3)', () => {
        for (const q of questions) {
          expect(q.correctIndex).toBeGreaterThanOrEqual(0)
          expect(q.correctIndex).toBeLessThanOrEqual(3)
        }
      })

      it('each question and all its options are non-empty strings', () => {
        for (const q of questions) {
          expect(q.text.length).toBeGreaterThan(0)
          expect(q.category.length).toBeGreaterThan(0)
          for (const opt of q.options) {
            expect(opt.length).toBeGreaterThan(0)
          }
        }
      })
    })
  }
})

describe('Arabic RTL sanity', () => {
  it('ar translations have dir=rtl', () => {
    expect(getTranslations('ar').dir).toBe('rtl')
  })

  it('all other languages have dir=ltr', () => {
    for (const lang of LANGUAGES.filter(l => l !== 'ar')) {
      expect(getTranslations(lang).dir).toBe('ltr')
    }
  })
})
