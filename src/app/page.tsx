'use client'

import { useRouter } from 'next/navigation'
import { useState, useEffect } from 'react'
import CreateGame from '@/components/CreateGame'
import JoinGame from '@/components/JoinGame'
import AdBanner from '@/components/AdBanner'
import { useGame } from '@/hooks/useGame'
import { useLanguage } from '@/contexts/LanguageContext'

/* ─────────── Splash Screen ─────────── */

function SplashScreen({ exiting }: { exiting: boolean }) {
  return (
    <div
      className={`fixed inset-0 z-50 flex items-center justify-center overflow-hidden ${exiting ? 'animate-splash-exit' : ''}`}
      style={{ backgroundColor: '#0c0c14' }}
    >
      {/* Floating background question marks */}
      <span
        className="pointer-events-none absolute select-none animate-float-a pre-animate animate-fade-in delay-500"
        style={{
          top: '12%', left: '8%',
          fontSize: '9rem', fontWeight: 700,
          color: 'rgba(99,102,241,0.12)',
          letterSpacing: '-0.05em',
          lineHeight: 1,
        }}
      >
        ?
      </span>
      <span
        className="pointer-events-none absolute select-none animate-float-b pre-animate animate-fade-in delay-700"
        style={{
          bottom: '18%', right: '6%',
          fontSize: '7rem', fontWeight: 700,
          color: 'rgba(139,92,246,0.10)',
          letterSpacing: '-0.05em',
          lineHeight: 1,
        }}
      >
        ?
      </span>
      <span
        className="pointer-events-none absolute select-none animate-float-c pre-animate animate-fade-in delay-600"
        style={{
          top: '20%', right: '14%',
          fontSize: '5rem', fontWeight: 700,
          color: 'rgba(99,102,241,0.08)',
          letterSpacing: '-0.05em',
          lineHeight: 1,
        }}
      >
        ?
      </span>
      <span
        className="pointer-events-none absolute select-none animate-float-a delay-300"
        style={{
          bottom: '22%', left: '12%',
          fontSize: '4rem', fontWeight: 700,
          color: 'rgba(139,92,246,0.07)',
          letterSpacing: '-0.05em',
          lineHeight: 1,
        }}
      >
        ?
      </span>

      {/* Logo + tagline */}
      <div className="flex flex-col items-center gap-5 text-center">
        {/* Icon badge */}
        <div
          className="animate-logo-enter pre-animate w-20 h-20 rounded-2xl flex items-center justify-center"
          style={{
            background: 'linear-gradient(135deg, rgba(99,102,241,0.25) 0%, rgba(139,92,246,0.25) 100%)',
            border: '1px solid rgba(99,102,241,0.35)',
            boxShadow: '0 0 40px rgba(99,102,241,0.2), inset 0 1px 0 rgba(255,255,255,0.08)',
          }}
        >
          <span style={{ fontSize: '2.4rem', lineHeight: 1, fontWeight: 700, color: '#818cf8' }}>?</span>
        </div>

        {/* Title */}
        <div className="animate-logo-enter pre-animate delay-100">
          <h1
            style={{
              fontSize: '3.5rem',
              fontWeight: 800,
              letterSpacing: '-0.04em',
              lineHeight: 1,
              background: 'linear-gradient(135deg, #e0e0f8 0%, #a5b4fc 50%, #818cf8 100%)',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              backgroundClip: 'text',
            }}
          >
            Quiz
          </h1>
        </div>

        {/* Subtitle */}
        <p
          className="animate-fade-up pre-animate delay-300"
          style={{ color: 'rgba(255,255,255,0.35)', fontSize: '0.95rem', letterSpacing: '0.01em' }}
        >
          Hard trivia · 7 rounds · 2–4 players
        </p>

        {/* Loading dots */}
        <div className="animate-fade-in pre-animate delay-700 flex items-center gap-1.5 mt-2">
          {[0, 1, 2].map(i => (
            <span
              key={i}
              className="block w-1.5 h-1.5 rounded-full animate-pulse-dot"
              style={{
                backgroundColor: 'rgba(99,102,241,0.6)',
                animationDelay: `${i * 200}ms`,
              }}
            />
          ))}
        </div>
      </div>
    </div>
  )
}

/* ─────────── Home Screen ─────────── */

export default function Home() {
  const router = useRouter()
  const { t } = useLanguage()
  const { createGame, joinGame, error } = useGame()
  const [mode, setMode] = useState<'create' | 'join'>('create')
  const [splashDone, setSplashDone] = useState(false)
  const [splashExiting, setSplashExiting] = useState(false)

  useEffect(() => {
    const exitTimer = setTimeout(() => {
      setSplashExiting(true)
    }, 2100)
    const doneTimer = setTimeout(() => {
      setSplashDone(true)
    }, 2550)
    return () => {
      clearTimeout(exitTimer)
      clearTimeout(doneTimer)
    }
  }, [])

  const handleCreate = async (name: string): Promise<string | null> => {
    const code = await createGame(name)
    if (code) router.push(`/game?code=${code}`)
    return code
  }

  const handleJoin = async (code: string, name: string): Promise<string | null> => {
    const gameCode = await joinGame(code, name)
    if (gameCode) router.push(`/game?code=${gameCode}`)
    return gameCode
  }

  return (
    <>
      {!splashDone && <SplashScreen exiting={splashExiting} />}

      <div
        className={`min-h-screen flex flex-col items-center justify-center p-6 ${splashDone ? 'animate-fade-in' : 'opacity-0'}`}
        style={{ animationDelay: splashDone ? '0ms' : '0ms' }}
      >
        <div className="w-full max-w-sm">
          {/* Brand header */}
          <div className="text-center mb-10">
            <div className="flex justify-center mb-5">
              <div
                className="w-14 h-14 rounded-2xl flex items-center justify-center"
                style={{
                  background: 'linear-gradient(135deg, rgba(99,102,241,0.2) 0%, rgba(139,92,246,0.2) 100%)',
                  border: '1px solid rgba(99,102,241,0.3)',
                  boxShadow: '0 4px 20px rgba(99,102,241,0.15)',
                }}
              >
                <span style={{ fontSize: '1.75rem', fontWeight: 800, color: '#818cf8', lineHeight: 1 }}>?</span>
              </div>
            </div>
            <h1
              className="mb-2"
              style={{
                fontSize: '2.5rem',
                fontWeight: 800,
                letterSpacing: '-0.035em',
                lineHeight: 1.1,
                background: 'linear-gradient(135deg, #e8e8f8 0%, #a5b4fc 60%, #818cf8 100%)',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                backgroundClip: 'text',
              }}
            >
              {t.homeTitle}
            </h1>
            <p style={{ color: 'rgba(255,255,255,0.4)', fontSize: '0.9rem', letterSpacing: '0.01em' }}>
              {t.homeSubtitle}
            </p>
          </div>

          {/* Card */}
          <div
            className="rounded-2xl p-1"
            style={{
              background: 'linear-gradient(135deg, rgba(99,102,241,0.12) 0%, rgba(139,92,246,0.06) 100%)',
              border: '1px solid rgba(255,255,255,0.07)',
              boxShadow: '0 8px 40px rgba(0,0,0,0.5), inset 0 1px 0 rgba(255,255,255,0.06)',
            }}
          >
            <div
              className="rounded-[14px] p-6"
              style={{ backgroundColor: '#131320' }}
            >
              {/* Tab switcher */}
              <div
                className="flex mb-6 rounded-xl p-1"
                style={{
                  backgroundColor: '#0c0c18',
                  border: '1px solid rgba(255,255,255,0.06)',
                }}
              >
                <button
                  onClick={() => setMode('create')}
                  className="flex-1 py-2.5 rounded-lg text-sm font-semibold transition-all duration-200 cursor-pointer"
                  style={
                    mode === 'create'
                      ? {
                          background: 'linear-gradient(135deg, #6366f1 0%, #4f46e5 100%)',
                          color: '#fff',
                          boxShadow: '0 2px 12px rgba(99,102,241,0.4)',
                        }
                      : { color: 'rgba(255,255,255,0.35)' }
                  }
                >
                  {t.create}
                </button>
                <button
                  onClick={() => setMode('join')}
                  className="flex-1 py-2.5 rounded-lg text-sm font-semibold transition-all duration-200 cursor-pointer"
                  style={
                    mode === 'join'
                      ? {
                          background: 'linear-gradient(135deg, #10b981 0%, #059669 100%)',
                          color: '#fff',
                          boxShadow: '0 2px 12px rgba(16,185,129,0.4)',
                        }
                      : { color: 'rgba(255,255,255,0.35)' }
                  }
                >
                  {t.join}
                </button>
              </div>

              {/* Form */}
              <div className="animate-fade-up" key={mode}>
                {mode === 'create' ? (
                  <CreateGame onCreateGame={handleCreate} />
                ) : (
                  <JoinGame onJoinGame={handleJoin} />
                )}
              </div>
            </div>
          </div>

          {/* Error */}
          {error && (
            <div
              className="mt-4 text-sm text-center px-4 py-3 rounded-xl"
              style={{
                background: 'rgba(244,63,94,0.08)',
                border: '1px solid rgba(244,63,94,0.2)',
                color: '#fb7185',
              }}
            >
              {error}
            </div>
          )}

          {/* Settings link */}
          <div className="mt-6 text-center">
            <button
              onClick={() => router.push('/settings')}
              className="text-sm transition-colors duration-150 cursor-pointer"
              style={{ color: 'rgba(255,255,255,0.25)' }}
              onMouseEnter={e => (e.currentTarget.style.color = 'rgba(255,255,255,0.5)')}
              onMouseLeave={e => (e.currentTarget.style.color = 'rgba(255,255,255,0.25)')}
            >
              {t.settings}
            </button>
          </div>

          {/* Banner ad */}
          <AdBanner />
        </div>
      </div>
    </>
  )
}
