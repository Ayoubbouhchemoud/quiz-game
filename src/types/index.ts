export type GameStatus = 'waiting' | 'playing' | 'showing_answer' | 'results'

export interface Game {
  id: string
  code: string
  host_player_id: string | null
  status: GameStatus
  current_round: number
  round_started_at: string | null
  created_at: string
  next_game_code?: string | null
}

export interface Player {
  id: string
  game_id: string
  name: string
  score: number
  is_host: boolean
  joined_at: string
}

export interface Question {
  id: string
  game_id: string
  round_number: number
  text: string
  options: string[]
  correct_index: number
  category: string
  question_index: number
}

export interface Answer {
  id: string
  question_id: string
  player_id: string
  selected_index: number
  time_taken_ms: number
  created_at: string
}

export interface PlayerWithAnswer extends Player {
  answer?: Answer
}

export interface StoredPlayer {
  id: string
  gameId: string
  name: string
  isHost: boolean
}
