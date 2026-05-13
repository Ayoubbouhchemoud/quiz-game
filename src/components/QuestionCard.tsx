'use client'

import { Question, Player, Answer } from '@/types'
import { useLanguage } from '@/contexts/LanguageContext'
import { getQuestions } from '@/lib/i18n'

interface QuestionCardProps {
  question: Question
  players: Player[]
  answers: Answer[]
  currentPlayerId: string
  onAnswer: (index: number) => void
  disabled: boolean
}

const OPTION_STYLES = [
  {
    label: 'A',
    idle:     { bg: 'rgba(99,102,241,0.07)',  border: 'rgba(99,102,241,0.2)',  badge: '#6366f1', text: 'rgba(255,255,255,0.85)' },
    hover:    { bg: 'rgba(99,102,241,0.14)', border: 'rgba(99,102,241,0.45)' },
    selected: { bg: 'rgba(99,102,241,0.22)', border: '#6366f1', shadow: 'rgba(99,102,241,0.25)' },
  },
  {
    label: 'B',
    idle:     { bg: 'rgba(139,92,246,0.07)',  border: 'rgba(139,92,246,0.2)',  badge: '#8b5cf6', text: 'rgba(255,255,255,0.85)' },
    hover:    { bg: 'rgba(139,92,246,0.14)', border: 'rgba(139,92,246,0.45)' },
    selected: { bg: 'rgba(139,92,246,0.22)', border: '#8b5cf6', shadow: 'rgba(139,92,246,0.25)' },
  },
  {
    label: 'C',
    idle:     { bg: 'rgba(245,158,11,0.07)',  border: 'rgba(245,158,11,0.2)',  badge: '#d97706', text: 'rgba(255,255,255,0.85)' },
    hover:    { bg: 'rgba(245,158,11,0.14)', border: 'rgba(245,158,11,0.45)' },
    selected: { bg: 'rgba(245,158,11,0.22)', border: '#f59e0b', shadow: 'rgba(245,158,11,0.25)' },
  },
  {
    label: 'D',
    idle:     { bg: 'rgba(244,63,94,0.07)',  border: 'rgba(244,63,94,0.2)',  badge: '#e11d48', text: 'rgba(255,255,255,0.85)' },
    hover:    { bg: 'rgba(244,63,94,0.14)', border: 'rgba(244,63,94,0.45)' },
    selected: { bg: 'rgba(244,63,94,0.22)', border: '#f43f5e', shadow: 'rgba(244,63,94,0.25)' },
  },
]

export default function QuestionCard({
  question,
  players,
  answers,
  currentPlayerId,
  onAnswer,
  disabled,
}: QuestionCardProps) {
  const { lang } = useLanguage()
  const myAnswer = answers.find(a => a.player_id === currentPlayerId && a.question_id === question.id)
  const totalAnswered = answers.filter(a => a.question_id === question.id).length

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
      {/* Category + answer progress */}
      <div className="flex items-center justify-between">
        <span
          className="text-xs font-semibold tracking-wider uppercase px-3 py-1.5 rounded-full"
          style={{
            backgroundColor: 'rgba(99,102,241,0.12)',
            border: '1px solid rgba(99,102,241,0.2)',
            color: '#818cf8',
          }}
        >
          {displayCategory}
        </span>
        <div className="flex items-center gap-1.5">
          {players.map((p) => {
            const answered = answers.some(a => a.player_id === p.id && a.question_id === question.id)
            return (
              <div
                key={p.id}
                className="w-2 h-2 rounded-full transition-all duration-300"
                style={{
                  backgroundColor: answered ? '#10b981' : 'rgba(255,255,255,0.15)',
                  boxShadow: answered ? '0 0 6px rgba(16,185,129,0.5)' : 'none',
                }}
                title={p.name}
              />
            )
          })}
          <span className="text-xs ml-1" style={{ color: 'rgba(255,255,255,0.3)' }}>
            {totalAnswered}/{players.length}
          </span>
        </div>
      </div>

      {/* Question text */}
      <div
        className="rounded-2xl p-6"
        style={{
          backgroundColor: '#131320',
          border: '1px solid rgba(255,255,255,0.07)',
          boxShadow: '0 4px 20px rgba(0,0,0,0.3)',
        }}
      >
        <h2 className="text-xl md:text-2xl font-bold text-white leading-snug">
          {displayText}
        </h2>
      </div>

      {/* Options grid */}
      <div className="grid grid-cols-1 gap-3">
        {displayOptions.map((option, i) => {
          const style = OPTION_STYLES[i] ?? OPTION_STYLES[0]
          const isSelected = myAnswer?.selected_index === i
          const isDisabledBtn = disabled || !!myAnswer

          return (
            <OptionButton
              key={i}
              label={style.label}
              text={option}
              optStyle={style}
              isSelected={isSelected}
              isDisabled={isDisabledBtn}
              onClick={() => onAnswer(i)}
            />
          )
        })}
      </div>

      {/* Answered state indicator */}
      {myAnswer && !disabled && (
        <p className="text-center text-sm animate-fade-in" style={{ color: 'rgba(255,255,255,0.35)' }}>
          Answer locked in — waiting for others…
        </p>
      )}
    </div>
  )
}

function OptionButton({
  label,
  text,
  optStyle,
  isSelected,
  isDisabled,
  onClick,
}: {
  label: string
  text: string
  optStyle: typeof OPTION_STYLES[0]
  isSelected: boolean
  isDisabled: boolean
  onClick: () => void
}) {
  const baseStyle: React.CSSProperties = isSelected
    ? {
        backgroundColor: optStyle.selected.bg,
        border: `1px solid ${optStyle.selected.border}`,
        boxShadow: `0 0 20px ${optStyle.selected.shadow}, 0 4px 16px rgba(0,0,0,0.3)`,
        transform: 'scale(1.01)',
      }
    : isDisabled
    ? {
        backgroundColor: 'rgba(255,255,255,0.02)',
        border: '1px solid rgba(255,255,255,0.05)',
        opacity: 0.45,
        cursor: 'not-allowed',
      }
    : {
        backgroundColor: optStyle.idle.bg,
        border: `1px solid ${optStyle.idle.border}`,
        cursor: 'pointer',
      }

  return (
    <button
      onClick={onClick}
      disabled={isDisabled}
      aria-pressed={isSelected}
      className="w-full text-left rounded-xl transition-all duration-150 group"
      style={baseStyle}
      onMouseEnter={e => {
        if (!isDisabled && !isSelected) {
          e.currentTarget.style.backgroundColor = optStyle.hover.bg
          e.currentTarget.style.borderColor = optStyle.hover.border
          e.currentTarget.style.transform = 'translateY(-1px)'
        }
      }}
      onMouseLeave={e => {
        if (!isDisabled && !isSelected) {
          e.currentTarget.style.backgroundColor = optStyle.idle.bg
          e.currentTarget.style.borderColor = optStyle.idle.border
          e.currentTarget.style.transform = 'translateY(0)'
        }
      }}
    >
      <div className="flex items-center gap-4 px-5 py-4">
        <span
          className="w-9 h-9 rounded-xl flex items-center justify-center text-sm font-black shrink-0"
          style={{
            backgroundColor: isSelected ? optStyle.selected.border : optStyle.idle.badge + '33',
            color: isSelected ? '#fff' : optStyle.idle.badge,
            border: `1px solid ${isSelected ? optStyle.selected.border : optStyle.idle.badge + '44'}`,
          }}
        >
          {label}
        </span>
        <span
          className="font-medium leading-snug"
          style={{ color: isDisabled && !isSelected ? 'rgba(255,255,255,0.3)' : 'rgba(255,255,255,0.9)' }}
        >
          {text}
        </span>
      </div>
    </button>
  )
}
