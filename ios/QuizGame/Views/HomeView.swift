import SwiftUI

struct HomeView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @State private var mode: CreateJoinMode = .create
    @State private var playerName = ""
    @State private var roomCode = ""
    @State private var isLoading = false
    
    enum CreateJoinMode {
        case create, join
    }
    
    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Brand header
                    VStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(LinearGradient(
                                    colors: [AppTheme.accent.opacity(0.2), AppTheme.purple.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(width: 56, height: 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                                )
                                .shadow(color: AppTheme.accent.opacity(0.15), radius: 10)
                            
                            Text("?")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(AppTheme.accentLight)
                        }
                        
                        Text(gameVM.t.homeTitle)
                            .font(.system(size: 40, weight: .black))
                            .foregroundStyle(AppTheme.titleGradient)
                        
                        Text(gameVM.t.homeSubtitle)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textTertiary)
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 40)
                    
                    // Card
                    VStack(spacing: 24) {
                        // Tab switcher
                        HStack(spacing: 0) {
                            tabButton(title: gameVM.t.create, isSelected: mode == .create, color: AppTheme.accent) {
                                withAnimation { mode = .create }
                            }
                            tabButton(title: gameVM.t.join, isSelected: mode == .join, color: AppTheme.green) {
                                withAnimation { mode = .join }
                            }
                        }
                        .background(AppTheme.bgInput)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.06), lineWidth: 1)
                        )
                        
                        if mode == .create { createForm } else { joinForm }
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppTheme.bgCard)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 24)
                    
                    // Error
                    if let error = gameVM.errorMessage {
                        Text(error)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.redLight)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(AppTheme.red.opacity(0.08))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(AppTheme.red.opacity(0.2), lineWidth: 1)
                            )
                            .padding(.horizontal, 24)
                            .padding(.top, 16)
                    }
                    
                    // Settings link
                    NavigationLink(destination: SettingsView().environmentObject(gameVM)) {
                        Text(gameVM.t.settings)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textMuted)
                    }
                    .padding(.top, 24)
                    
                    // Banner ad placeholder
                    AdBannerView()
                        .padding(.top, 16)
                        .padding(.bottom, 32)
                }
                .frame(maxWidth: AppTheme.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .navigationBarHidden(true)
    }
    
    private func tabButton(title: String, isSelected: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isSelected ? .white : Color.white.opacity(0.35))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    isSelected ?
                    LinearGradient(colors: [color, color.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                        .shadow(color: color.opacity(0.4), radius: 6)
                    : LinearGradient(colors: [.clear, .clear], startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(10)
        }
    }
    
    private var createForm: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(gameVM.t.yourName)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1)
                    .foregroundColor(AppTheme.textTertiary)
                    .textCase(.uppercase)
                
                TextField("e.g. Alex", text: $playerName)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .accentColor(AppTheme.accent)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(AppTheme.bgInput)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.09), lineWidth: 1))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
            
            Button(action: handleCreate) {
                HStack(spacing: 8) {
                    if isLoading { ProgressView().progressViewStyle(.circular).scaleEffect(0.8).tint(.white) }
                    Text(isLoading ? gameVM.t.creating : gameVM.t.createGame)
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(playerName.trimmingCharacters(in: .whitespaces).isEmpty || isLoading
                    ? Color.white.opacity(0.05) : AppTheme.primaryGradient)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12)
                    .stroke(playerName.trimmingCharacters(in: .whitespaces).isEmpty || isLoading
                        ? Color.white.opacity(0.06) : AppTheme.accent.opacity(0.4), lineWidth: 1))
            }
            .disabled(playerName.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
        }
    }
    
    private var joinForm: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(gameVM.t.roomCode)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1)
                    .foregroundColor(AppTheme.textTertiary)
                    .textCase(.uppercase)
                
                TextField("XXXXXX", text: $roomCode)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .accentColor(AppTheme.green)
                    .multilineTextAlignment(.center)
                    .kerning(5)
                    .textCase(.uppercase)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(AppTheme.bgInput)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.09), lineWidth: 1))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.characters)
                    .onChange(of: roomCode) { _, newValue in
                        if newValue.count > 6 { roomCode = String(newValue.prefix(6)) }
                    }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(gameVM.t.yourName)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1)
                    .foregroundColor(AppTheme.textTertiary)
                    .textCase(.uppercase)
                
                TextField("e.g. Jordan", text: $playerName)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .accentColor(AppTheme.green)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(AppTheme.bgInput)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.09), lineWidth: 1))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
            
            Button(action: handleJoin) {
                HStack(spacing: 8) {
                    if isLoading { ProgressView().progressViewStyle(.circular).scaleEffect(0.8).tint(.white) }
                    Text(isLoading ? gameVM.t.joining : gameVM.t.joinGame)
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(roomCode.trimmingCharacters(in: .whitespaces).isEmpty ||
                    playerName.trimmingCharacters(in: .whitespaces).isEmpty || isLoading
                    ? Color.white.opacity(0.05) : AppTheme.greenGradient)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                    roomCode.trimmingCharacters(in: .whitespaces).isEmpty ||
                    playerName.trimmingCharacters(in: .whitespaces).isEmpty || isLoading
                    ? Color.white.opacity(0.06) : AppTheme.green.opacity(0.4), lineWidth: 1))
            }
            .disabled(roomCode.trimmingCharacters(in: .whitespaces).isEmpty ||
                playerName.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
        }
    }
    
    private func handleCreate() {
        guard !playerName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        isLoading = true
        gameVM.errorMessage = nil
        Task {
            do { try await gameVM.createGame(name: playerName.trimmingCharacters(in: .whitespaces)) }
            catch { gameVM.errorMessage = gameVM.t.failedCreateGame }
            isLoading = false
        }
    }
    
    private func handleJoin() {
        guard !roomCode.trimmingCharacters(in: .whitespaces).isEmpty,
              !playerName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        isLoading = true
        gameVM.errorMessage = nil
        Task {
            do { try await gameVM.joinGame(
                code: roomCode.trimmingCharacters(in: .whitespaces).uppercased(),
                name: playerName.trimmingCharacters(in: .whitespaces))
            }
            catch { gameVM.errorMessage = gameVM.t.failedJoin }
            isLoading = false
        }
    }
}
