import SwiftUI

enum AppTheme {
    // Background
    static let bgPrimary = Color(red: 12/255, green: 12/255, blue: 20/255)
    static let bgCard = Color(red: 19/255, green: 19/255, blue: 32/255)
    static let bgInput = Color(red: 14/255, green: 14/255, blue: 28/255)
    static let bgElevated = Color(red: 19/255, green: 19/255, blue: 32/255)

    // Accent
    static let accent = Color(red: 99/255, green: 102/255, blue: 241/255)
    static let accentLight = Color(red: 129/255, green: 140/255, blue: 248/255)
    static let accentDark = Color(red: 79/255, green: 70/255, blue: 229/255)

    // Secondary
    static let green = Color(red: 16/255, green: 185/255, blue: 129/255)
    static let greenLight = Color(red: 52/255, green: 211/255, blue: 153/255)
    static let red = Color(red: 244/255, green: 63/255, blue: 94/255)
    static let redLight = Color(red: 251/255, green: 113/255, blue: 133/255)
    static let amber = Color(red: 245/255, green: 158/255, blue: 11/255)
    static let amberLight = Color(red: 251/255, green: 191/255, blue: 36/255)
    static let purple = Color(red: 139/255, green: 92/255, blue: 246/255)
    static let purpleLight = Color(red: 167/255, green: 139/255, blue: 250/255)

    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.85)
    static let textTertiary = Color.white.opacity(0.35)
    static let textMuted = Color.white.opacity(0.25)

    // Borders
    static let borderSubtle = Color.white.opacity(0.07)
    static let borderLight = Color.white.opacity(0.1)

    // Gradients
    static let primaryGradient = LinearGradient(
        colors: [accent, accentDark],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let greenGradient = LinearGradient(
        colors: [green, Color(red: 5/255, green: 150/255, blue: 105/255)],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let titleGradient = LinearGradient(
        colors: [Color(red: 232/255, green: 232/255, blue: 248/255), accentLight, accent],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let goldGradient = LinearGradient(
        colors: [Color(red: 253/255, green: 230/255, blue: 138/255), amber, Color(red: 217/255, green: 119/255, blue: 6/255)],
        startPoint: .leading,
        endPoint: .trailing
    )

    // Layout
    static let cornerRadiusLarge: CGFloat = 16
    static let maxContentWidth: CGFloat = 500
}
