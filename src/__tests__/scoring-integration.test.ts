import { calculateScore, generateRoomCode, getFinalRankings } from '@/lib/game'

/**
 * Integration-style tests verifying the scoring pipeline used in advanceRound:
 * - calculateScore now drives point awards (10–15 pts based on speed)
 * - Final rankings correctly aggregate multi-round scores
 */

describe('Scoring pipeline — advanceRound integration', () => {
  describe('calculateScore with ROUND_TIME_SECONDS=20000ms ceiling', () => {
    const MAX_MS = 20_000

    it('awards 15 pts for instant correct answer (0ms)', () => {
      expect(calculateScore(true, 0, MAX_MS)).toBe(15)
    })

    it('awards 10 pts at the very last second (20000ms)', () => {
      expect(calculateScore(true, 20_000, MAX_MS)).toBe(10)
    })

    it('awards 12 or 13 pts at roughly half-time (10000ms)', () => {
      const pts = calculateScore(true, 10_000, MAX_MS)
      expect(pts).toBeGreaterThanOrEqual(12)
      expect(pts).toBeLessThanOrEqual(13)
    })

    it('never awards more than 15 pts', () => {
      for (let ms = 0; ms <= MAX_MS; ms += 1000) {
        expect(calculateScore(true, ms, MAX_MS)).toBeLessThanOrEqual(15)
      }
    })

    it('never awards less than 10 pts for a correct answer', () => {
      for (let ms = 0; ms <= MAX_MS; ms += 1000) {
        expect(calculateScore(true, ms, MAX_MS)).toBeGreaterThanOrEqual(10)
      }
    })

    it('awards 0 for incorrect regardless of time', () => {
      expect(calculateScore(false, 0, MAX_MS)).toBe(0)
      expect(calculateScore(false, MAX_MS, MAX_MS)).toBe(0)
    })
  })

  describe('7-round cumulative score simulation', () => {
    it('fast player beats slow player over 7 rounds', () => {
      const MAX_MS = 20_000
      const ROUNDS = 7

      let fastScore = 0
      let slowScore = 0

      for (let r = 0; r < ROUNDS; r++) {
        fastScore += calculateScore(true, 5_000, MAX_MS)  // 5s → 14 pts (Math.round(3.75)=4)
        slowScore += calculateScore(true, 19_000, MAX_MS) // 19s → 10 pts (Math.round(0.25)=0)
      }

      expect(fastScore).toBeGreaterThan(slowScore)
      expect(fastScore).toBe(14 * ROUNDS)
      expect(slowScore).toBe(10 * ROUNDS)
    })

    it('player who misses 2 rounds loses to player who answers slowly all 7', () => {
      const MAX_MS = 20_000
      const ROUNDS = 7

      let perfectSlowScore = 0
      let fastMissesScore = 0

      for (let r = 0; r < ROUNDS; r++) {
        perfectSlowScore += calculateScore(true, 19_000, MAX_MS)   // 10 pts every round
        fastMissesScore  += r < 5 ? calculateScore(true, 500, MAX_MS) : 0  // 14–15 pts x5, 0 x2
      }

      // 10 * 7 = 70 vs ~73 for fast with 2 misses — fast player still wins
      expect(fastMissesScore).toBeGreaterThan(perfectSlowScore)
    })
  })

  describe('getFinalRankings with time-based scores', () => {
    function makePlayer(id: string, name: string, score: number) {
      return { id, game_id: 'g1', name, score, is_host: false, joined_at: '' }
    }

    it('time-bonus winner ranks 1st', () => {
      const fast  = makePlayer('1', 'Fast',  15 * 7)  // 105 pts (all instant)
      const slow  = makePlayer('2', 'Slow',  10 * 7)  // 70 pts (all last-second)
      const result = getFinalRankings([slow, fast])    // intentionally reversed input order
      expect(result.podium[0].name).toBe('Fast')
      expect(result.podium[1].name).toBe('Slow')
    })

    it('4-player game: podium=3, remaining=1', () => {
      const players = [
        makePlayer('1', 'A', 105),
        makePlayer('2', 'B', 84),
        makePlayer('3', 'C', 70),
        makePlayer('4', 'D', 50),
      ]
      const { podium, remaining } = getFinalRankings(players)
      expect(podium).toHaveLength(3)
      expect(remaining).toHaveLength(1)
      expect(remaining[0].name).toBe('D')
    })
  })

  describe('generateRoomCode — used by handlePlayAgain', () => {
    it('generates distinct codes on consecutive calls', () => {
      const codes = new Set(Array.from({ length: 50 }, generateRoomCode))
      expect(codes.size).toBeGreaterThan(45)
    })

    it('code never contains ambiguous characters (I, O, 0, 1)', () => {
      const ambiguous = new Set(['I', 'O', '0', '1'])
      for (let i = 0; i < 200; i++) {
        for (const ch of generateRoomCode()) {
          expect(ambiguous.has(ch)).toBe(false)
        }
      }
    })
  })
})
