import SwiftUI

struct AdBannerView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.03))
                .frame(width: 320, height: 50)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
            
            Text("Ad")
                .font(.system(size: 10, weight: .medium))
                .kerning(1)
                .foregroundColor(Color.white.opacity(0.15))
                .textCase(.uppercase)
        }
        .frame(width: 320, height: 50)
    }
}

#warning("Replace with real GADBannerView when AdMob is connected")
// Integration point: replace AdBannerView with UIViewControllerRepresentable wrapping GADBannerView
// Example:
// struct AdBannerRepresentable: UIViewControllerRepresentable {
//     let adUnitID: String = TEST_BANNER_AD_ID
//     func makeUIViewController(context: Context) -> UIViewController {
//         let view = GADBannerView(adSize: GADAdSizeBanner)
//         view.adUnitID = adUnitID
//         let vc = UIViewController()
//         vc.view.addSubview(view)
//         return vc
//     }
//     func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
// }
