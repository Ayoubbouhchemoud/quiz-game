import { Player, Answer, PlayerWithAnswer } from '@/types'

const CODE_CHARS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'

export function generateRoomCode(): string {
  let code = ''
  for (let i = 0; i < 6; i++) {
    code += CODE_CHARS[Math.floor(Math.random() * CODE_CHARS.length)]
  }
  return code
}

export function calculateScore(correct: boolean, timeTakenMs: number, maxTimeMs: number): number {
  if (!correct) return 0
  const timeBonus = Math.round((1 - timeTakenMs / maxTimeMs) * 5)
  return 10 + Math.max(0, timeBonus)
}

export function getRankedPlayers(players: Player[], answers: Answer[], currentQuestionId: string): PlayerWithAnswer[] {
  const currentAnswers = answers.filter(a => a.question_id === currentQuestionId)
  return players.map(p => ({
    ...p,
    answer: currentAnswers.find(a => a.player_id === p.id),
  })).sort((a, b) => b.score - a.score)
}

export function getFinalRankings(players: Player[]) {
  const sorted = [...players].sort((a, b) => b.score - a.score)
  const total = sorted.length

  if (total <= 2) {
    return { podium: sorted, remaining: [] }
  }

  return {
    podium: sorted.slice(0, 3),
    remaining: sorted.slice(3),
  }
}

export function areAllPlayersAnswered(playerCount: number, answerCount: number): boolean {
  return answerCount >= playerCount
}
