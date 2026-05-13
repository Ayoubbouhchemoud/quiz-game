import SwiftUI

struct LobbyView: View {
    @ObservedObject var gameVM: GameViewModel
    @State private var copied = false
    
    var body: some View {
        VStack(spacing: 32) {
            // Room code card
            VStack(spacing: 12) {
                Text(gameVM.t.roomCode)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1.5)
                    .foregroundColor(AppTheme.textTertiary)
                    .textCase(.uppercase)
                
                HStack(spacing: 12) {
                    Text(gameVM.gameCode ?? "------")
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(AppTheme.accentLight)
                        .kerning(5)
                        .shadow(color: AppTheme.accentLight.opacity(0.3), radius: 12)
                        .accessibilityLabel("Room code: \(gameVM.gameCode ?? "")")
                    
                    Button(action: copyCode) {
                        HStack(spacing: 4) {
                            Image(systemName: copied ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 12))
                            Text(copied ? gameVM.t.copied : gameVM.t.copyCode)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(copied ? AppTheme.greenLight : Color.white.opacity(0.5))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(copied ? AppTheme.green.opacity(0.15) : Color.white.opacity(0.06))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(copied ? AppTheme.green.opacity(0.3) : Color.white.opacity(0.1), lineWidth: 1)
                        )
                    }
                }
                
                Text(gameVM.t.shareCode)
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textMuted)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(AppTheme.bgCard)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
            
            // Players section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(gameVM.t.players)
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(1)
                        .foregroundColor(AppTheme.textTertiary)
                        .textCase(.uppercase)
                    Spacer()
                    Text("\(gameVM.players.count) / \(MAX_PLAYERS)")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(AppTheme.textTertiary)
                }
                
                ForEach(Array(gameVM.players.enumerated()), id: \.element.id) { i, player in
                    HStack {
                        PlayerAvatarView(name: player.name, colorIndex: i)
                        Text(player.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        if player.is_host {
                            Text(gameVM.t.host)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(AppTheme.accentLight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppTheme.accent.opacity(0.15))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(AppTheme.bgCard)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    )
                }
                
                // Empty slots
                let emptyCount = max(0, MIN_PLAYERS - gameVM.players.count)
                ForEach(0..<emptyCount, id: \.self) { _ in
                    HStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.04))
                            .frame(width: 36, height: 36)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.white.opacity(0.1), style: StrokeStyle(lineWidth: 1, dash: [4]))
                            )
                            .overlay(
                                Text("+")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color.white.opacity(0.15))
                            )
                        Text(gameVM.t.waitingPlayers)
                            .font(.system(size: 14))
                            .foregroundColor(Color.white.opacity(0.2))
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.02))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.04), style: StrokeStyle(lineWidth: 1, dash: [4]))
                    )
                }
                
                let extraSlots = max(0, MAX_PLAYERS - max(gameVM.players.count, MIN_PLAYERS))
                ForEach(0..<extraSlots, id: \.self) { _ in
                    HStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.02))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Text("+")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color.white.opacity(0.1))
                            )
                        Text(gameVM.t.optionalSlot)
                            .font(.system(size: 14))
                            .foregroundColor(Color.white.opacity(0.12))
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.01))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.03), style: StrokeStyle(lineWidth: 1, dash: [4]))
                    )
                }
            }
            
            // Action button
            if gameVM.isHost {
                Button(action: { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); gameVM.startGame() }) {
                    Text(gameVM.players.count < MIN_PLAYERS
                         ? "\(gameVM.t.waitingPlayers) (\(gameVM.players.count)/\(MIN_PLAYERS))"
                         : gameVM.t.startGame)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(gameVM.players.count >= MIN_PLAYERS
                            ? AppTheme.primaryGradient
                            : Color.white.opacity(0.04))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(gameVM.players.count >= MIN_PLAYERS
                                    ? AppTheme.accent.opacity(0.5)
                                    : Color.white.opacity(0.06), lineWidth: 1)
                        )
                        .shadow(color: gameVM.players.count >= MIN_PLAYERS
                            ? AppTheme.accent.opacity(0.45)
                            : .clear, radius: 14, y: 6)
                }
                .disabled(gameVM.players.count < MIN_PLAYERS)
            } else {
                HStack(spacing: 8) {
                    PulseDotsView()
                    Text(gameVM.t.waitingHost)
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.03))
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
            }
            
            // Banner ad placeholder
            AdBannerView()
        }
        .frame(maxWidth: AppTheme.maxContentWidth)
        .frame(minHeight: 400, alignment: .top)
    }
    
    private func copyCode() {
        UIPasteboard.general.string = gameVM.gameCode
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation { copied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { copied = false }
        }
    }
}
