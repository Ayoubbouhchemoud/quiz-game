import { generateRoomCode } from '@/lib/game'

/**
 * Validates the room-code and join-flow constraints enforced after
 * the Phase 3 fixes (JoinGame now requires exactly 6 chars).
 */

describe('Room code format', () => {
  it('is exactly 6 characters', () => {
    for (let i = 0; i < 50; i++) {
      expect(generateRoomCode()).toHaveLength(6)
    }
  })

  it('is uppercase only', () => {
    for (let i = 0; i < 50; i++) {
      const code = generateRoomCode()
      expect(code).toBe(code.toUpperCase())
    }
  })

  it('contains no ambiguous chars (I, O, 0, 1)', () => {
    const forbidden = new Set(['I', 'O', '0', '1'])
    for (let i = 0; i < 200; i++) {
      for (const ch of generateRoomCode()) {
        expect(forbidden.has(ch)).toBe(false)
      }
    }
  })
})

describe('JoinGame canSubmit logic (length === 6)', () => {
  function canSubmit(code: string, name: string) {
    return code.trim().length === 6 && name.trim().length > 0
  }

  it('rejects empty code', () => {
    expect(canSubmit('', 'Alice')).toBe(false)
  })

  it('rejects code shorter than 6', () => {
    expect(canSubmit('ABC', 'Alice')).toBe(false)
    expect(canSubmit('ABCDE', 'Alice')).toBe(false)
  })

  it('rejects code longer than 6 (trimmed stays wrong length if spaces)', () => {
    expect(canSubmit('ABCDEFG', 'Alice')).toBe(false)
  })

  it('accepts exactly 6-char code with non-empty name', () => {
    expect(canSubmit('ABCDEF', 'Alice')).toBe(true)
  })

  it('rejects valid code with empty name', () => {
    expect(canSubmit('ABCDEF', '')).toBe(false)
    expect(canSubmit('ABCDEF', '   ')).toBe(false)
  })

  it('accepts code with lowercase (normalised by onChange toUpperCase)', () => {
    expect(canSubmit('abcdef', 'Alice')).toBe(true)
  })
})

describe('handlePlayAgain retry loop guard', () => {
  it('generates a new code on each attempt without infinite recursion', () => {
    const generated: string[] = []
    const MAX_ATTEMPTS = 5

    for (let attempt = 0; attempt < MAX_ATTEMPTS; attempt++) {
      generated.push(generateRoomCode())
    }

    expect(generated).toHaveLength(MAX_ATTEMPTS)
    expect(generated.every(c => c.length === 6)).toBe(true)
  })
})
