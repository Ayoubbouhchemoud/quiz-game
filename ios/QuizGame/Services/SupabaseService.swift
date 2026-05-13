import Foundation
import Supabase

final class SupabaseService {
    static let shared = SupabaseService()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: SUPABASE_URL)!,
            supabaseKey: SUPABASE_ANON_KEY
        )
    }

    // MARK: - Game Operations

    func fetchGame(code: String) async throws -> GameModel? {
        let response = try await client
            .from("games")
            .select()
            .eq("code", value: code)
            .single()
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func fetchGame(id: String) async throws -> GameModel? {
        let response = try await client
            .from("games")
            .select()
            .eq("id", value: id)
            .single()
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func fetchPlayers(gameId: String) async throws -> [PlayerModel] {
        let response = try await client
            .from("players")
            .select()
            .eq("game_id", value: gameId)
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func fetchQuestions(gameId: String) async throws -> [QuestionModel] {
        let response = try await client
            .from("questions")
            .select()
            .eq("game_id", value: gameId)
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func fetchAnswers(questionIds: [String]) async throws -> [AnswerModel] {
        let response = try await client
            .from("answers")
            .select()
            .in("question_id", values: questionIds)
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func createGame(code: String) async throws -> GameModel? {
        let response = try await client
            .from("games")
            .insert(["code": code, "status": "waiting", "current_round": 0])
            .select()
            .single()
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func createPlayer(gameId: String, name: String, isHost: Bool) async throws -> PlayerModel? {
        let response = try await client
            .from("players")
            .insert([
                "game_id": gameId,
                "name": name,
                "is_host": isHost,
                "score": 0
            ])
            .select()
            .single()
            .execute()
        return try response.decoded(using: JSONDecoder())
    }

    func insertQuestions(_ questions: [QuestionInsert]) async throws {
        let _ = try await client
            .from("questions")
            .insert(questions)
            .execute()
    }

    func updateGame(id: String, data: [String: Any]) async throws {
        let _ = try await client
            .from("games")
            .update(data)
            .eq("id", value: id)
            .execute()
    }

    func submitAnswer(questionId: String, playerId: String, selectedIndex: Int, timeTakenMs: Int) async throws {
        let _ = try await client
            .from("answers")
            .insert([
                "question_id": questionId,
                "player_id": playerId,
                "selected_index": selectedIndex,
                "time_taken_ms": timeTakenMs
            ])
            .execute()
    }

    // Fetch the current score then set score + increment to avoid invalid JSON increment syntax.
    func scorePlayer(playerId: String, increment: Int = 10) async throws {
        struct ScoreRow: Decodable { let score: Int }

        let fetchResponse = try await client
            .from("players")
            .select("score")
            .eq("id", value: playerId)
            .single()
            .execute()

        let row: ScoreRow = try fetchResponse.decoded(using: JSONDecoder())

        let _ = try await client
            .from("players")
            .update(["score": row.score + increment])
            .eq("id", value: playerId)
            .execute()
    }

    func checkExistingCode(_ code: String) async throws -> Bool {
        let response = try await client
            .from("games")
            .select("id")
            .eq("code", value: code)
            .single()
            .execute()
        return response.status == 200
    }
}
