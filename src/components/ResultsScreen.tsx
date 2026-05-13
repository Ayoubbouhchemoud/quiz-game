'use client'

import { Player } from '@/types'
import { useLanguage } from '@/contexts/LanguageContext'

interface ResultsScreenProps {
  players: Player[]
  isHost: boolean
  onPlayAgain: () => void
  onLeaveRoom: () => void
  nextGameCode?: string | null
  onAcceptPlayAgain?: () => void
  onDeclinePlayAgain?: () => void
}

const PODIUM_STYLES = [
  {
    bg: 'rgba(245,158,11,0.1)',
    border: 'rgba(245,158,11,0.3)',
    shadow: 'rgba(245,158,11,0.15)',
    rankColor: '#f59e0b',
    rankBg: 'rgba(245,158,11,0.15)',
    rankBorder: 'rgba(245,158,11,0.3)',
    scoreColor: '#fbbf24',
    height: 'auto',
  },
  {
    bg: 'rgba(148,163,184,0.07)',
    border: 'rgba(148,163,184,0.2)',
    shadow: 'rgba(148,163,184,0.08)',
    rankColor: '#94a3b8',
    rankBg: 'rgba(148,163,184,0.12)',
    rankBorder: 'rgba(148,163,184,0.25)',
    scoreColor: '#cbd5e1',
    height: 'auto',
  },
  {
    bg: 'rgba(180,83,9,0.08)',
    border: 'rgba(180,83,9,0.25)',
    shadow: 'rgba(180,83,9,0.1)',
    rankColor: '#d97706',
    rankBg: 'rgba(180,83,9,0.12)',
    rankBorder: 'rgba(180,83,9,0.25)',
    scoreColor: '#fbbf24',
    height: 'auto',
  },
]

const MEDALS = ['🥇', '🥈', '🥉']
const MEDAL_LABELS = ['1st', '2nd', '3rd']

const PLAYER_COLORS = [
  { bg: 'rgba(99,102,241,0.25)', border: 'rgba(99,102,241,0.4)', text: '#818cf8' },
  { bg: 'rgba(139,92,246,0.25)', border: 'rgba(139,92,246,0.4)', text: '#a78bfa' },
  { bg: 'rgba(16,185,129,0.25)', border: 'rgba(16,185,129,0.4)', text: '#34d399' },
  { bg: 'rgba(245,158,11,0.25)', border: 'rgba(245,158,11,0.4)', text: '#fbbf24' },
]

export default function ResultsScreen({ players, isHost, onPlayAgain, onLeaveRoom, nextGameCode, onAcceptPlayAgain, onDeclinePlayAgain }: ResultsScreenProps) {
  const { t } = useLanguage()
  const sorted = [...players].sort((a, b) => b.score - a.score)
  const podium = sorted.slice(0, Math.min(3, sorted.length))
  const remaining = sorted.slice(3)

  const maxScore = sorted[0]?.score ?? 1

  return (
    <div className="flex flex-col items-center gap-8 w-full max-w-lg mx-auto">
      {/* Header */}
      <div className="text-center animate-fade-up">
        <div className="text-5xl mb-4">🏆</div>
        <h1
          className="text-3xl font-black mb-2"
          style={{
            background: 'linear-gradient(135deg, #fde68a 0%, #f59e0b 50%, #d97706 100%)',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent',
            backgroundClip: 'text',
            letterSpacing: '-0.03em',
          }}
        >
          {t.gameOver}
        </h1>
        <p style={{ color: 'rgba(255,255,255,0.4)', fontSize: '0.9rem' }}>{t.finalResults}</p>
      </div>

      {/* Podium */}
      <div className="w-full space-y-3">
        {podium.map((p, i) => {
          const style = PODIUM_STYLES[i]
          const originalIdx = players.findIndex(pl => pl.id === p.id)
          const pc = PLAYER_COLORS[originalIdx % PLAYER_COLORS.length]
          const scorePct = maxScore > 0 ? (p.score / maxScore) * 100 : 0

          return (
            <div
              key={p.id}
              className={`rounded-2xl p-4 animate-fade-up ${i === 0 ? 'animate-winner-shine' : ''}`}
              style={{
                backgroundColor: style.bg,
                border: `1px solid ${style.border}`,
                boxShadow: `0 8px 32px ${style.shadow}`,
                animationDelay: `${i * 120}ms`,
              }}
            >
              <div className="flex items-center gap-4">
                {/* Medal */}
                <div className="text-3xl select-none shrink-0">{MEDALS[i]}</div>

                {/* Avatar */}
                <div
                  className="w-10 h-10 rounded-xl flex items-center justify-center font-bold text-base shrink-0"
                  style={{ backgroundColor: pc.bg, border: `1px solid ${pc.border}`, color: pc.text }}
                >
                  {p.name.charAt(0).toUpperCase()}
                </div>

                {/* Name + score bar */}
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between mb-1.5">
                    <div className="flex items-center gap-2 min-w-0">
                      <span className="font-bold text-white truncate">{p.name}</span>
                      <span
                        className="text-xs px-2 py-0.5 rounded-full font-medium shrink-0"
                        style={{
                          backgroundColor: style.rankBg,
                          border: `1px solid ${style.rankBorder}`,
                          color: style.rankColor,
                        }}
                      >
                        {MEDAL_LABELS[i]}
                      </span>
                    </div>
                    <span
                      className="font-black text-lg font-mono tabular-nums shrink-0 ml-4 animate-score-pop"
                      style={{ color: style.scoreColor, animationDelay: `${i * 120 + 200}ms` }}
                    >
                      {p.score}
                    </span>
                  </div>
                  {/* Score bar */}
                  <div className="h-1.5 rounded-full overflow-hidden" style={{ backgroundColor: 'rgba(255,255,255,0.06)' }}>
                    <div
                      className="h-full rounded-full transition-all duration-700"
                      style={{
                        width: `${scorePct}%`,
                        backgroundColor: style.rankColor,
                        boxShadow: `0 0 8px ${style.rankColor}`,
                        transitionDelay: `${i * 120 + 300}ms`,
                      }}
                    />
                  </div>
                </div>
              </div>
            </div>
          )
        })}

        {/* Remaining players */}
        {remaining.length > 0 && (
          <>
            <div className="flex items-center gap-3 my-2">
              <div className="flex-1 h-px" style={{ backgroundColor: 'rgba(255,255,255,0.06)' }} />
              <span className="text-xs" style={{ color: 'rgba(255,255,255,0.2)' }}>others</span>
              <div className="flex-1 h-px" style={{ backgroundColor: 'rgba(255,255,255,0.06)' }} />
            </div>
            <div className="space-y-2">
              {remaining.map((p, i) => {
                const rank = i + 4
                const originalIdx = players.findIndex(pl => pl.id === p.id)
                const pc = PLAYER_COLORS[originalIdx % PLAYER_COLORS.length]
                return (
                  <div
                    key={p.id}
                    className="flex items-center justify-between px-4 py-3 rounded-xl"
                    style={{
                      backgroundColor: 'rgba(255,255,255,0.03)',
                      border: '1px solid rgba(255,255,255,0.06)',
                    }}
                  >
                    <div className="flex items-center gap-3">
                      <span className="text-sm w-6 text-center font-bold" style={{ color: 'rgba(255,255,255,0.3)' }}>{rank}</span>
                      <div
                        className="w-8 h-8 rounded-lg flex items-center justify-center font-bold text-xs"
                        style={{ backgroundColor: pc.bg, color: pc.text }}
                      >
                        {p.name.charAt(0).toUpperCase()}
                      </div>
                      <span className="font-medium text-sm" style={{ color: 'rgba(255,255,255,0.6)' }}>{p.name}</span>
                    </div>
                    <span className="font-bold font-mono" style={{ color: 'rgba(255,255,255,0.5)' }}>{p.score}</span>
                  </div>
                )
              })}
            </div>
          </>
        )}
      </div>

      {/* Actions */}
      {isHost ? (
        <button
          onClick={onPlayAgain}
          className="w-full py-4 rounded-xl font-bold text-lg text-white transition-all duration-200 cursor-pointer"
          style={{
            background: 'linear-gradient(135deg, #6366f1 0%, #4f46e5 100%)',
            boxShadow: '0 6px 24px rgba(99,102,241,0.4)',
            border: '1px solid rgba(99,102,241,0.5)',
          }}
          onMouseEnter={e => {
            e.currentTarget.style.boxShadow = '0 8px 32px rgba(99,102,241,0.55)'
            e.currentTarget.style.transform = 'translateY(-1px)'
          }}
          onMouseLeave={e => {
            e.currentTarget.style.boxShadow = '0 6px 24px rgba(99,102,241,0.4)'
            e.currentTarget.style.transform = 'translateY(0)'
          }}
        >
          {t.playAgain}
        </button>
      ) : nextGameCode ? (
        <div className="w-full space-y-3 animate-fade-in">
          <button
            onClick={onAcceptPlayAgain}
            className="w-full py-4 rounded-xl font-bold text-lg text-white transition-all duration-200 cursor-pointer"
            style={{
              background: 'linear-gradient(135deg, #10b981 0%, #059669 100%)',
              boxShadow: '0 6px 24px rgba(16,185,129,0.4)',
              border: '1px solid rgba(16,185,129,0.5)',
            }}
            onMouseEnter={e => {
              e.currentTarget.style.boxShadow = '0 8px 32px rgba(16,185,129,0.55)'
              e.currentTarget.style.transform = 'translateY(-1px)'
            }}
            onMouseLeave={e => {
              e.currentTarget.style.boxShadow = '0 6px 24px rgba(16,185,129,0.4)'
              e.currentTarget.style.transform = 'translateY(0)'
            }}
          >
            {t.playAgain}
          </button>
          <button
            onClick={onDeclinePlayAgain}
            className="w-full py-3 rounded-xl font-medium text-sm transition-all duration-150 cursor-pointer"
            style={{
              backgroundColor: 'rgba(255,255,255,0.04)',
              border: '1px solid rgba(255,255,255,0.07)',
              color: 'rgba(255,255,255,0.35)',
            }}
            onMouseEnter={e => {
              e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.08)'
              e.currentTarget.style.color = 'rgba(255,255,255,0.65)'
            }}
            onMouseLeave={e => {
              e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.04)'
              e.currentTarget.style.color = 'rgba(255,255,255,0.35)'
            }}
          >
            {t.leaveRoom}
          </button>
        </div>
      ) : (
        <div
          className="w-full text-center py-4 px-6 rounded-xl"
          style={{
            backgroundColor: 'rgba(255,255,255,0.03)',
            border: '1px solid rgba(255,255,255,0.06)',
          }}
        >
          <div className="flex items-center justify-center gap-2">
            <span className="flex gap-1">
              {[0, 1, 2].map(i => (
                <span
                  key={i}
                  className="block w-1.5 h-1.5 rounded-full animate-pulse-dot"
                  style={{
                    backgroundColor: 'rgba(255,255,255,0.3)',
                    animationDelay: `${i * 250}ms`,
                  }}
                />
              ))}
            </span>
            <p className="text-sm" style={{ color: 'rgba(255,255,255,0.4)' }}>{t.waitingNewGame}</p>
          </div>
        </div>
      )}

      <button
        onClick={onLeaveRoom}
        className="w-full py-3 rounded-xl font-medium text-sm transition-all duration-150 cursor-pointer"
        style={{
          backgroundColor: 'rgba(255,255,255,0.04)',
          border: '1px solid rgba(255,255,255,0.07)',
          color: 'rgba(255,255,255,0.35)',
        }}
        onMouseEnter={e => {
          e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.08)'
          e.currentTarget.style.color = 'rgba(255,255,255,0.65)'
        }}
        onMouseLeave={e => {
          e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.04)'
          e.currentTarget.style.color = 'rgba(255,255,255,0.35)'
        }}
      >
        {t.leaveRoom}
      </button>
    </div>
  )
}
