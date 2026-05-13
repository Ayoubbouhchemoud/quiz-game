import SwiftUI

struct AnswerRevealView: View {
    @ObservedObject var gameVM: GameViewModel
    let question: QuestionModel
    
    var body: some View {
        VStack(spacing: 24) {
            // Question recap
            VStack(spacing: 12) {
                Text(question.category)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1)
                    .foregroundColor(AppTheme.accentLight)
                    .textCase(.uppercase)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppTheme.accent.opacity(0.12))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppTheme.accent.opacity(0.2), lineWidth: 1)
                    )
                
                Text(question.text)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
            }
            
            // Correct answer
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(AppTheme.green.opacity(0.2))
                            .frame(width: 32, height: 32)
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(AppTheme.green)
                    }
                    
                    Text(gameVM.t.correctAnswer)
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(1)
                        .foregroundColor(AppTheme.green)
                        .textCase(.uppercase)
                }
                
                HStack(spacing: 8) {
                    Text(optionLetter(question.correct_index))
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(AppTheme.greenLight)
                        .frame(width: 28, height: 28)
                        .background(AppTheme.green.opacity(0.25))
                        .cornerRadius(8)
                    
                    Text(question.options[question.correct_index])
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.green.opacity(0.08))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.green.opacity(0.25), lineWidth: 1)
            )
            .shadow(color: AppTheme.green.opacity(0.1), radius: 12)
            
            // Player results
            VStack(alignment: .leading, spacing: 8) {
                Text(gameVM.t.results)
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1)
                    .foregroundColor(AppTheme.textTertiary)
                    .textCase(.uppercase)
                
                VStack(spacing: 10) {
                    ForEach(Array(gameVM.players.enumerated()), id: \.element.id) { i, player in
                        playerResultRow(player: player, index: i)
                    }
                }
            }
            
            // Continue button
            if gameVM.isHost {
                Button(action: { gameVM.advanceRound() }) {
                    Text(gameVM.revealCountdown > 0
                         ? "\(gameVM.t.continue) (\(gameVM.revealCountdown))"
                         : gameVM.t.continue)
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
                    Text(gameVM.t.nextRound.replacingOccurrences(of: "{n}", with: "\(gameVM.revealCountdown)"))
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
        }
    }
    
    private func playerResultRow(player: PlayerModel, index: Int) -> some View {
        let answer = gameVM.answers.first(where: {
            $0.player_id == player.id && $0.question_id == question.id
        })
        let isCorrect = answer?.selected_index == question.correct_index
        let timedOut = answer == nil
        let isMe = player.id == gameVM.currentPlayer?.id
        let pc = PLAYER_COLORS[index % PLAYER_COLORS.count]
        
        return HStack {
            // Status icon
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        timedOut ? Color.white.opacity(0.06) :
                        isCorrect ? AppTheme.green.opacity(0.2) :
                        AppTheme.red.opacity(0.2)
                    )
                    .frame(width: 28, height: 28)
                
                if timedOut {
                    Text("\u{2014}")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.3))
                } else if isCorrect {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppTheme.green)
                } else {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppTheme.red)
                }
            }
            
            // Avatar
            PlayerAvatarView(name: player.name, colorIndex: index, size: 28)
            
            // Name
            HStack(spacing: 4) {
                Text(player.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                if isMe {
                    Text(gameVM.t.you)
                        .font(.system(size: 11))
                        .foregroundColor(Color.white.opacity(0.4))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(6)
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                if timedOut {
                    Text(gameVM.t.timeOut)
                        .font(.system(size: 11))
                        .foregroundColor(Color.white.opacity(0.3))
                } else {
                    Text(optionLetter(answer!.selected_index))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(isCorrect ? AppTheme.greenLight : AppTheme.redLight)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background((isCorrect ? AppTheme.green : AppTheme.red).opacity(0.12))
                        .cornerRadius(6)
                }
                
                Text("\(player.score)")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.9))
                + Text(" \(gameVM.t.pts)")
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textTertiary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isMe ? pc.bg : Color.white.opacity(0.03))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isMe ? pc.border : Color.white.opacity(0.06), lineWidth: 1)
        )
    }
    
    private func optionLetter(_ index: Int) -> String {
        ["A", "B", "C", "D"][index % 4]
    }
}
