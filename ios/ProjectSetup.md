# iOS Project Setup Guide

## Prerequisites

- macOS with Xcode 16+
- CocoaPods or Swift Package Manager
- An Apple Developer account (for device deployment)

## Dependencies (Swift Package Manager)

Add these via Xcode → File → Add Package Dependencies:

1. **Supabase** - `https://github.com/supabase-community/supabase-swift`
   - Version: Up to Next Major (2.x)
   - Products: `Supabase`, `Functions`, `Auth`, `PostgREST`, `Realtime`

2. **Google-Mobile-Ads-SDK** - `https://github.com/googleads/swift-package-manager-google-mobile-ads.git`
   - Version: Up to Next Major (11.x)
   - Product: `GoogleMobileAds`

## Steps

1. Create a new Xcode project:
   - iOS → App → SwiftUI → Swift
   - Bundle Identifier: `com.quizgame.app`
   - Team: (your Apple Developer team)
   - Organization Identifier: `com.quizgame`

2. Replace the generated files with the files from `ios/QuizGame/`

3. Add Swift Package dependencies (see above)

4. Configure the target:
   - Minimum Deployment: iOS 17.0
   - Portrait orientation only
   - Info.plist is already provided at `ios/QuizGame/Info.plist`

5. Build and run on simulator

6. For real device testing:
   - Add your Apple ID in Xcode Accounts preferences
   - Select your Personal Team in Signing & Capabilities
   - Build to a connected iPhone

## Project Structure

```
QuizGame/
├── QuizGameApp.swift          # App entry point
├── ContentView.swift          # Root navigation coordinator  
├── Models/
│   └── Models.swift           # Data types (GameModel, PlayerModel, etc.)
├── Services/
│   ├── SupabaseService.swift  # Supabase API client (actor)
│   └── AdService.swift        # AdMob service (placeholder)
├── ViewModels/
│   └── GameViewModel.swift    # Main game logic and state
├── Views/
│   ├── SplashView.swift       # Opening animation
│   ├── HomeView.swift         # Home with create/join tabs
│   ├── LobbyView.swift        # Room lobby
│   ├── GamePlayView.swift     # Question + answer reveal
│   ├── AnswerRevealView.swift # Answer feedback screen
│   ├── ResultsView.swift      # Final scoreboard
│   ├── SettingsView.swift     # Language picker
│   └── Components/
│       ├── PlayerAvatarView.swift
│       ├── AdBannerView.swift
│       ├── TimerView.swift
│       └── PulseDotsView.swift
├── Theme/
│   └── AppTheme.swift         # Colors, gradients, layout constants
├── Utilities/
│   ├── Constants.swift        # App-wide constants
│   ├── Localization.swift     # 5-language translations
│   └── QuestionBank.swift     # Question pool + shuffle logic
├── Resources/
│   └── Assets.xcassets/       # (create in Xcode)
└── Info.plist                 # App configuration + AdMob
```

## AdMob (Placeholder Only)

- Test ad unit IDs are configured in the app
- Before App Store submission, replace with real AdMob unit IDs
- The `GADApplicationIdentifier` in Info.plist is the test app ID
- The `AdBannerView` component shows a visual placeholder; replace the placeholder with `UIViewControllerRepresentable` wrapping `GADBannerView`

## Critical Notes

1. **Supabase Realtime**: The app uses `@_spi(Experimental) import Supabase` for realtime subscriptions. The Supabase Swift SDK is still evolving; check for API changes.

2. **No real ad IDs**: All ad unit IDs are Google test IDs. You MUST replace them before production release.

3. **Color fidelity**: All colors are defined as exact RGB values matching the original web app. No system colors are used.

4. **Localization**: All 5 languages (EN, DE, FR, ES, AR) are supported with full translation sets matching the web version.
