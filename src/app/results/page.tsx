'use client'

import { useSearchParams, useRouter } from 'next/navigation'
import { Suspense } from 'react'
import { useGame } from '@/hooks/useGame'
import { useLanguage } from '@/contexts/LanguageContext'
import ResultsScreen from '@/components/ResultsScreen'
import AdBanner from '@/components/AdBanner'
import { supabase } from '@/lib/supabase'

function getStoredPlayer() {
  if (typeof window === 'undefined') return null
  const raw = localStorage.getItem('quiz_player')
  if (!raw) return null
  try { return JSON.parse(raw) } catch { return null }
}

function ResultsContent() {
  const searchParams = useSearchParams()
  const router = useRouter()
  const code = searchParams.get('code') || ''
  const { t } = useLanguage()

  const { game, players, currentPlayer, isLoading, error } = useGame(code)

  const stored = getStoredPlayer()
  const hostPlayer = players.find(p => p.is_host)
  const computedIsHost = Boolean(hostPlayer && stored && hostPlayer.id === stored.id)

  const handlePlayAgain = async () => {
    if (!currentPlayer || !game || !computedIsHost) return

    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    let newCode = ''
    for (let i = 0; i < 6; i++) newCode += chars[Math.floor(Math.random() * chars.length)]

    const { data: existing } = await supabase
      .from('games')
      .select('id')
      .eq('code', newCode)
      .maybeSingle()

    if (existing) { handlePlayAgain(); return }

    const { data: newGame } = await supabase
      .from('games')
      .insert({ code: newCode, status: 'waiting', current_round: 0 })
      .select()
      .single()

    if (!newGame) return

    const { data: player } = await supabase
      .from('players')
      .insert({ game_id: newGame.id, name: currentPlayer.name, is_host: true, score: 0 })
      .select()
      .single()

    if (!player) return

    await supabase
      .from('games')
      .update({ next_game_code: newCode })
      .eq('id', game.id)

    localStorage.setItem(
      'quiz_player',
      JSON.stringify({ id: player.id, gameId: newGame.id, name: currentPlayer.name, isHost: true })
    )
    router.push(`/game?code=${newCode}`)
  }

  const handleAcceptPlayAgain = async () => {
    if (!currentPlayer || !game?.next_game_code) return

    const newCode = game.next_game_code

    const { data: newGame } = await supabase
      .from('games')
      .select('*')
      .eq('code', newCode)
      .maybeSingle()

    if (!newGame) return

    const { count } = await supabase
      .from('players')
      .select('*', { count: 'exact', head: true })
      .eq('game_id', newGame.id)

    if (count && count >= 4) return

    const { data: player } = await supabase
      .from('players')
      .insert({ game_id: newGame.id, name: currentPlayer.name, is_host: false, score: 0 })
      .select()
      .single()

    if (!player) return

    localStorage.setItem(
      'quiz_player',
      JSON.stringify({ id: player.id, gameId: newGame.id, name: currentPlayer.name, isHost: false })
    )
    router.push(`/game?code=${newCode}`)
  }

  const handleLeaveRoom = () => {
    localStorage.removeItem('quiz_player')
    router.push('/')
  }

  if (isLoading) {
    return (
      <div
        className="min-h-screen flex items-center justify-center"
        style={{ backgroundColor: '#0c0c14' }}
      >
        <div className="flex flex-col items-center gap-4">
          <div className="flex gap-1.5">
            {[0, 1, 2].map(i => (
              <span
                key={i}
                className="block w-2 h-2 rounded-full animate-pulse-dot"
                style={{ backgroundColor: 'rgba(245,158,11,0.6)', animationDelay: `${i * 200}ms` }}
              />
            ))}
          </div>
          <p style={{ color: 'rgba(255,255,255,0.35)', fontSize: '0.9rem' }}>{t.loadingResults}</p>
        </div>
      </div>
    )
  }

  if (error || !game) {
    return (
      <div
        className="min-h-screen flex flex-col items-center justify-center gap-6 p-6"
        style={{ backgroundColor: '#0c0c14' }}
      >
        <p style={{ color: '#fb7185', fontWeight: 600 }}>{error || t.gameNotFound}</p>
        <button
          onClick={() => router.push('/')}
          className="px-6 py-3 rounded-xl font-medium text-sm cursor-pointer"
          style={{
            backgroundColor: 'rgba(255,255,255,0.06)',
            border: '1px solid rgba(255,255,255,0.1)',
            color: 'rgba(255,255,255,0.7)',
          }}
        >
          {t.goHome}
        </button>
      </div>
    )
  }

  return (
    <div
      className="min-h-screen flex flex-col p-4 md:p-8"
      style={{ backgroundColor: '#0c0c14' }}
    >
      <div className="flex-1 flex items-center justify-center">
        <div className="w-full animate-slide-up">
          <ResultsScreen
            players={players}
            isHost={computedIsHost}
            onPlayAgain={handlePlayAgain}
            onLeaveRoom={handleLeaveRoom}
            nextGameCode={game?.next_game_code}
            onAcceptPlayAgain={handleAcceptPlayAgain}
            onDeclinePlayAgain={handleLeaveRoom}
          />
        </div>
      </div>
      <AdBanner />
    </div>
  )
}

export default function ResultsPage() {
  return (
    <Suspense fallback={
      <div className="min-h-screen flex items-center justify-center" style={{ backgroundColor: '#0c0c14' }}>
        <div className="flex gap-1.5">
          {[0, 1, 2].map(i => (
            <span key={i} className="block w-2 h-2 rounded-full animate-pulse-dot" style={{ backgroundColor: 'rgba(245,158,11,0.6)', animationDelay: `${i * 200}ms` }} />
          ))}
        </div>
      </div>
    }>
      <ResultsContent />
    </Suspense>
  )
}
