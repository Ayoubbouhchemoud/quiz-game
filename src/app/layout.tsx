import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'
import { LanguageProvider } from '@/contexts/LanguageContext'
import LangHtml from '@/components/LangHtml'

const inter = Inter({
  variable: '--font-inter',
  subsets: ['latin'],
})

export const metadata: Metadata = {
  title: 'Quiz Game — Multiplayer Trivia',
  description: 'A real-time multiplayer quiz game for 2-4 players',
}

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
  return (
    <LanguageProvider>
      <LangHtml inter={inter}>{children}</LangHtml>
    </LanguageProvider>
  )
}
