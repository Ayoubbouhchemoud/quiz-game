import SwiftUI

struct SplashView: View {
    @Binding var isActive: Bool
    
    @State private var showContent = false
    @State private var isExiting = false
    
    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()
            
            // Floating question marks
            GeometryReader { geo in
                Group {
                    Text("?")
                        .font(.system(size: 144, weight: .bold))
                        .foregroundColor(AppTheme.accent.opacity(0.12))
                        .position(x: geo.size.width * 0.08, y: geo.size.height * 0.12)
                        .offset(y: showContent ? 0 : -20)
                    
                    Text("?")
                        .font(.system(size: 112, weight: .bold))
                        .foregroundColor(AppTheme.purple.opacity(0.10))
                        .position(x: geo.size.width * 0.94, y: geo.size.height * 0.82)
                        .offset(y: showContent ? 0 : 20)
                    
                    Text("?")
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(AppTheme.accent.opacity(0.08))
                        .position(x: geo.size.width * 0.86, y: geo.size.height * 0.20)
                    
                    Text("?")
                        .font(.system(size: 64, weight: .bold))
                        .foregroundColor(AppTheme.purple.opacity(0.07))
                        .position(x: geo.size.width * 0.12, y: geo.size.height * 0.78)
                }
                .opacity(showContent ? 1 : 0)
                .animation(.easeOut(duration: 0.8).delay(0.3), value: showContent)
            }
            
            // Center content
            VStack(spacing: 20) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LinearGradient(
                            colors: [AppTheme.accent.opacity(0.25), AppTheme.purple.opacity(0.25)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 80, height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(AppTheme.accent.opacity(0.35), lineWidth: 1)
                        )
                        .shadow(color: AppTheme.accent.opacity(0.2), radius: 20)
                    
                    Text("?")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundColor(AppTheme.accentLight)
                }
                .scaleEffect(showContent ? 1 : 0.82)
                .opacity(showContent ? 1 : 0)
                .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.1), value: showContent)
                
                // Title
                Text("Quiz")
                    .font(.system(size: 56, weight: .black))
                    .foregroundStyle(AppTheme.titleGradient)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 12)
                    .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2), value: showContent)
                
                // Subtitle
                Text("Hard trivia · 7 rounds · 2–4 players")
                    .font(.system(size: 15))
                    .foregroundColor(AppTheme.textTertiary)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 12)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: showContent)
                
                // Pulse dots
                if showContent {
                    PulseDotsView(color: AppTheme.accent.opacity(0.6), size: 6)
                        .padding(.top, 8)
                        .transition(.opacity)
                        .animation(.easeIn.delay(0.7), value: showContent)
                }
            }
        }
        .opacity(isExiting ? 0 : 1)
        .scaleEffect(isExiting ? 1.05 : 1)
        .animation(.easeOut(duration: 0.45), value: isExiting)
        .onAppear {
            withAnimation { showContent = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
                withAnimation { isExiting = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    isActive = false
                }
            }
        }
    }
}
