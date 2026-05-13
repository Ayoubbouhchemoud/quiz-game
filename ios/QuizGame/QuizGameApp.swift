import SwiftUI

@main
struct QuizGameApp: App {
    @State private var showSplash = true
    @StateObject private var gameVM = GameViewModel()

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView(isActive: $showSplash)
                } else {
                    ContentView()
                        .environmentObject(gameVM)
                        .transition(.opacity.combined(with: .scale(scale: 1.05)))
                }
            }
            .animation(.easeOut(duration: 0.45), value: showSplash)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @State private var activeView: ActiveView = .home

    enum ActiveView: String {
        case home, game, results
    }

    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()

            switch activeView {
            case .home:
                // NavigationStack is required so NavigationLink to SettingsView works.
                NavigationStack {
                    HomeView()
                        .environmentObject(gameVM)
                }
                .zIndex(activeView == .home ? 1 : 0)

            case .game:
                GamePlayView(gameVM: gameVM)
                    .zIndex(activeView == .game ? 1 : 0)

            case .results:
                ResultsView(gameVM: gameVM)
                    .zIndex(activeView == .results ? 1 : 0)
            }
        }
        // Apply RTL layout when the selected language is Arabic.
        .environment(\.layoutDirection, gameVM.t.dir == "rtl" ? .rightToLeft : .leftToRight)
        .animation(.easeInOut(duration: 0.3), value: activeView)
        .onReceive(gameVM.$navigateToGame) { shouldGo in
            if shouldGo {
                activeView = .game
                gameVM.navigateToGame = false
            }
        }
        .onReceive(gameVM.$navigateToResults) { shouldGo in
            if shouldGo {
                activeView = .results
                gameVM.navigateToResults = false
            }
        }
        .onReceive(gameVM.$navigateToHome) { shouldGo in
            if shouldGo {
                activeView = .home
                gameVM.navigateToHome = false
            }
        }
        .onAppear {
            gameVM.restoreSession()
        }
    }
}
