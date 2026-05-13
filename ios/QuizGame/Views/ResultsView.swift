import SwiftUI

struct ResultsView: View {
    @ObservedObject var gameVM: GameViewModel
    
    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 12) {
                        Text("\u{1F3C6}")
                            .font(.system(size: 60))
                        
                        Text(gameVM.t.gameOver)
                            .font(.system(size: 36, weight: .black))
                            .foregroundStyle(AppTheme.goldGradient)
                        
                        Text(gameVM.t.finalResults)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textTertiary)
                    }
                    .padding(.top, 40)
                    
                    // Podium
                    let sorted = gameVM.players.sorted { $0.score > $1.score }
                    let maxScore = max(sorted.first?.score ?? 1, 1)
                    
                    VStack(spacing: 12) {
                        ForEach(Array(sorted.enumerated()), id: \.element.id) { i, player in
                            if i < 3 {
                                podiumRow(player: player, rank: i, maxScore: maxScore, sorted: sorted)
                            }
                        }
                        
                        // Remaining players
                        if sorted.count > 3 {
                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(Color.white.opacity(0.06))
                                    .frame(height: 1)
                                Text(gameVM.t.others)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.white.opacity(0.2))
                                Rectangle()
                                    .fill(Color.white.opacity(0.06))
                                    .frame(height: 1)
                            }
                            .padding(.vertical, 8)
                            
                            ForEach(Array(sorted[3...].enumerated()), id: \.element.id) { i, player in
                                remainingRow(player: player, rank: i + 4, sorted: sorted)
                            }
                        }
                    }
                    
                    // Actions
                    if gameVM.isHost {
                        Button(action: { gameVM.playAgain() }) {
                            Text(gameVM.t.playAgain)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(AppTheme.primaryGradient)
                                .cornerRadius(14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(AppTheme.accent.opacity(0.5), lineWidth: 1)
                                )
                                .shadow(color: AppTheme.accent.opacity(0.4), radius: 12, y: 6)
                        }
                    } else {
                        HStack(spacing: 8) {
                            PulseDotsView()
                            Text(gameVM.t.waitingNewGame)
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
                    
                    Button(action: { gameVM.leaveRoom() }) {
                        Text(gameVM.t.leaveRoom)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AppTheme.textMuted)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
                            )
                    }
                    
                    // Banner ad placeholder
                    AdBannerView()
                        .padding(.bottom, 32)
                }
                .frame(maxWidth: AppTheme.maxContentWidth)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
            }
        }
    }
    
    private func podiumRow(player: PlayerModel, rank: Int, maxScore: Int, sorted: [PlayerModel]) -> some View {
        let medals = ["\u{1F947}", "\u{1F948}", "\u{1F949}"]
        let medalLabels = ["1st", "2nd", "3rd"]
        let style = podiumStyle(rank)
        let scorePct = maxScore > 0 ? Double(player.score) / Double(maxScore) : 0
        let originalIdx = gameVM.players.firstIndex(where: { $0.id == player.id }) ?? 0
        let pc = PLAYER_COLORS[originalIdx % PLAYER_COLORS.count]
        
        return VStack(spacing: 0) {
            HStack(spacing: 16) {
                Text(medals[rank])
                    .font(.system(size: 28))
                
                PlayerAvatarView(name: player.name, colorIndex: originalIdx, size: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(player.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Text(medalLabels[rank])
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(style.rankColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(style.rankBg)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(style.rankBorder, lineWidth: 1)
                            )
                    }
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.white.opacity(0.06))
                                .frame(height: 6)
                            
                            RoundedRectangle(cornerRadius: 3)
                                .fill(style.rankColor)
                                .frame(width: geo.size.width * scorePct, height: 6)
                                .shadow(color: style.rankColor, radius: 4)
                        }
                    }
                    .frame(height: 6)
                }
                
                Text("\(player.score)")
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .foregroundColor(style.scoreColor)
            }
        }
        .padding(16)
        .background(style.bg)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(style.border, lineWidth: 1)
        )
        .shadow(color: style.shadow, radius: 16, y: 4)
    }
    
    private func remainingRow(player: PlayerModel, rank: Int, sorted: [PlayerModel]) -> some View {
        let originalIdx = gameVM.players.firstIndex(where: { $0.id == player.id }) ?? 0

        return HStack {
            Text("\(rank)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textTertiary)
                .frame(width: 24)
            
            PlayerAvatarView(name: player.name, colorIndex: originalIdx, size: 32)
            
            Text(player.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.white.opacity(0.6))
            
            Spacer()
            
            Text("\(player.score)")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.03))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }
    
    private struct PodiumStyle {
        let bg: Color
        let border: Color
        let shadow: Color
        let rankColor: Color
        let rankBg: Color
        let rankBorder: Color
        let scoreColor: Color
    }
    
    private func podiumStyle(_ rank: Int) -> PodiumStyle {
        switch rank {
        case 0:
            return PodiumStyle(
                bg: AppTheme.amber.opacity(0.1),
                border: AppTheme.amber.opacity(0.3),
                shadow: AppTheme.amber.opacity(0.15),
                rankColor: AppTheme.amber,
                rankBg: AppTheme.amber.opacity(0.15),
                rankBorder: AppTheme.amber.opacity(0.3),
                scoreColor: AppTheme.amberLight
            )
        case 1:
            return PodiumStyle(
                bg: Color(red: 148/255, green: 163/255, blue: 184/255).opacity(0.07),
                border: Color(red: 148/255, green: 163/255, blue: 184/255).opacity(0.2),
                shadow: Color(red: 148/255, green: 163/255, blue: 184/255).opacity(0.08),
                rankColor: Color(red: 148/255, green: 163/255, blue: 184/255),
                rankBg: Color(red: 148/255, green: 163/255, blue: 184/255).opacity(0.12),
                rankBorder: Color(red: 148/255, green: 163/255, blue: 184/255).opacity(0.25),
                scoreColor: Color(red: 203/255, green: 213/255, blue: 225/255)
            )
        case 2:
            return PodiumStyle(
                bg: Color(red: 180/255, green: 83/255, blue: 9/255).opacity(0.08),
                border: Color(red: 180/255, green: 83/255, blue: 9/255).opacity(0.25),
                shadow: Color(red: 180/255, green: 83/255, blue: 9/255).opacity(0.1),
                rankColor: Color(red: 217/255, green: 119/255, blue: 6/255),
                rankBg: Color(red: 180/255, green: 83/255, blue: 9/255).opacity(0.12),
                rankBorder: Color(red: 180/255, green: 83/255, blue: 9/255).opacity(0.25),
                scoreColor: AppTheme.amberLight
            )
        default:
            return podiumStyle(2)
        }
    }
}
