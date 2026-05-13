export type Language = 'en' | 'de' | 'fr' | 'es' | 'ar'

export interface RawQuestion {
  text: string
  options: string[]
  correctIndex: number
  category: string
  questionIndex?: number
}

export interface Translations {
  lang: Language
  label: string
  dir: 'ltr' | 'rtl'
  // Home
  homeTitle: string
  homeSubtitle: string
  create: string
  join: string
  // Create
  createGame: string
  yourName: string
  creating: string
  // Join
  joinGame: string
  roomCode: string
  joining: string
  // Lobby
  shareCode: string
  players: string
  host: string
  startGame: string
  waitingPlayers: string
  waitingHost: string
  // Question
  answered: string
  // Timer
  timeRemaining: string
  // Reveal
  correctAnswer: string
  results: string
  timeOut: string
  you: string
  pts: string
  continue: string
  nextRound: string
  // Results
  gameOver: string
  finalResults: string
  playAgain: string
  leaveRoom: string
  waitingNewGame: string
  // General
  loading: string
  gameNotFound: string
  goHome: string
  loadingResults: string
  round: string
  of: string
  settings: string
  language: string
  // Errors
  failedCreateGame: string
  failedCreatePlayer: string
  somethingWentWrong: string
  gameAlreadyStarted: string
  gameFull: string
  nameTaken: string
  failedJoin: string
  needPlayers: string
  failedQuestions: string
  failedStart: string
  // Settings page
  settingsTitle: string
  settingsSubtitle: string
  selectLanguage: string
  // Categories
  categoryGeography: string
  categoryHistory: string
  categoryLiterature: string
  categoryLanguage: string
  categoryArt: string
  categoryPopCulture: string
  categoryTechnology: string
  // Medals
  medal1st: string
  medal2nd: string
  medal3rd: string
  // Copy
  copyCode: string
  copied: string
}

export const LANGUAGE_LIST: { value: Language; label: string }[] = [
  { value: 'en', label: 'English' },
  { value: 'de', label: 'Deutsch' },
  { value: 'fr', label: 'Français' },
  { value: 'es', label: 'Español' },
  { value: 'ar', label: 'العربية' },
]
