import Foundation
#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif

final class AdService: NSObject {
    static let shared = AdService()
    
    #if canImport(GoogleMobileAds)
    private var bannerView: GADBannerView?
    private var interstitialAd: GADInterstitialAd?
    #endif
    
    func initialize() {
        #if canImport(GoogleMobileAds)
        GADMobileAds.sharedInstance().start()
        #endif
    }
    
    // MARK: - Banner Ad (placeholder)
    func showBanner(in viewController: UIViewController, unitId: String = TEST_BANNER_AD_ID) {
        #if canImport(GoogleMobileAds)
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = unitId
        banner.rootViewController = viewController
        banner.load(GADRequest())
        bannerView = banner
        #endif
    }
    
    func removeBanner() {
        #if canImport(GoogleMobileAds)
        bannerView?.removeFromSuperview()
        bannerView = nil
        #endif
    }
    
    // MARK: - Interstitial Ad (placeholder)
    func loadInterstitial(unitId: String = TEST_INTERSTITIAL_AD_ID) {
        #if canImport(GoogleMobileAds)
        GADInterstitialAd.load(withAdUnitID: unitId, request: GADRequest()) { [weak self] ad, error in
            self?.interstitialAd = ad
        }
        #endif
    }
    
    func showInterstitial(from viewController: UIViewController) {
        #if canImport(GoogleMobileAds)
        guard let ad = interstitialAd else {
            loadInterstitial()
            return
        }
        ad.present(fromRootViewController: viewController)
        interstitialAd = nil
        #endif
    }
}
