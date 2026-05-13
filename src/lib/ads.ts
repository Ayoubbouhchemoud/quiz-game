const TEST_INTERSTITIAL_ID = 'ca-app-pub-3940256099942544/1033173712'

export async function showInterstitialAd(unitId: string = TEST_INTERSTITIAL_ID) {
  try {
    const { AdMob } = await import('@capacitor-community/admob')
    await AdMob.prepareInterstitial({ adId: unitId })
    await AdMob.showInterstitial()
  } catch {
    // AdMob not available (running in browser / dev)
  }
}
