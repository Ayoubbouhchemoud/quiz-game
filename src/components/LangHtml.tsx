'use client'

import { useLanguage } from '@/contexts/LanguageContext'

interface LangHtmlProps {
  children: React.ReactNode
  inter: { variable: string }
}

export default function LangHtml({ children, inter }: LangHtmlProps) {
  const { t } = useLanguage()
  return (
    <html lang={t.lang} dir={t.dir} className={`${inter.variable} h-full antialiased`} suppressHydrationWarning>
      <body
        className="min-h-full font-sans text-zinc-100"
        style={{ backgroundColor: '#0c0c14' }}
      >
        {children}
      </body>
    </html>
  )
}
