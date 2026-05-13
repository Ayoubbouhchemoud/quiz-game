import SwiftUI

struct GamePlayView: View {
    @ObservedObject var gameVM: GameViewModel
    
    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top bar
                if gameVM.gameStatus == .playing || gameVM.gameStatus == .showing_answer {
                    topBar
                }
                
                // Content
                ScrollView {
                    VStack(spacing: 0) {
                        switch gameVM.gameStatus {
                        case .waiting:
                            LobbyView(gameVM: gameVM)
                                .padding(.horizontal, 16)
                                .padding(.top, 16)
                        case .playing:
                            if let question = gameVM.currentQuestion {
                                questionView(question)
                                    .padding(.horizontal, 16)
                                    .padding(.top, 16)
                            }
                        case .showing_answer:
                            if let question = gameVM.currentQuestion {
                                AnswerRevealView(gameVM: gameVM, question: question)
                                    .padding(.horizontal, 16)
                                    .padding(.top, 16)
                            }
                        case .results:
                            Color.clear
                                .onAppear {
                                    gameVM.navigateToResults = true
                                }
                        }
                    }
                    .frame(maxWidth: AppTheme.maxContentWidth)
                    .frame(maxWidth: .infinity)
                }
            }
            
            if gameVM.connectionError {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: "wifi.slash")
                            .font(.system(size: 12))
                        Text(gameVM.t.connectionLost)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(AppTheme.amberLight)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(AppTheme.amber.opacity(0.12))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(AppTheme.amber.opacity(0.25), lineWidth: 1)
                    )
                    .padding(.top, 8)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.easeInOut(duration: 0.3), value: gameVM.connectionError)
            }
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Logo
            HStack(spacing: 8) {
                Text("?")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(AppTheme.accentLight)
                    .frame(width: 28, height: 28)
                    .background(
                        LinearGradient(
                            colors: [AppTheme.accent.opacity(0.3), AppTheme.purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                    )
                Text("Quiz")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            // Round indicators
            HStack(spacing: 6) {
                ForEach(0..<TOTAL_ROUNDS, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            i < gameVM.currentRound - 1 ? AppTheme.accent.opacity(0.8) :
                            i == gameVM.currentRound - 1 ? AppTheme.accentLight :
                            Color.white.opacity(0.1)
                        )
                        .frame(width: i < gameVM.currentRound ? 20 : 8, height: 6)
                        .animation(.easeInOut(duration: 0.3), value: gameVM.currentRound)
                }
            }
            
            Spacer()
            
            // Round counter
            Text("\(gameVM.currentRound)/\(TOTAL_ROUNDS)")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(AppTheme.textTertiary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(AppTheme.bgPrimary.opacity(0.8))
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.05))
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    // MARK: - Question View
    private func questionView(_ question: QuestionModel) -> some View {
        VStack(spacing: 24) {
            // Category + answer progress
            HStack {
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
                
                Spacer()
                
                HStack(spacing: 6) {
                    ForEach(gameVM.players, id: \.id) { player in
                        let answered = gameVM.answers.contains(where: {
                            $0.player_id == player.id && $0.question_id == question.id
                        })
                        Circle()
                            .fill(answered ? AppTheme.green : Color.white.opacity(0.15))
                            .frame(width: 8, height: 8)
                            .shadow(color: answered ? AppTheme.green.opacity(0.5) : .clear, radius: 3)
                    }
                    Text("\(gameVM.answers.filter { $0.question_id == question.id }.count)/\(gameVM.players.count)")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textTertiary)
                        .padding(.leading, 4)
                }
            }
            
            // Question card
            VStack(alignment: .leading, spacing: 16) {
                Text(question.text)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.bgCard)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.3), radius: 10, y: 4)
            
            // Timer
            TimerView(
                fraction: gameVM.timerFraction,
                remaining: gameVM.timerRemaining
            )
            .padding(.bottom, 4)
            
            // Options
            VStack(spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { i, option in
                    OptionButtonView(
                        label: optionLabel(i),
                        text: option,
                        optionIndex: i,
                        question: question,
                        gameVM: gameVM
                    )
                }
            }
            
            // Answered state
            if let _ = gameVM.myAnswer {
                Text(gameVM.t.answerLocked)
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textTertiary)
                    .padding(.top, 8)
            }
        }
    }
    
    private func optionLabel(_ index: Int) -> String {
        ["A", "B", "C", "D"][index % 4]
    }
}

// MARK: - Option Button
struct OptionButtonView: View {
    let label: String
    let text: String
    let optionIndex: Int
    let question: QuestionModel
    @ObservedObject var gameVM: GameViewModel
    
    private var isSelected: Bool {
        gameVM.pendingAnswerIndex == optionIndex || gameVM.myAnswer?.selected_index == optionIndex
    }
    
    private var isDisabled: Bool {
        gameVM.myAnswer != nil || gameVM.timerExpired
    }
    
    private var optionColor: (idle: Color, borderIdle: Color, selected: Color, borderSelected: Color) {
        switch optionIndex {
        case 0: return (AppTheme.accent.opacity(0.07), AppTheme.accent.opacity(0.2), AppTheme.accent.opacity(0.22), AppTheme.accent)
        case 1: return (AppTheme.purple.opacity(0.07), AppTheme.purple.opacity(0.2), AppTheme.purple.opacity(0.22), AppTheme.purple)
        case 2: return (AppTheme.amber.opacity(0.07), AppTheme.amber.opacity(0.2), AppTheme.amber.opacity(0.22), AppTheme.amber)
        case 3: return (AppTheme.red.opacity(0.07), AppTheme.red.opacity(0.2), AppTheme.red.opacity(0.22), AppTheme.red)
        default: return (AppTheme.accent.opacity(0.07), AppTheme.accent.opacity(0.2), AppTheme.accent.opacity(0.22), AppTheme.accent)
        }
    }
    
    private var isCurrentlySubmitting: Bool {
        gameVM.isSubmittingAnswer && !isSelected && !isDisabled
    }
    
    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            gameVM.submitAnswer(index: optionIndex)
        }) {
            HStack(spacing: 16) {
                if isCurrentlySubmitting {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(0.7)
                        .tint(optionColor.borderSelected)
                        .frame(width: 36, height: 36)
                } else {
                    Text(label)
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(isSelected ? .white : optionColor.borderSelected)
                        .frame(width: 36, height: 36)
                        .background(isSelected ? optionColor.borderSelected : optionColor.idle)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isSelected ? optionColor.borderSelected : optionColor.borderSelected.opacity(0.27), lineWidth: 1)
                        )
                }
                
                Text(text)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(isDisabled && !isSelected ? Color.white.opacity(0.3) : Color.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                isSelected ? optionColor.selected :
                isDisabled ? Color.white.opacity(0.02) :
                optionColor.idle
            )
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? optionColor.borderSelected :
                        isDisabled ? Color.white.opacity(0.05) :
                        optionColor.borderIdle,
                        lineWidth: 1
                    )
            )
            .shadow(color: isSelected ? optionColor.borderSelected.opacity(0.25) : .clear, radius: 10)
            .scaleEffect(isSelected ? 1.01 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isSelected)
        }
        .disabled(isDisabled || isCurrentlySubmitting)
        .accessibilityLabel("\(label): \(text)")
        .accessibilityHint(isDisabled ? "Already answered" : "Tap to select this answer")
    }
}
