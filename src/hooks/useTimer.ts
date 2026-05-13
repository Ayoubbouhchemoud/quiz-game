'use client'

import { useState, useEffect, useRef, useCallback } from 'react'

interface UseTimerReturn {
  remaining: number
  fraction: number
  isExpired: boolean
  reset: (durationSeconds: number) => void
}

export function useTimer(onExpire?: () => void): UseTimerReturn {
  const [remaining, setRemaining] = useState(0)
  const [total, setTotal] = useState(0)
  const [isExpired, setIsExpired] = useState(false)
  const endTimeRef = useRef(0)
  const intervalRef = useRef<ReturnType<typeof setInterval> | null>(null)
  const onExpireRef = useRef(onExpire)

  useEffect(() => {
    onExpireRef.current = onExpire
  }, [onExpire])

  const clearTimer = useCallback(() => {
    if (intervalRef.current) {
      clearInterval(intervalRef.current)
      intervalRef.current = null
    }
  }, [])

  const reset = useCallback((durationSeconds: number) => {
    clearTimer()
    setTotal(durationSeconds)
    setRemaining(durationSeconds)
    setIsExpired(false)
    endTimeRef.current = Date.now() + durationSeconds * 1000

    intervalRef.current = setInterval(() => {
      const left = Math.max(0, Math.round((endTimeRef.current - Date.now()) / 1000))
      setRemaining(left)
      if (left <= 0) {
        clearTimer()
        setIsExpired(true)
        onExpireRef.current?.()
      }
    }, 200)
  }, [clearTimer])

  useEffect(() => {
    return clearTimer
  }, [clearTimer])

  return {
    remaining,
    fraction: total > 0 ? remaining / total : 0,
    isExpired,
    reset,
  }
}
