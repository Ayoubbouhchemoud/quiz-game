'use client'

interface TimerProps {
  fraction: number
  remaining: number
}

export default function Timer({ fraction, remaining }: TimerProps) {
  const radius = 32
  const circumference = 2 * Math.PI * radius // ≈ 201.06
  const offset = circumference * (1 - fraction)

  const isUrgent = fraction <= 0.25
  const isWarning = fraction <= 0.5 && fraction > 0.25

  const ringColor = isUrgent ? '#f43f5e' : isWarning ? '#f59e0b' : '#10b981'
  const textColor = isUrgent ? '#fda4af' : isWarning ? '#fcd34d' : '#6ee7b7'
  const glowColor = isUrgent
    ? 'rgba(244,63,94,0.3)'
    : isWarning
    ? 'rgba(245,158,11,0.25)'
    : 'rgba(16,185,129,0.25)'

  return (
    <div className="flex flex-col items-center gap-0">
      <div
        role="timer"
        aria-label={`${remaining} seconds remaining`}
        className={isUrgent ? 'animate-timer-urgent' : ''}
        style={{ filter: `drop-shadow(0 0 8px ${glowColor})` }}
      >
        <svg width="88" height="88" viewBox="0 0 88 88" aria-hidden="true">
          {/* Track */}
          <circle
            cx="44" cy="44" r={radius}
            fill="none"
            stroke="rgba(255,255,255,0.06)"
            strokeWidth="6"
          />
          {/* Progress */}
          <circle
            cx="44" cy="44" r={radius}
            fill="none"
            stroke={ringColor}
            strokeWidth="6"
            strokeLinecap="round"
            strokeDasharray={circumference}
            strokeDashoffset={offset}
            transform="rotate(-90 44 44)"
            style={{ transition: 'stroke-dashoffset 0.25s linear, stroke 0.4s ease' }}
          />
          {/* Center number */}
          <text
            x="44" y="50"
            textAnchor="middle"
            fill={textColor}
            fontSize="22"
            fontWeight="800"
            fontFamily="inherit"
            style={{ transition: 'fill 0.4s ease' }}
          >
            {remaining}
          </text>
        </svg>
      </div>
    </div>
  )
}
