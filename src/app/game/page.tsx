'use client'

import { useSearchParams, useRouter } from 'next/navigation'
import { Suspense, useEffect, useState, useRef } from 'react'
import { useGame } from '@/hooks/useGame'
import { useTimer } from '@/hooks/useTimer'
import { useLanguage } from '@/contexts/LanguageContext'
import Lobby from '@/components/Lobby'
import QuestionCard from '@/components/QuestionCard'
import Timer from '@/components/Timer'
import AnswerReveal from '@/components/AnswerReveal'
import AdBanner from '@/components/AdBanner'
import { supabase } from '@/lib/supabase'
import {
  MIN_PLAYERS,
  TOTAL_ROUNDS,
  REVEAL_TIME_SECONDS,
  ROUND_TIME_SECONDS,
} from '@/lib/questions'

function PageShell({ children }: { children: React.ReactNode }) {
  return (
    <div
      className="min-h-screen flex flex-col"
      style={{ backgroundColor: '#0c0c14' }}
    >
      <div className="flex-1 flex flex-col items-center justify-center p-4 md:p-8">
        {children}
      </div>
    </div>
  )
}

function LoadingState({ message }: { message: string }) {
  return (
    <PageShell>
      <div role="status" aria-label={message || 'Loading'} className="flex flex-col items-center gap-4">
        <div className="flex gap-1.5" aria-hidden="true">
          {[0, 1, 2].map(i => (
            <span
              key={i}
              className="block w-2 h-2 rounded-full animate-pulse-dot"
              style={{
                backgroundColor: 'rgba(99,102,241,0.6)',
                animationDelay: `${i * 200}ms`,
              }}
            />
          ))}
        </div>
        <p style={{ color: 'rgba(255,255,255,0.35)', fontSize: '0.9rem' }}>{message}</p>
      </div>
    </PageShell>
  )
}

function ErrorState({ message, onGoHome }: { message: string; onGoHome: () => void }) {
  const { t } = useLanguage()
  return (
    <PageShell>
      <div className="flex flex-col items-center gap-6 text-center max-w-sm">
        <div
          className="w-14 h-14 rounded-2xl flex items-center justify-center"
          style={{ backgroundColor: 'rgba(244,63,94,0.12)', border: '1px solid rgba(244,63,94,0.25)' }}
        >
          <svg className="w-7 h-7" viewBox="0 0 24 24" fill="none" stroke="#f43f5e" strokeWidth="2">
            <path strokeLinecap="round" strokeLinejoin="round" d="M12 9v4m0 4h.01M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" />
          </svg>
        </div>
        <p role="alert" style={{ color: '#fb7185', fontWeight: 600 }}>{message}</p>
        <button
          onClick={onGoHome}
          className="px-6 py-3 rounded-xl font-medium text-sm transition-all duration-150 cursor-pointer"
          style={{
            backgroundColor: 'rgba(255,255,255,0.06)',
            border: '1px solid rgba(255,255,255,0.1)',
            color: 'rgba(255,255,255,0.7)',
          }}
          onMouseEnter={e => e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.1)'}
          onMouseLeave={e => e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.06)'}
        >
          {t.goHome}
        </button>
      </div>
    </PageShell>
  )
}

function GameContent() {
  const searchParams = useSearchParams()
  const router = useRouter()
  const code = searchParams.get('code') || ''
  const { t } = useLanguage()

  const {
    game,
    players,
    answers,
    currentPlayer,
    isHost,
    isLoading,
    error,
    startGame,
    submitAnswer,
    advanceRound,
    currentQuestion,
  } = useGame(code)

  const timer = useTimer()
  const advanceCalledRef = useRef(false)
  const advanceTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null)

  const isAllAnswered = (() => {
    if (!currentQuestion) return false
    const roundAnswers = answers.filter(a => a.question_id === currentQuestion.id)
    return roundAnswers.length >= players.length
  })()

  useEffect(() => {
    if (!game || game.status !== 'playing') {
      advanceCalledRef.current = false
      return
    }
    advanceCalledRef.current = false

    if (game.round_started_at) {
      const elapsed = (Date.now() - new Date(game.round_started_at).getTime()) / 1000
      const remaining = Math.max(0, ROUND_TIME_SECONDS - Math.floor(elapsed))
      timer.reset(remaining)
    } else {
      timer.reset(ROUND_TIME_SECONDS)
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps -- timer.reset is stable (useCallback); adding `game` reruns on every field, breaking round isolation
  }, [game?.id, game?.current_round, game?.status])

  useEffect(() => {
    if (!game || !isHost || game.status !== 'playing') return
    if (advanceCalledRef.current) return
    if (isAllAnswered || timer.isExpired) {
      advanceCalledRef.current = true
      advanceRound()
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps -- advanceRound is recreated each render; adding it causes spurious re-runs; advanceCalledRef guards against double-calls
  }, [isAllAnswered, timer.isExpired, game?.status, isHost])

  const [revealCountdown, setRevealCountdown] = useState(REVEAL_TIME_SECONDS)

  useEffect(() => {
    if (game?.status !== 'showing_answer') {
      advanceCalledRef.current = false
      return
    }

    // eslint-disable-next-line react-hooks/set-state-in-effect
    setRevealCountdown(REVEAL_TIME_SECONDS)

    if (advanceTimerRef.current) clearTimeout(advanceTimerRef.current)

    const interval = setInterval(() => {
      setRevealCountdown(prev => {
        if (prev <= 1) {
          clearInterval(interval)
          return 0
        }
        return prev - 1
      })
    }, 1000)

    if (isHost) {
      advanceTimerRef.current = setTimeout(() => {
        if (!advanceCalledRef.current) {
          advanceCalledRef.current = true
          advanceRound()
        }
      }, REVEAL_TIME_SECONDS * 1000)
    }

    return () => {
      clearInterval(interval)
      if (advanceTimerRef.current) clearTimeout(advanceTimerRef.current)
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps -- advanceRound not memoized; see effect above
  }, [game?.id, game?.current_round, game?.status, isHost])

  useEffect(() => {
    if (game?.status === 'results') {
      router.push(`/results?code=${code}`)
    }
  }, [game?.status, code, router])

  const handleManualAdvance = () => {
    if (!isHost || advanceCalledRef.current) return
    if (advanceTimerRef.current) clearTimeout(advanceTimerRef.current)
    advanceCalledRef.current = true
    advanceRound()
  }

  if (isLoading) return <LoadingState message={t.loading} />
  if (error && !game) return <ErrorState message={error} onGoHome={() => router.push('/')} />
  if (!game) return <ErrorState message={t.gameNotFound} onGoHome={() => router.push('/')} />
  if (game.status === 'results') return <LoadingState message={t.loadingResults} />

  return (
    <div className="min-h-screen flex flex-col" style={{ backgroundColor: '#0c0c14' }}>
      {/* Top bar (shown during playing/reveal) */}
      {(game.status === 'playing' || game.status === 'showing_answer') && (
        <div
          className="flex items-center justify-between px-5 py-3.5"
          style={{
            borderBottom: '1px solid rgba(255,255,255,0.05)',
            backgroundColor: 'rgba(12,12,20,0.8)',
            backdropFilter: 'blur(12px)',
          }}
        >
          <div className="flex items-center gap-2">
            <span
              className="w-7 h-7 rounded-lg flex items-center justify-center text-sm font-black"
              style={{
                background: 'linear-gradient(135deg, rgba(99,102,241,0.3), rgba(139,92,246,0.3))',
                border: '1px solid rgba(99,102,241,0.3)',
                color: '#818cf8',
              }}
            >
              ?
            </span>
            <span className="font-bold text-white text-sm">Quiz</span>
          </div>

          <div className="flex items-center gap-1.5">
            {Array.from({ length: TOTAL_ROUNDS }).map((_, i) => (
              <div
                key={i}
                className="h-1.5 rounded-full transition-all duration-300"
                style={{
                  width: i < game.current_round ? '20px' : '8px',
                  backgroundColor:
                    i < game.current_round - 1
                      ? 'rgba(99,102,241,0.8)'
                      : i === game.current_round - 1
                      ? '#818cf8'
                      : 'rgba(255,255,255,0.1)',
                }}
              />
            ))}
          </div>

          <span className="text-xs font-medium font-mono" style={{ color: 'rgba(255,255,255,0.3)' }}>
            {game.current_round}/{TOTAL_ROUNDS}
          </span>
        </div>
      )}

      {/* Main content */}
      <div className="flex-1 flex flex-col items-center justify-center p-4 md:p-8">
        {game.status === 'waiting' && (
          <div className="w-full animate-fade-in">
            {error && (
              <div
                className="mb-4 text-sm text-center px-4 py-3 rounded-xl"
                style={{
                  background: 'rgba(244,63,94,0.08)',
                  border: '1px solid rgba(244,63,94,0.2)',
                  color: '#fb7185',
                }}
              >
                {error}
              </div>
            )}
            <Lobby
              code={code}
              players={players}
              isHost={isHost}
              onStartGame={startGame}
              canStart={players.length >= MIN_PLAYERS}
              onLeaveRoom={async () => {
                localStorage.removeItem('quiz_player')
                if (isHost && game) {
                  await supabase.from('games').delete().eq('id', game.id)
                }
                router.push('/')
              }}
            />
            <AdBanner />
          </div>
        )}

        {game.status === 'playing' && currentQuestion && (
          <div className="w-full max-w-2xl mx-auto animate-scale-in">
            {/* Timer centered above question */}
            <div className="flex justify-center mb-4">
              <Timer fraction={timer.fraction} remaining={timer.remaining} />
            </div>
            <QuestionCard
              question={currentQuestion}
              players={players}
              answers={answers}
              currentPlayerId={currentPlayer?.id ?? ''}
              onAnswer={submitAnswer}
              disabled={timer.isExpired}
            />
          </div>
        )}

        {game.status === 'showing_answer' && currentQuestion && (
          <div className="w-full animate-fade-in">
            <AnswerReveal
              question={currentQuestion}
              players={players}
              answers={answers}
              currentPlayerId={currentPlayer?.id ?? ''}
              onContinue={handleManualAdvance}
              isHost={isHost}
              countdown={revealCountdown}
            />
          </div>
        )}
      </div>
    </div>
  )
}

export default function GamePage() {
  return (
    <Suspense fallback={<LoadingState message="" />}>
      <GameContent />
    </Suspense>
  )
}
