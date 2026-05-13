'use client'

import { Question, Player, Answer } from '@/types'
import { useLanguage } from '@/contexts/LanguageContext'
import { getQuestions } from '@/lib/i18n'

interface AnswerRevealProps {
  question: Question
  players: Player[]
  answers: Answer[]
  currentPlayerId: string
  onContinue: () => void
  isHost: boolean
  countdown: number
}

const PLAYER_COLORS = [
  { bg: 'rgba(99,102,241,0.15)',  border: 'rgba(99,102,241,0.3)',  avatar: 'rgba(99,102,241,0.25)',  text: '#818cf8' },
  { bg: 'rgba(139,92,246,0.15)', border: 'rgba(139,92,246,0.3)', avatar: 'rgba(139,92,246,0.25)', text: '#a78bfa' },
  { bg: 'rgba(16,185,129,0.15)', border: 'rgba(16,185,129,0.3)', avatar: 'rgba(16,185,129,0.25)', text: '#34d399' },
  { bg: 'rgba(245,158,11,0.15)', border: 'rgba(245,158,11,0.3)', avatar: 'rgba(245,158,11,0.25)', text: '#fbbf24' },
]

export default function AnswerReveal({
  question,
  players,
  answers,
  currentPlayerId,
  onContinue,
  isHost,
  countdown,
}: AnswerRevealProps) {
  const { t, lang } = useLanguage()

  // Look up translated question for the player's language
  const localQuestions = getQuestions(lang)
  const translated = question.question_index >= 0 && question.question_index < localQuestions.length
    ? localQuestions[question.question_index]
    : null

  const displayText = translated?.text ?? question.text
  const displayOptions = translated?.options ?? question.options
  const displayCategory = translated?.category ?? question.category

  return (
    <div className="flex flex-col gap-6 w-full max-w-2xl mx-auto">
      {/* Question recap */}
      <div className="text-center">
        <span
          className="inline-block text-xs font-semibold tracking-wider uppercase px-3 py-1.5 rounded-full mb-3"
          style={{
            backgroundColor: 'rgba(99,102,241,0.12)',
            border: '1px solid rgba(99,102,241,0.2)',
            color: '#818cf8',
          }}
        >
          {displayCategory}
        </span>
        <h2 className="text-lg md:text-xl font-bold text-white leading-snug max-w-xl mx-auto">
          {displayText}
        </h2>
      </div>

      {/* Correct answer reveal */}
      <div
        className="rounded-2xl p-5 animate-scale-in"
        style={{
          backgroundColor: 'rgba(16,185,129,0.08)',
          border: '1px solid rgba(16,185,129,0.25)',
          boxShadow: '0 0 24px rgba(16,185,129,0.1)',
        }}
      >
        <div className="flex items-center gap-3 mb-2">
          <div
            className="w-8 h-8 rounded-xl flex items-center justify-center shrink-0"
            style={{ backgroundColor: 'rgba(16,185,129,0.2)', border: '1px solid rgba(16,185,129,0.3)' }}
          >
            <svg className="w-4 h-4" viewBox="0 0 20 20" fill="#10b981">
              <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
            </svg>
          </div>
          <span className="text-xs font-semibold tracking-wider uppercase" style={{ color: '#10b981' }}>
            {t.correctAnswer}
          </span>
        </div>
        <p className="text-white font-semibold text-lg ml-11">
          <span
            className="inline-flex items-center justify-center w-7 h-7 rounded-lg text-sm font-black mr-2"
            style={{ backgroundColor: 'rgba(16,185,129,0.25)', color: '#34d399' }}
          >
            {String.fromCharCode(65 + question.correct_index)}
          </span>
          {displayOptions[question.correct_index]}
        </p>
      </div>

      {/* Player results */}
      <div>
        <p className="text-xs font-semibold tracking-wider uppercase mb-3" style={{ color: 'rgba(255,255,255,0.3)' }}>
          {t.results}
        </p>
        <div className="space-y-2.5">
          {players.map((p, playerIdx) => {
            const answer = answers.find(a => a.player_id === p.id && a.question_id === question.id)
            const isCorrect = answer?.selected_index === question.correct_index
            const timedOut = !answer
            const isMe = p.id === currentPlayerId
            const pc = PLAYER_COLORS[playerIdx % PLAYER_COLORS.length]

            return (
              <div
                key={p.id}
                className="flex items-center justify-between px-4 py-3 rounded-xl animate-fade-up"
                style={{
                  backgroundColor: isMe ? pc.bg : 'rgba(255,255,255,0.03)',
                  border: `1px solid ${isMe ? pc.border : 'rgba(255,255,255,0.06)'}`,
                  animationDelay: `${playerIdx * 80}ms`,
                }}
              >
                <div className="flex items-center gap-3">
                  {/* Correct/wrong icon */}
                  <div
                    className="w-7 h-7 rounded-lg flex items-center justify-center shrink-0"
                    style={{
                      backgroundColor: timedOut
                        ? 'rgba(255,255,255,0.06)'
                        : isCorrect
                        ? 'rgba(16,185,129,0.2)'
                        : 'rgba(244,63,94,0.2)',
                    }}
                  >
                    {timedOut ? (
                      <span style={{ color: 'rgba(255,255,255,0.3)', fontSize: '0.7rem', fontWeight: 700 }}>—</span>
                    ) : isCorrect ? (
                      <svg className="w-3.5 h-3.5" viewBox="0 0 20 20" fill="#10b981">
                        <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
                      </svg>
                    ) : (
                      <svg className="w-3.5 h-3.5" viewBox="0 0 20 20" fill="#f43f5e">
                        <path fillRule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clipRule="evenodd" />
                      </svg>
                    )}
                  </div>

                  {/* Avatar initial */}
                  <div
                    className="w-7 h-7 rounded-lg flex items-center justify-center text-xs font-bold"
                    style={{
                      backgroundColor: pc.avatar,
                      color: pc.text,
                    }}
                  >
                    {p.name.charAt(0).toUpperCase()}
                  </div>

                  <div className="flex items-center gap-2">
                    <span className="font-semibold text-sm text-white">{p.name}</span>
                    {isMe && (
                      <span className="text-xs px-1.5 py-0.5 rounded-md" style={{ backgroundColor: 'rgba(255,255,255,0.08)', color: 'rgba(255,255,255,0.4)' }}>
                        {t.you}
                      </span>
                    )}
                  </div>
                </div>

                <div className="flex items-center gap-3">
                  {timedOut ? (
                    <span className="text-xs" style={{ color: 'rgba(255,255,255,0.3)' }}>{t.timeOut}</span>
                  ) : (
                    <span
                      className="text-xs font-semibold px-2 py-0.5 rounded-md"
                      style={{
                        backgroundColor: isCorrect ? 'rgba(16,185,129,0.15)' : 'rgba(244,63,94,0.12)',
                        color: isCorrect ? '#34d399' : '#fb7185',
                      }}
                    >
                      {String.fromCharCode(65 + answer!.selected_index)}
                    </span>
                  )}
                  <span
                    className="font-bold text-sm font-mono tabular-nums"
                    style={{ color: 'rgba(255,255,255,0.9)' }}
                  >
                    {p.score} <span style={{ color: 'rgba(255,255,255,0.3)', fontWeight: 400, fontSize: '0.7rem' }}>{t.pts}</span>
                  </span>
                </div>
              </div>
            )
          })}
        </div>
      </div>

      {/* Continue / countdown */}
      {isHost ? (
        <button
          onClick={onContinue}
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
          {countdown > 0 ? `${t.continue} (${countdown})` : t.continue}
        </button>
      ) : (
        <div className="text-center">
          <div className="flex items-center justify-center gap-2">
            <span className="flex gap-1">
              {[0, 1, 2].map(i => (
                <span
                  key={i}
                  className="block w-1.5 h-1.5 rounded-full animate-pulse-dot"
                  style={{ backgroundColor: 'rgba(255,255,255,0.25)', animationDelay: `${i * 200}ms` }}
                />
              ))}
            </span>
            <p className="text-sm" style={{ color: 'rgba(255,255,255,0.35)' }}>
              {t.nextRound.replace('{n}', String(countdown))}
            </p>
          </div>
        </div>
      )}
    </div>
  )
}
