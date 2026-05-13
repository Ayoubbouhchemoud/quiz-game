import Foundation
import Combine
import SwiftUI
@_spi(Experimental) import Supabase

@MainActor
class GameViewModel: ObservableObject {
    // Published state
    @Published var game: GameModel?
    @Published var players: [PlayerModel] = []
    @Published var questions: [QuestionModel] = []
    @Published var answers: [AnswerModel] = [] {
        didSet {
            if myAnswer != nil { pendingAnswerIndex = nil }
        }
    }
    @Published var currentPlayer: StoredPlayer?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var gameCode: String?
    @Published var currentRound = 0
    @Published var gameStatus: GameStatus = .waiting
    @Published var timerRemaining = 0
    @Published var timerFraction: Double = 1.0
    @Published var timerExpired = false
    @Published var revealCountdown = REVEAL_TIME_SECONDS
    @Published var navigateToResults = false
    @Published var navigateToHome = false
    @Published var navigateToGame = false
    @Published var isSubmittingAnswer = false
    @Published var pendingAnswerIndex: Int?
    @Published var connectionError = false

    // Computed
    var isHost: Bool { currentPlayer?.isHost ?? false }
    var currentQuestion: QuestionModel? {
        guard gameStatus == .playing || gameStatus == .showing_answer else { return nil }
        return questions.first { $0.round_number == currentRound }
    }
    var myAnswer: AnswerModel? {
        guard let pid = currentPlayer?.id, let q = currentQuestion else { return nil }
        return answers.first { $0.player_id == pid && $0.question_id == q.id }
    }
    var t: Translations {
        translations(for: currentLang)
    }

    private var currentLang: AppLanguage {
        let raw = UserDefaults.standard.string(forKey: STORAGE_KEY_LANGUAGE) ?? "en"
        return AppLanguage(rawValue: raw) ?? .en
    }

    private var timerTask: Task<Void, Never>?
    private var revealTimerTask: Task<Void, Never>?
    private var channel: RealtimeChannel?

    // MARK: - Setup
    func restoreSession() {
        if let data = UserDefaults.standard.data(forKey: STORAGE_KEY_PLAYER),
           let stored = try? JSONDecoder().decode(StoredPlayer.self, from: data) {
            currentPlayer = stored
        }
    }

    func setLanguage(_ lang: AppLanguage) {
        UserDefaults.standard.set(lang.rawValue, forKey: STORAGE_KEY_LANGUAGE)
        objectWillChange.send()
    }

    // MARK: - Game Operations
    func createGame(name: String) async throws {
        isLoading = true
        errorMessage = nil

        let code = generateRoomCode()
        let existing = try? await SupabaseService.shared.checkExistingCode(code)
        if existing == true {
            try await createGame(name: name)
            return
        }

        guard let newGame = try await SupabaseService.shared.createGame(code: code) else {
            errorMessage = t.failedCreateGame
            isLoading = false
            return
        }

        guard let player = try await SupabaseService.shared.createPlayer(gameId: newGame.id, name: name, isHost: true) else {
            errorMessage = t.failedCreatePlayer
            isLoading = false
            return
        }

        let stored = StoredPlayer(id: player.id, gameId: newGame.id, name: name, isHost: true)
        saveStoredPlayer(stored)
        currentPlayer = stored
        gameCode = code
        game = newGame
        currentRound = 0
        gameStatus = .waiting
        isLoading = false

        navigateToGame = true
        subscribeToGame(id: newGame.id)
        await refreshGameData(id: newGame.id)
    }

    func joinGame(code: String, name: String) async throws {
        isLoading = true
        errorMessage = nil

        let existingGame: GameModel
        do {
            guard let g = try await SupabaseService.shared.fetchGame(code: code) else {
                errorMessage = t.gameNotFound
                isLoading = false
                return
            }
            existingGame = g
        } catch {
            errorMessage = t.somethingWentWrong
            isLoading = false
            throw error
        }

        guard existingGame.status == .waiting else {
            errorMessage = t.gameAlreadyStarted
            isLoading = false
            return
        }

        // Validate player count and name uniqueness before creating the player record.
        let currentPlayers = (try? await SupabaseService.shared.fetchPlayers(gameId: existingGame.id)) ?? []
        if currentPlayers.count >= MAX_PLAYERS {
            errorMessage = t.gameFull
            isLoading = false
            return
        }
        if currentPlayers.contains(where: { $0.name.lowercased() == name.lowercased() }) {
            errorMessage = t.nameTaken
            isLoading = false
            return
        }

        guard let player = try await SupabaseService.shared.createPlayer(gameId: existingGame.id, name: name, isHost: false) else {
            errorMessage = t.failedJoin
            isLoading = false
            return
        }

        let stored = StoredPlayer(id: player.id, gameId: existingGame.id, name: name, isHost: false)
        saveStoredPlayer(stored)
        currentPlayer = stored
        gameCode = code
        game = existingGame
        currentRound = 0
        gameStatus = .waiting
        isLoading = false

        navigateToGame = true
        subscribeToGame(id: existingGame.id)
        await refreshGameData(id: existingGame.id)
    }

    func startGame() {
        guard let game = game, isHost else { return }
        guard players.count >= MIN_PLAYERS else { return }

        Task {
            do {
                let picked = shuffledQuestions(count: TOTAL_ROUNDS, lang: currentLang.rawValue)
                let questionsToInsert = picked.enumerated().map { i, q in
                    QuestionInsert(
                        game_id: game.id,
                        round_number: i + 1,
                        text: q.text,
                        options: q.options,
                        correct_index: q.correctIndex,
                        category: q.category
                    )
                }

                try await SupabaseService.shared.insertQuestions(questionsToInsert)
                try await SupabaseService.shared.updateGame(id: game.id, data: [
                    "status": "playing",
                    "current_round": 1,
                    "round_started_at": ISO8601DateFormatter().string(from: Date()),
                    "host_player_id": currentPlayer?.id ?? ""
                ])
            } catch {
                errorMessage = t.failedStart
            }
        }
    }

    func submitAnswer(index: Int) {
        guard let game = game, let q = currentQuestion, let player = currentPlayer else { return }

        let alreadyAnswered = answers.contains(where: {
            $0.player_id == player.id && $0.question_id == q.id
        })
        guard !alreadyAnswered else { return }

        let roundStart = game.round_started_at.flatMap { ISO8601DateFormatter().date(from: $0) } ?? Date()
        let timeTakenMs = min(Int(Date().timeIntervalSince(roundStart) * 1000), 20000)

        pendingAnswerIndex = index
        isSubmittingAnswer = true
        Task {
            do {
                try await SupabaseService.shared.submitAnswer(
                    questionId: q.id,
                    playerId: player.id,
                    selectedIndex: index,
                    timeTakenMs: max(0, timeTakenMs)
                )
            } catch {
                print("Submit answer failed: \(error)")
                errorMessage = t.somethingWentWrong
            }
            isSubmittingAnswer = false
        }
    }

    func advanceRound() {
        guard isHost, let game = game else { return }

        Task {
            do {
                guard let freshGame = try await SupabaseService.shared.fetchGame(id: game.id) else { return }
                let status = freshGame.status

                if status == .playing {
                    try await SupabaseService.shared.updateGame(id: game.id, data: ["status": "showing_answer"])
                } else if status == .showing_answer {
                    let finishedRound = freshGame.current_round

                    if let q = questions.first(where: { $0.round_number == finishedRound }) {
                        let roundAnswers = answers.filter { $0.question_id == q.id }
                        for answer in roundAnswers where answer.selected_index == q.correct_index {
                            try await SupabaseService.shared.scorePlayer(playerId: answer.player_id)
                        }
                    }

                    if finishedRound >= TOTAL_ROUNDS {
                        try await SupabaseService.shared.updateGame(id: game.id, data: ["status": "results"])
                    } else {
                        try await SupabaseService.shared.updateGame(id: game.id, data: [
                            "status": "playing",
                            "current_round": finishedRound + 1,
                            "round_started_at": ISO8601DateFormatter().string(from: Date())
                        ])
                    }
                }
            } catch {
                print("Advance round failed: \(error)")
            }
        }
    }

    func playAgain() {
        guard let currentPlayer = currentPlayer else { return }

        cleanupCurrentGame()

        Task {
            do {
                let code = generateRoomCode()
                let existing = try? await SupabaseService.shared.checkExistingCode(code)
                if existing == true {
                    playAgain()
                    return
                }

                guard let newGame = try await SupabaseService.shared.createGame(code: code) else { return }
                guard let player = try await SupabaseService.shared.createPlayer(gameId: newGame.id, name: currentPlayer.name, isHost: true) else { return }

                let stored = StoredPlayer(id: player.id, gameId: newGame.id, name: currentPlayer.name, isHost: true)
                saveStoredPlayer(stored)
                self.currentPlayer = stored
                self.game = newGame
                self.gameCode = code
                self.players = []
                self.questions = []
                self.answers = []
                self.currentRound = 0
                self.gameStatus = .waiting
                self.navigateToGame = true

                subscribeToGame(id: newGame.id)
            }
        }
    }

    func leaveRoom() {
        clearStoredPlayer()
        cleanupCurrentGame()
        navigateToHome = true
    }

    // MARK: - Subscriptions
    private func subscribeToGame(id: String) {
        let channel = SupabaseService.shared.client.channel("game:\(id)")

        channel.onPostgresChange(any: true, table: "games", filter: "id=eq.\(id)") { [weak self] change in
            guard let self = self else { return }
            Task { @MainActor in
                guard case let .update(new) = change else { return }

                func applyGame(_ game: GameModel) {
                    self.game = game
                    self.currentRound = game.current_round
                    self.gameStatus = game.status
                    if game.status == .playing { self.startTimer() }
                    else if game.status == .showing_answer { self.startRevealTimer() }
                    else if game.status == .results { self.navigateToResults = true }
                }

                // Attempt inline decode from the realtime payload.
                // If the SDK provides [String: Any] this works directly; otherwise fall back
                // to a REST fetch so game state is always kept consistent.
                if let data = new as? [String: Any],
                   let jsonData = try? JSONSerialization.data(withJSONObject: data),
                   let game = try? JSONDecoder().decode(GameModel.self, from: jsonData) {
                    applyGame(game)
                } else if let game = try? await SupabaseService.shared.fetchGame(id: id) {
                    applyGame(game)
                }
            }
        }

        channel.onPostgresChange(any: true, table: "players", filter: "game_id=eq.\(id)") { [weak self] _ in
            Task { @MainActor in
                self?.players = (try? await SupabaseService.shared.fetchPlayers(gameId: id)) ?? []
            }
        }

        channel.onPostgresChange(event: "INSERT", table: "questions", filter: "game_id=eq.\(id)") { [weak self] change in
            guard let self = self, case let .insert(new) = change, let data = new as? [String: Any] else { return }
            Task { @MainActor in
                if let jsonData = try? JSONSerialization.data(withJSONObject: data),
                   let q = try? JSONDecoder().decode(QuestionModel.self, from: jsonData) {
                    self.questions.append(q)
                } else {
                    // Fallback: re-fetch all questions for this game
                    self.questions = (try? await SupabaseService.shared.fetchQuestions(gameId: id)) ?? self.questions
                }
            }
        }

        channel.onPostgresChange(event: "INSERT", table: "answers", filter: nil) { [weak self] change in
            guard let self = self, case let .insert(new) = change, let data = new as? [String: Any] else { return }
            Task { @MainActor in
                if let jsonData = try? JSONSerialization.data(withJSONObject: data),
                   let a = try? JSONDecoder().decode(AnswerModel.self, from: jsonData),
                   !self.answers.contains(where: { $0.id == a.id }) {
                    self.answers.append(a)
                }
            }
        }

        channel.onStatusChanged { [weak self] status in
            Task { @MainActor in
                self?.connectionError = (status == .disconnected || status == .error)
            }
        }

        channel.subscribe()
        self.channel = channel
    }

    // MARK: - Data Refresh
    private func refreshGameData(id: String) async {
        if let players = try? await SupabaseService.shared.fetchPlayers(gameId: id) {
            self.players = players
        }
        if let qs = try? await SupabaseService.shared.fetchQuestions(gameId: id) {
            self.questions = qs
            let qIds = qs.map { $0.id }
            if !qIds.isEmpty, let ans = try? await SupabaseService.shared.fetchAnswers(questionIds: qIds) {
                self.answers = ans
            }
        }
    }

    // MARK: - Timers
    private func startTimer() {
        stopTimers()
        pendingAnswerIndex = nil

        // Offset the countdown from the server's round_started_at so all clients stay in sync
        // regardless of when they received the realtime event.
        let startSeconds: Int
        if let startedAtStr = game?.round_started_at,
           let startDate = ISO8601DateFormatter().date(from: startedAtStr) {
            let elapsed = Int(Date().timeIntervalSince(startDate))
            startSeconds = max(0, ROUND_TIME_SECONDS - elapsed)
        } else {
            startSeconds = ROUND_TIME_SECONDS
        }

        timerTask = Task { @MainActor in
            var remaining = startSeconds
            self.timerRemaining = remaining
            self.timerFraction = Double(remaining) / Double(ROUND_TIME_SECONDS)
            self.timerExpired = false

            while remaining > 0 && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                remaining -= 1
                self.timerRemaining = remaining
                self.timerFraction = Double(remaining) / Double(ROUND_TIME_SECONDS)
            }

            if !Task.isCancelled {
                self.timerExpired = true
            }
        }
    }

    private func startRevealTimer() {
        stopTimers()
        pendingAnswerIndex = nil
        revealCountdown = REVEAL_TIME_SECONDS
        revealTimerTask = Task { @MainActor in
            var remaining = REVEAL_TIME_SECONDS
            while remaining > 0 && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                remaining -= 1
                self.revealCountdown = remaining
            }

            if !Task.isCancelled && isHost {
                advanceRound()
            }
        }
    }

    private func stopTimers() {
        timerTask?.cancel()
        timerTask = nil
        revealTimerTask?.cancel()
        revealTimerTask = nil
    }

    // MARK: - Persistence
    private func saveStoredPlayer(_ player: StoredPlayer) {
        if let data = try? JSONEncoder().encode(player) {
            UserDefaults.standard.set(data, forKey: STORAGE_KEY_PLAYER)
        }
    }

    private func clearStoredPlayer() {
        UserDefaults.standard.removeObject(forKey: STORAGE_KEY_PLAYER)
    }

    func cleanupCurrentGame() {
        stopTimers()
        channel?.unsubscribe()
        channel = nil
    }

    deinit {
        cleanupCurrentGame()
    }
}
