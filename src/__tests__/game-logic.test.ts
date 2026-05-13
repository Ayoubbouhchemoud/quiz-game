import { generateRoomCode, calculateScore, getFinalRankings, areAllPlayersAnswered, getRankedPlayers } from '@/lib/game'
import { Player, Answer } from '@/types'

/* ─── Room Code Generation ─── */

describe('generateRoomCode', () => {
  it('should generate a 6-character string', () => {
    const code = generateRoomCode()
    expect(code).toHaveLength(6)
  })

  it('should only contain valid characters (no I, O, 0, 1)', () => {
    const valid = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    for (let i = 0; i < 100; i++) {
      const code = generateRoomCode()
      for (const ch of code) {
        expect(valid).toContain(ch)
      }
    }
  })

  it('should generate unique codes (99% confidence)', () => {
    const codes = new Set<string>()
    for (let i = 0; i < 1000; i++) {
      codes.add(generateRoomCode())
    }
    expect(codes.size).toBeGreaterThan(990)
  })
})

/* ─── Scoring ─── */

describe('calculateScore', () => {
  it('should return 0 for incorrect answers', () => {
    expect(calculateScore(false, 5000, 20000)).toBe(0)
  })

  it('should return at least 10 for correct answers', () => {
    expect(calculateScore(true, 20000, 20000)).toBe(10)
  })

  it('should give a time bonus for fast correct answers', () => {
    const fastScore = calculateScore(true, 1000, 20000)
    expect(fastScore).toBeGreaterThan(10)
  })

  it('should not exceed 15 for maximum bonus', () => {
    const maxBonus = calculateScore(true, 0, 20000)
    expect(maxBonus).toBe(15)
  })
})

/* ─── Final Rankings ─── */

function makePlayer(id: string, name: string, score: number, isHost = false): Player {
  return { id, game_id: 'g1', name, score, is_host: isHost, joined_at: new Date().toISOString() }
}

describe('getFinalRankings', () => {
  it('should return all players in podium for 2 players', () => {
    const p1 = makePlayer('1', 'Alice', 70)
    const p2 = makePlayer('2', 'Bob', 50)
    const result = getFinalRankings([p1, p2])
    expect(result.podium).toHaveLength(2)
    expect(result.remaining).toHaveLength(0)
    expect(result.podium[0].name).toBe('Alice')
    expect(result.podium[1].name).toBe('Bob')
  })

  it('should return top 3 podium and remaining for 4 players', () => {
    const p1 = makePlayer('1', 'Alice', 70)
    const p2 = makePlayer('2', 'Bob', 60)
    const p3 = makePlayer('3', 'Charlie', 50)
    const p4 = makePlayer('4', 'Diana', 40)
    const result = getFinalRankings([p1, p2, p3, p4])
    expect(result.podium).toHaveLength(3)
    expect(result.remaining).toHaveLength(1)
    expect(result.remaining[0].id).toBe('4')
  })

  it('should sort players by score descending', () => {
    const players = [
      makePlayer('1', 'Low', 30),
      makePlayer('2', 'High', 90),
      makePlayer('3', 'Mid', 60),
    ]
    const result = getFinalRankings(players)
    expect(result.podium[0].name).toBe('High')
    expect(result.podium[1].name).toBe('Mid')
    expect(result.podium[2].name).toBe('Low')
  })

  it('should handle ties stably', () => {
    const p1 = makePlayer('1', 'A', 50)
    const p2 = makePlayer('2', 'B', 50)
    const result = getFinalRankings([p1, p2])
    expect(result.podium).toHaveLength(2)
  })
})

/* ─── All Players Answered ─── */

describe('areAllPlayersAnswered', () => {
  it('should return true when answer count matches player count', () => {
    expect(areAllPlayersAnswered(4, 4)).toBe(true)
  })

  it('should return false when fewer answers than players', () => {
    expect(areAllPlayersAnswered(4, 3)).toBe(false)
  })
})

/* ─── Ranked Players ─── */

describe('getRankedPlayers', () => {
  it('should rank players by score descending', () => {
    const players = [
      makePlayer('1', 'Alice', 70),
      makePlayer('2', 'Bob', 50),
    ]
    const answers: Answer[] = []
    const result = getRankedPlayers(players, answers, 'q1')
    expect(result[0].name).toBe('Alice')
    expect(result[1].name).toBe('Bob')
  })

  it('should attach answers to players', () => {
    const players = [makePlayer('1', 'Alice', 70)]
    const answers: Answer[] = [{ id: 'a1', question_id: 'q1', player_id: '1', selected_index: 2, time_taken_ms: 5000, created_at: '' }]
    const result = getRankedPlayers(players, answers, 'q1')
    expect(result[0].answer?.selected_index).toBe(2)
  })
})
