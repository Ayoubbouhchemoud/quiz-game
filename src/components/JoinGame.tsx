'use client'

import { useState } from 'react'
import { useLanguage } from '@/contexts/LanguageContext'

interface JoinGameProps {
  onJoinGame: (code: string, name: string) => Promise<string | null>
}

export default function JoinGame({ onJoinGame }: JoinGameProps) {
  const [code, setCode] = useState('')
  const [name, setName] = useState('')
  const [loading, setLoading] = useState(false)
  const { t } = useLanguage()

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!code.trim() || !name.trim()) return
    setLoading(true)
    await onJoinGame(code.trim().toUpperCase(), name.trim())
    setLoading(false)
  }

  const canSubmit = code.trim().length === 6 && name.trim().length > 0 && !loading

  const inputStyle = {
    backgroundColor: '#0e0e1c',
    border: '1px solid rgba(255,255,255,0.09)',
    outline: 'none',
    fontSize: '0.95rem',
  }
  const focusStyle = {
    borderColor: 'rgba(16,185,129,0.6)',
    boxShadow: '0 0 0 3px rgba(16,185,129,0.1)',
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      {/* Room code input */}
      <div>
        <label
          htmlFor="join-code"
          className="block text-xs font-semibold mb-2 tracking-wider uppercase"
          style={{ color: 'rgba(255,255,255,0.4)' }}
        >
          {t.roomCode}
        </label>
        <input
          id="join-code"
          type="text"
          placeholder="XXXXXX"
          value={code}
          onChange={e => setCode(e.target.value.toUpperCase())}
          maxLength={6}
          required
          autoComplete="off"
          className="w-full px-4 py-3.5 rounded-xl text-white text-center tracking-[0.35em] font-bold uppercase transition-all duration-200"
          style={{ ...inputStyle, fontSize: '1.25rem' }}
          onFocus={e => {
            e.target.style.borderColor = focusStyle.borderColor
            e.target.style.boxShadow = focusStyle.boxShadow
          }}
          onBlur={e => {
            e.target.style.borderColor = 'rgba(255,255,255,0.09)'
            e.target.style.boxShadow = 'none'
          }}
        />
      </div>

      {/* Name input */}
      <div>
        <label
          htmlFor="join-name"
          className="block text-xs font-semibold mb-2 tracking-wider uppercase"
          style={{ color: 'rgba(255,255,255,0.4)' }}
        >
          {t.yourName}
        </label>
        <input
          id="join-name"
          type="text"
          placeholder="e.g. Jordan"
          value={name}
          onChange={e => setName(e.target.value)}
          maxLength={20}
          required
          autoComplete="off"
          className="w-full px-4 py-3.5 rounded-xl text-white placeholder-zinc-600 transition-all duration-200"
          style={inputStyle}
          onFocus={e => {
            e.target.style.borderColor = focusStyle.borderColor
            e.target.style.boxShadow = focusStyle.boxShadow
          }}
          onBlur={e => {
            e.target.style.borderColor = 'rgba(255,255,255,0.09)'
            e.target.style.boxShadow = 'none'
          }}
        />
      </div>

      <button
        type="submit"
        disabled={!canSubmit}
        className="w-full py-3.5 rounded-xl font-bold text-white transition-all duration-200 cursor-pointer"
        style={
          canSubmit
            ? {
                background: 'linear-gradient(135deg, #10b981 0%, #059669 100%)',
                boxShadow: '0 4px 20px rgba(16,185,129,0.35)',
                border: '1px solid rgba(16,185,129,0.4)',
              }
            : {
                background: 'rgba(255,255,255,0.05)',
                border: '1px solid rgba(255,255,255,0.06)',
                color: 'rgba(255,255,255,0.25)',
                cursor: 'not-allowed',
              }
        }
        onMouseEnter={e => {
          if (canSubmit) {
            e.currentTarget.style.boxShadow = '0 6px 28px rgba(16,185,129,0.5)'
            e.currentTarget.style.transform = 'translateY(-1px)'
          }
        }}
        onMouseLeave={e => {
          if (canSubmit) {
            e.currentTarget.style.boxShadow = '0 4px 20px rgba(16,185,129,0.35)'
            e.currentTarget.style.transform = 'translateY(0)'
          }
        }}
      >
        {loading ? (
          <span className="flex items-center justify-center gap-2">
            <svg aria-hidden="true" className="animate-spin w-4 h-4" viewBox="0 0 24 24" fill="none">
              <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="3" />
              <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z" />
            </svg>
            {t.joining}
          </span>
        ) : (
          t.joinGame
        )}
      </button>
    </form>
  )
}
