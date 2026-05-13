'use client'

import { useRouter } from 'next/navigation'
import { useLanguage } from '@/contexts/LanguageContext'

export default function SettingsPage() {
  const router = useRouter()
  const { t, lang, setLang, availableLangs } = useLanguage()

  return (
    <div
      className="min-h-screen flex flex-col p-6"
      style={{ backgroundColor: '#0c0c14' }}
    >
      <div className="flex-1 flex flex-col items-center justify-center">
        <div className="w-full max-w-sm animate-fade-up">
          {/* Header */}
          <div className="text-center mb-10">
            <div className="flex justify-center mb-5">
              <div
                className="w-12 h-12 rounded-xl flex items-center justify-center"
                style={{
                  backgroundColor: 'rgba(99,102,241,0.12)',
                  border: '1px solid rgba(99,102,241,0.25)',
                }}
              >
                <svg className="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="#818cf8" strokeWidth="2">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z" />
                  <path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                </svg>
              </div>
            </div>
            <h1
              className="text-3xl font-black mb-2"
              style={{
                color: '#ededf5',
                letterSpacing: '-0.03em',
              }}
            >
              {t.settingsTitle}
            </h1>
            <p style={{ color: 'rgba(255,255,255,0.35)', fontSize: '0.9rem' }}>
              {t.settingsSubtitle}
            </p>
          </div>

          {/* Language card */}
          <div
            className="rounded-2xl p-5 mb-6"
            style={{
              backgroundColor: '#131320',
              border: '1px solid rgba(255,255,255,0.07)',
              boxShadow: '0 8px 32px rgba(0,0,0,0.4)',
            }}
          >
            <p
              id="lang-group-label"
              className="block text-xs font-semibold tracking-wider uppercase mb-4"
              style={{ color: 'rgba(255,255,255,0.35)' }}
            >
              {t.selectLanguage}
            </p>
            <div role="group" aria-labelledby="lang-group-label" className="space-y-2">
              {availableLangs.map(({ value, label }) => (
                <button
                  key={value}
                  onClick={() => setLang(value)}
                  aria-pressed={lang === value}
                  className="w-full py-3 px-4 rounded-xl text-left transition-all duration-150 cursor-pointer flex items-center justify-between"
                  style={
                    lang === value
                      ? {
                          background: 'linear-gradient(135deg, rgba(99,102,241,0.25) 0%, rgba(139,92,246,0.15) 100%)',
                          border: '1px solid rgba(99,102,241,0.4)',
                          color: '#a5b4fc',
                        }
                      : {
                          backgroundColor: 'rgba(255,255,255,0.04)',
                          border: '1px solid rgba(255,255,255,0.07)',
                          color: 'rgba(255,255,255,0.55)',
                        }
                  }
                  dir={value === 'ar' ? 'rtl' : 'ltr'}
                  onMouseEnter={e => {
                    if (lang !== value) {
                      e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.07)'
                      e.currentTarget.style.color = 'rgba(255,255,255,0.8)'
                    }
                  }}
                  onMouseLeave={e => {
                    if (lang !== value) {
                      e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.04)'
                      e.currentTarget.style.color = 'rgba(255,255,255,0.55)'
                    }
                  }}
                >
                  <span className="font-medium">{label}</span>
                  {lang === value && (
                    <svg className="w-4 h-4 shrink-0" viewBox="0 0 20 20" fill="#818cf8">
                      <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
                    </svg>
                  )}
                </button>
              ))}
            </div>
          </div>

          {/* Back button */}
          <button
            onClick={() => router.push('/')}
            className="w-full py-3.5 rounded-xl font-medium text-sm transition-all duration-150 cursor-pointer flex items-center justify-center gap-2"
            style={{
              backgroundColor: 'rgba(255,255,255,0.05)',
              border: '1px solid rgba(255,255,255,0.08)',
              color: 'rgba(255,255,255,0.5)',
            }}
            onMouseEnter={e => {
              e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.09)'
              e.currentTarget.style.color = 'rgba(255,255,255,0.8)'
            }}
            onMouseLeave={e => {
              e.currentTarget.style.backgroundColor = 'rgba(255,255,255,0.05)'
              e.currentTarget.style.color = 'rgba(255,255,255,0.5)'
            }}
          >
            <svg className="w-4 h-4" viewBox="0 0 20 20" fill="currentColor">
              <path fillRule="evenodd" d="M9.707 16.707a1 1 0 01-1.414 0l-6-6a1 1 0 010-1.414l6-6a1 1 0 011.414 1.414L5.414 9H17a1 1 0 110 2H5.414l4.293 4.293a1 1 0 010 1.414z" clipRule="evenodd" />
            </svg>
            {t.goHome}
          </button>
        </div>
      </div>
    </div>
  )
}
