'use client'

import { useEffect, useRef, useState } from 'react'

interface AdBannerProps {
  unitId?: string
}

const TEST_BANNER_ID = 'ca-app-pub-3940256099942544/6300978111'

// AdMob.initialize() must only be called once per app session.
let admobInitialized = false
async function ensureAdMobInitialized() {
  if (admobInitialized) return
  const { AdMob } = await import('@capacitor-community/admob')
  await AdMob.initialize()
  admobInitialized = true
}

export default function AdBanner({ unitId = TEST_BANNER_ID }: AdBannerProps) {
  const [loaded, setLoaded] = useState(false)
  const mountedRef = useRef(true)

  useEffect(() => {
    mountedRef.current = true
    ;(async () => {
      try {
        await ensureAdMobInitialized()
        const { AdMob, BannerAdPosition } = await import('@capacitor-community/admob')
        await AdMob.showBanner({
          adId: unitId,
          position: BannerAdPosition.BOTTOM_CENTER,
          margin: 0,
        })
        if (mountedRef.current) setLoaded(true)
      } catch {
        if (mountedRef.current) setLoaded(false)
      }
    })()
    return () => {
      mountedRef.current = false
      import('@capacitor-community/admob').then(({ AdMob }) => {
        AdMob.removeBanner().catch(() => {})
      }).catch(() => {})
    }
  }, [unitId])

  const bannerSlot = (
    <div
      className="flex items-center justify-center"
      style={{ width: 320, height: 50 }}
    >
      <div
        className="flex items-center justify-center gap-2 rounded-lg"
        style={{
          backgroundColor: 'rgba(255,255,255,0.03)',
          border: '1px solid rgba(255,255,255,0.06)',
          width: 320,
          height: 50,
        }}
      >
        <span style={{ color: 'rgba(255,255,255,0.15)', fontSize: '0.65rem', letterSpacing: '0.1em', textTransform: 'uppercase' }}>
          Ad
        </span>
      </div>
    </div>
  )

  return (
    <div className="flex justify-center py-2">
      {loaded ? (
        <div id="admob-banner" style={{ width: 320, height: 50 }} />
      ) : (
        bannerSlot
      )}
    </div>
  )
}
