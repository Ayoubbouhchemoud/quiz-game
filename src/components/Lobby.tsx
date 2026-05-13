'use client'

import { useState } from 'react'
import { Player } from '@/types'
import { MAX_PLAYERS, MIN_PLAYERS } from '@/lib/questions'
import { useLanguage } from '@/contexts/LanguageContext'

interface LobbyProps {
  code: string
  players: Player[]
  isHost: boolean
  onStartGame: () => void
  canStart: boolean
  onLeaveRoom: () => void
}

const PLAYER_COLORS = [
  { bg: 'rgba(99,102,241,0.25)', border: 'rgba(99,102,241,0.5)', text: '#818cf8', dot: '#6366f1' },
  { bg: 'rgba(139,92,246,0.25)', border: 'rgba(139,92,246,0.5)', text: '#a78bfa', dot: '#8b5cf6' },
  { bg: 'rgba(16,185,129,0.25)', border: 'rgba(16,185,129,0.5)', text: '#34d399', dot: '#10b981' },
  { bg: 'rgba(245,158,11,0.25)', border: 'rgba(245,158,11,0.5)', text: '#fbbf24', dot: '#f59e0b' },
]

function PlayerAvatar({ name, colorIdx }: { name: string; colorIdx: number }) {
  const c = PLAYER_COLORS[colorIdx % PLAYER_COLORS.length]
  return (
    <div
      className="w-9 h-9 rounded-xl flex items-center justify-center font-bold text-sm shrink-0"
      style={{
        backgroundColor: c.bg,
        border: `1px solid ${c.border}`,
        color: c.text,
      }}
    >
      {name.charAt(0).toUpperCase()}
    </div>
  )
}

export default function Lobby({ code, players, isHost, onStartGame, canStart, onLeaveRoom }: LobbyProps) {
  const { t } = useLanguage()
  const [copied, setCopied] = useState(false)

  const handleCopy = () => {
    navigator.clipboard.writeText(code).catch(() => {})
    setCopied(true)
    setTimeout(() => setCopied(false), 2000)
  }

  return (
    <div className="flex flex-col items-center gap-8 w-full max-w-md mx-auto">
      {/* Room code card */}
      <div
        className="w-full rounded-2xl p-6 text-center"
        style={{
          backgroundColor: '#131320',
          border: '1px solid rgba(255,255,255,0.07)',
          boxShadow: '0 8px 32px rgba(0,0,0,0.4)',
        }}
      >
        <p className="text-xs font-semibold tracking-widest uppercase mb-3" style={{ color: 'rgba(255,255,255,0.35)' }}>
          {t.roomCode}
        </p>
        <div className="flex items-center justify-center gap-3">
          <span
            className="font-black tracking-[0.35em] text-3xl"
            style={{
              color: '#a5b4fc',
              textShadow: '0 0 24px rgba(165,180,252,0.3)',
              letterSpacing: '0.35em',
            }}
          >
            {code}
          </span>
          <button
            onClick={handleCopy}
            className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg font-medium text-sm transition-all duration-150 cursor-pointer"
            style={{
              backgroundColor: copied ? 'rgba(16,185,129,0.15)' : 'rgba(255,255,255,0.06)',
              border: `1px solid ${copied ? 'rgba(16,185,129,0.3)' : 'rgba(255,255,255,0.1)'}`,
              color: copied ? '#34d399' : 'rgba(255,255,255,0.5)',
            }}
          >
            {copied ? (
              <>
                <svg className="w-3.5 h-3.5" viewBox="0 0 20 20" fill="currentColor">
                  <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
                </svg>
                {t.copied}
              </>
            ) : (
              <>
                <svg className="w-3.5 h-3.5" viewBox="0 0 20 20" fill="currentColor">
                  <path d="M8 3a1 1 0 011-1h2a1 1 0 110 2H9a1 1 0 01-1-1z" />
                  <path d="M6 3a2 2 0 00-2 2v11a2 2 0 002 2h8a2 2 0 002-2V5a2 2 0 00-2-2 3 3 0 01-3 3H9a3 3 0 01-3-3z" />
                </svg>
                {t.copyCode}
              </>
            )}
          </button>
        </div>
        <p className="mt-3 text-xs" style={{ color: 'rgba(255,255,255,0.25)' }}>{t.shareCode}</p>
      </div>

      {/* Players list */}
      <div className="w-full">
        <div className="flex items-center justify-between mb-3">
          <p className="text-xs font-semibold tracking-wider uppercase" style={{ color: 'rgba(255,255,255,0.35)' }}>
            {t.players}
          </p>
          <span className="text-xs font-mono" style={{ color: 'rgba(255,255,255,0.3)' }}>
            {players.length} / {MAX_PLAYERS}
          </span>
        </div>

        <div className="space-y-2.5">
          {players.map((p, i) => (
            <div
              key={p.id}
              className="flex items-center justify-between px-4 py-3 rounded-xl animate-fade-up"
              style={{
                backgroundColor: '#131320',
                border: '1px solid rgba(255,255,255,0.06)',
                animationDelay: `${i * 80}ms`,
              }}
            >
              <div className="flex items-center gap-3">
                <div className="relative">
                  <PlayerAvatar name={p.name} colorIdx={i} />
                  <span
                    className="absolute -bottom-0.5 -right-0.5 w-2.5 h-2.5 rounded-full animate-pulse-dot"
                    style={{
                      backgroundColor: PLAYER_COLORS[i % PLAYER_COLORS.length].dot,
                      border: '2px solid #131320',
                    }}
                  />
                </div>
                <span className="font-semibold text-sm text-white">{p.name}</span>
              </div>
              {p.is_host && (
                <span
                  className="text-xs font-semibold px-2.5 py-1 rounded-full"
                  style={{
                    backgroundColor: 'rgba(99,102,241,0.15)',
                    border: '1px solid rgba(99,102,241,0.3)',
                    color: '#818cf8',
                  }}
                >
                  {t.host}
                </span>
              )}
            </div>
          ))}

          {/* Empty slots */}
          {Array.from({ length: Math.max(0, MIN_PLAYERS - players.length) }).map((_, idx) => (
            <div
              key={`empty-${idx}`}
              className="flex items-center gap-3 px-4 py-3 rounded-xl"
              style={{
                backgroundColor: 'rgba(255,255,255,0.02)',
                border: '1px dashed rgba(255,255,255,0.07)',
              }}
            >
              <div
                className="w-9 h-9 rounded-xl flex items-center justify-center"
                style={{ backgroundColor: 'rgba(255,255,255,0.04)', border: '1px dashed rgba(255,255,255,0.1)' }}
              >
                <span style={{ color: 'rgba(255,255,255,0.15)', fontSize: '1rem' }}>+</span>
              </div>
              <span className="text-sm" style={{ color: 'rgba(255,255,255,0.2)' }}>Waiting…</span>
            </div>
          ))}

          {/* Additional empty slots up to MAX */}
          {Array.from({ length: Math.max(0, MAX_PLAYERS - Math.max(players.length, MIN_PLAYERS)) }).map((_, idx) => (
            <div
              key={`slot-${idx}`}
              className="flex items-center gap-3 px-4 py-3 rounded-xl"
              style={{
                backgroundColor: 'rgba(255,255,255,0.01)',
                border: '1px dashed rgba(255,255,255,0.04)',
              }}
            >
              <div
                className="w-9 h-9 rounded-xl flex items-center justify-center"
                style={{ backgroundColor: 'rgba(255,255,255,0.02)' }}
              >
                <span style={{ color: 'rgba(255,255,255,0.1)', fontSize: '1rem' }}>+</span>
              </div>
              <span className="text-sm" style={{ color: 'rgba(255,255,255,0.12)' }}>Optional slot</span>
            </div>
          ))}
        </div>
      </div>

      {/* Start / waiting */}
      {isHost ? (
        <button
          onClick={onStartGame}
          disabled={!canStart}
          className="w-full py-4 rounded-xl font-bold text-lg transition-all duration-200 cursor-pointer"
          style={
            canStart
              ? {
                  background: 'linear-gradient(135deg, #6366f1 0%, #4f46e5 100%)',
                  color: '#fff',
                  boxShadow: '0 6px 28px rgba(99,102,241,0.45)',
                  border: '1px solid rgba(99,102,241,0.5)',
                }
              : {
                  backgroundColor: 'rgba(255,255,255,0.04)',
                  color: 'rgba(255,255,255,0.2)',
                  border: '1px solid rgba(255,255,255,0.06)',
                  cursor: 'not-allowed',
                }
          }
          onMouseEnter={e => {
            if (canStart) {
              e.currentTarget.style.boxShadow = '0 8px 36px rgba(99,102,241,0.6)'
              e.currentTarget.style.transform = 'translateY(-1px)'
            }
          }}
          onMouseLeave={e => {
            if (canStart) {
              e.currentTarget.style.boxShadow = '0 6px 28px rgba(99,102,241,0.45)'
              e.currentTarget.style.transform = 'translateY(0)'
            }
          }}
        >
          {players.length < MIN_PLAYERS
            ? `${t.waitingPlayers} (${players.length}/${MIN_PLAYERS})`
            : t.startGame}
        </button>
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
            <p className="text-sm" style={{ color: 'rgba(255,255,255,0.4)' }}>{t.waitingHost}</p>
          </div>
        </div>
      )}

      {/* Leave Room button */}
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
