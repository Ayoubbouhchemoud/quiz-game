'use client'

import { useEffect, useState, useCallback } from 'react'
import { supabase } from '@/lib/supabase'
import { Game, Player, Question, Answer, StoredPlayer } from '@/types'
import { TOTAL_ROUNDS, ROUND_TIME_SECONDS } from '@/lib/questions'
import { useLanguage } from '@/contexts/LanguageContext'
import { getQuestions, Language, RawQuestion } from '@/lib/i18n'
import { calculateScore } from '@/lib/game'

const STORAGE_KEY = 'quiz_player'

function getStoredPlayer(): StoredPlayer | null {
  if (typeof window === 'undefined') return null
  const raw = localStorage.getItem(STORAGE_KEY)
  if (!raw) return null
  try { return JSON.parse(raw) } catch { return null }
}

function storePlayer(p: StoredPlayer) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(p))
}

export function clearStoredPlayer() {
  localStorage.removeItem(STORAGE_KEY)
}

interface UseGameReturn {
  game: Game | null
  players: Player[]
  questions: Question[]
  answers: Answer[]
  currentPlayer: StoredPlayer | null
  isHost: boolean
  isLoading: boolean
  error: string | null
  createGame: (name: string) => Promise<string | null>
  joinGame: (code: string, name: string) => Promise<string | null>
  startGame: () => Promise<void>
  submitAnswer: (selectedIndex: number) => Promise<void>
  advanceRound: () => Promise<void>
  currentQuestion: Question | null
}

export function useGame(gameCode?: string): UseGameReturn {
  const { t } = useLanguage()
  const [game, setGame] = useState<Game | null>(null)
  const [players, setPlayers] = useState<Player[]>([])
  const [questions, setQuestions] = useState<Question[]>([])
  const [answers, setAnswers] = useState<Answer[]>([])
  const [currentPlayer, setCurrentPlayer] = useState<StoredPlayer | null>(() => getStoredPlayer())
  const [isLoading, setIsLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [gameId, setGameId] = useState<string | null>(null)

  const isHost = Boolean(currentPlayer?.isHost)

  const currentQuestion = game && game.status === 'playing'
    ? questions.find(q => q.round_number === game.current_round) ?? null
    : null

  const refreshAll = useCallback(async (id: string) => {
    const [gameRes, playerRes, questionRes] = await Promise.all([
      supabase.from('games').select('*').eq('id', id).single(),
      supabase.from('players').select('*').eq('game_id', id),
      supabase.from('questions').select('*').eq('game_id', id),
    ])

    if (gameRes.data) setGame(gameRes.data as Game)
    if (playerRes.data) setPlayers(playerRes.data as Player[])

    const questionsData = questionRes.data as Question[] | null
    if (questionsData) {
      setQuestions(questionsData)
      const qIds = questionsData.map(q => q.id)
      if (qIds.length > 0) {
        const { data: answerData } = await supabase
          .from('answers')
          .select('*')
          .in('question_id', qIds)
        if (answerData) setAnswers(answerData as Answer[])
      }
    }
  }, [])

  useEffect(() => {
    if (!gameCode) return
    const stored = getStoredPlayer()
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (!stored) { setIsLoading(false); return }

    setIsLoading(true)
    setError(null)

    ;(async () => {
      const { data: gameData, error: gameErr } = await supabase
        .from('games')
        .select('*')
        .eq('code', gameCode)
        .maybeSingle()

      if (gameErr || !gameData) {
        if (!gameErr) setError(t.gameNotFound)
        else setError(gameErr.message)
        setIsLoading(false)
        return
      }

      setGame(gameData as Game)
      setGameId(gameData.id)
      await refreshAll(gameData.id)
      setIsLoading(false)
    })()
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [gameCode, refreshAll])

  useEffect(() => {
    if (!gameId) return

    const channel = supabase.channel(`game:${gameId}`)

    channel
      .on('postgres_changes', {
        event: '*', schema: 'public', table: 'games', filter: `id=eq.${gameId}`,
      }, (payload) => {
        setGame(payload.new as Game)
      })
      .on('postgres_changes', {
        event: '*', schema: 'public', table: 'players', filter: `game_id=eq.${gameId}`,
      }, () => {
        supabase.from('players').select('*').eq('game_id', gameId).then(({ data }) => {
          if (data) setPlayers(data as Player[])
        })
      })
      .on('postgres_changes', {
        event: 'INSERT', schema: 'public', table: 'questions', filter: `game_id=eq.${gameId}`,
      }, (payload) => {
        setQuestions(prev => [...prev, payload.new as Question])
      })
      .on('postgres_changes', {
        event: 'INSERT', schema: 'public', table: 'answers', filter: undefined,
      }, (payload) => {
        const newAnswer = payload.new as Answer
        setAnswers(prev => {
          if (prev.find(a => a.id === newAnswer.id)) return prev
          return [...prev, newAnswer]
        })
      })
      .subscribe()

    // Re-fetch state when app returns to foreground — the WebView fires
    // visibilitychange on Android app resume, catching any missed realtime events.
    const handleVisibility = () => {
      if (document.visibilityState === 'visible') refreshAll(gameId)
    }
    document.addEventListener('visibilitychange', handleVisibility)

    return () => {
      document.removeEventListener('visibilitychange', handleVisibility)
      supabase.removeChannel(channel)
    }
  }, [gameId, refreshAll])

  const createGame = async (name: string): Promise<string | null> => {
    try {
      setError(null)
      const code = generateRoomCode()

      const { data: existing } = await supabase
        .from('games').select('id').eq('code', code).maybeSingle()
      if (existing) return createGame(name)

      const { data: gameData, error: gameErr } = await supabase
        .from('games').insert({ code, status: 'waiting', current_round: 0 })
        .select().single()

      if (gameErr || !gameData) { setError(t.failedCreateGame); return null }

      const { data: playerData, error: playerErr } = await supabase
        .from('players').insert({ game_id: gameData.id, name, is_host: true, score: 0 })
        .select().single()

      if (playerErr || !playerData) {
        await supabase.from('games').delete().eq('id', gameData.id)
        setError(t.failedCreatePlayer)
        return null
      }

      const stored: StoredPlayer = { id: playerData.id, gameId: gameData.id, name, isHost: true }
      storePlayer(stored)
      setCurrentPlayer(stored)
      setGameId(gameData.id)
      return gameData.code
    } catch {
      setError(t.somethingWentWrong)
      return null
    }
  }

  const joinGame = async (code: string, name: string): Promise<string | null> => {
    try {
      setError(null)
      const cleaned = code.toUpperCase().trim()

      const { data: gameData } = await supabase
        .from('games').select('*').eq('code', cleaned).maybeSingle()

      if (!gameData) { setError(t.gameNotFound); return null }
      if (gameData.status !== 'waiting') { setError(t.gameAlreadyStarted); return null }

      const { count } = await supabase
        .from('players').select('*', { count: 'exact', head: true })
        .eq('game_id', gameData.id)

      if (count && count >= 4) { setError(t.gameFull); return null }

      const { data: existingName } = await supabase
        .from('players').select('id').eq('game_id', gameData.id).eq('name', name).maybeSingle()
      if (existingName) { setError(t.nameTaken); return null }

      const { data: playerData, error: playerErr } = await supabase
        .from('players').insert({ game_id: gameData.id, name, is_host: false, score: 0 })
        .select().single()

      if (playerErr || !playerData) { setError(t.failedJoin); return null }

      const stored: StoredPlayer = { id: playerData.id, gameId: gameData.id, name, isHost: false }
      storePlayer(stored)
      setCurrentPlayer(stored)
      setGameId(gameData.id)
      return gameData.code
    } catch {
      setError(t.somethingWentWrong)
      return null
    }
  }

  const startGame = async () => {
    if (!game || !isHost) return
    if (players.length < 2) { setError(t.needPlayers); return }

    try {
      setError(null)
      const picked = shuffleAndPickQuestions(7, t.lang)

      const questionsToInsert = picked.map((q, i) => ({
        game_id: game.id,
        round_number: i + 1,
        text: q.text,
        options: q.options,
        correct_index: q.correctIndex,
        category: q.category,
        question_index: q.questionIndex ?? 0,
      }))

      const { data: insertedQuestions, error: qErr } = await supabase
        .from('questions')
        .insert(questionsToInsert)
        .select()
      if (qErr) { setError(t.failedQuestions); return }

      if (insertedQuestions) {
        setQuestions(insertedQuestions as Question[])
      }

      const { error: updateErr } = await supabase
        .from('games')
        .update({
          status: 'playing',
          current_round: 1,
          round_started_at: new Date().toISOString(),
          host_player_id: currentPlayer?.id,
        })
        .eq('id', game.id)

      if (updateErr) { setError(t.failedStart); return }

      setGame(prev => prev ? {
        ...prev,
        status: 'playing',
        current_round: 1,
        round_started_at: new Date().toISOString(),
        host_player_id: currentPlayer?.id ?? null,
      } : prev)
    } catch {
      setError(t.failedStart)
    }
  }

  const submitAnswer = async (selectedIndex: number) => {
    if (!game || !currentQuestion || !currentPlayer) return

    const alreadyAnswered = answers.some(
      a => a.player_id === currentPlayer.id && a.question_id === currentQuestion.id
    )
    if (alreadyAnswered) return

    const roundStart = game.round_started_at
      ? new Date(game.round_started_at).getTime()
      : Date.now()
    const timeTakenMs = Math.min(Date.now() - roundStart, 20000)

    await supabase.from('answers').insert({
      question_id: currentQuestion.id,
      player_id: currentPlayer.id,
      selected_index: selectedIndex,
      time_taken_ms: Math.max(0, timeTakenMs),
    })
  }

  const advanceRound = async () => {
    if (!game || !isHost) return

    const { data: freshGame } = await supabase
      .from('games')
      .select('*')
      .eq('id', game.id)
      .single()

    const currentStatus = (freshGame as Game | null)?.status ?? game.status

    if (currentStatus === 'playing') {
      await supabase
        .from('games')
        .update({ status: 'showing_answer' })
        .eq('id', game.id)
    } else if (currentStatus === 'showing_answer') {
      const g = freshGame as Game
      const finishedRound = g.current_round

      const { data: questions } = await supabase
        .from('questions')
        .select('*')
        .eq('game_id', game.id)
        .eq('round_number', finishedRound)
        .single()

      if (!questions) return
      const question = questions as Question

      const { data: roundAnswers } = await supabase
        .from('answers')
        .select('player_id, selected_index, time_taken_ms')
        .eq('question_id', question.id)

      if (roundAnswers) {
        for (const answer of roundAnswers) {
          if (answer.selected_index === question.correct_index) {
            const { data: player } = await supabase
              .from('players')
              .select('score')
              .eq('id', answer.player_id)
              .single()

            if (player) {
              const points = calculateScore(true, answer.time_taken_ms, ROUND_TIME_SECONDS * 1000)
              await supabase
                .from('players')
                .update({ score: (player as Player).score + points })
                .eq('id', answer.player_id)
            }
          }
        }
      }

      if (finishedRound >= TOTAL_ROUNDS) {
        await supabase
          .from('games')
          .update({ status: 'results' })
          .eq('id', game.id)
      } else {
        await supabase
          .from('games')
          .update({
            status: 'playing',
            current_round: finishedRound + 1,
            round_started_at: new Date().toISOString(),
          })
          .eq('id', game.id)
      }
    }
  }

  return {
    game,
    players,
    questions,
    answers,
    currentPlayer,
    isHost,
    isLoading,
    error,
    createGame,
    joinGame,
    startGame,
    submitAnswer,
    advanceRound,
    currentQuestion,
  }
}

function generateRoomCode(): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
  let code = ''
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)]
  }
  return code
}

const COOLDOWN_MS = 60 * 24 * 60 * 60 * 1000
const COOLDOWN_KEY = 'quiz_question_cooldown'

function getCooldownMap(): Record<string, number> {
  if (typeof window === 'undefined') return {}
  try {
    return JSON.parse(localStorage.getItem(COOLDOWN_KEY) || '{}')
  } catch {
    return {}
  }
}

function saveCooldownMap(map: Record<string, number>) {
  try {
    localStorage.setItem(COOLDOWN_KEY, JSON.stringify(map))
  } catch {}
}

interface PickedQuestion extends RawQuestion {
  questionIndex: number
}

function shuffleAndPickQuestions(count: number, lang: string = 'en'): PickedQuestion[] {
  const all = getQuestions(lang as Language)
  const indices = Array.from({ length: all.length }, (_, i) => i)
  const now = Date.now()
  const cooldown = getCooldownMap()

  const available = indices.filter(i => {
    const lastUsed = cooldown[String(i)]
    return !lastUsed || (now - lastUsed) > COOLDOWN_MS
  })

  const pool = available.length >= count ? available : [...indices]

  for (let i = pool.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [pool[i], pool[j]] = [pool[j], pool[i]]
  }

  const pickedIndices = pool.slice(0, count)

  const updated = { ...cooldown }
  for (const idx of pickedIndices) {
    updated[String(idx)] = now
  }
  saveCooldownMap(updated)

  return pickedIndices.map(idx => ({ ...all[idx], questionIndex: idx }))
}
