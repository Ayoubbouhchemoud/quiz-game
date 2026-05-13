import Foundation
import SwiftUI

// MARK: - Game Types
enum GameStatus: String, Codable {
    case waiting, playing, showing_answer, results
}

struct GameModel: Codable, Identifiable {
    let id: String
    let code: String
    let host_player_id: String?
    var status: GameStatus
    var current_round: Int
    var round_started_at: String?
    let created_at: String
}

struct PlayerModel: Codable, Identifiable {
    let id: String
    let game_id: String
    var name: String
    var score: Int
    var is_host: Bool
    let joined_at: String
}

struct QuestionModel: Codable, Identifiable {
    let id: String
    let game_id: String
    let round_number: Int
    let text: String
    let options: [String]
    let correct_index: Int
    let category: String
}

struct AnswerModel: Codable, Identifiable {
    let id: String
    let question_id: String
    let player_id: String
    let selected_index: Int
    let time_taken_ms: Int
    let created_at: String
}

struct StoredPlayer: Codable {
    let id: String
    let gameId: String
    let name: String
    let isHost: Bool
}

// MARK: - Local Question
struct RawQuestion {
    let text: String
    let options: [String]
    let correctIndex: Int
    let category: String
}

// MARK: - Supabase Insert Payload
struct QuestionInsert: Encodable {
    let game_id: String
    let round_number: Int
    let text: String
    let options: [String]
    let correct_index: Int
    let category: String
}

// MARK: - Player Colors
struct PlayerColorSet {
    let bg: Color
    let border: Color
    let text: Color
    let dot: Color
}

let PLAYER_COLORS: [PlayerColorSet] = [
    PlayerColorSet(bg: Color(red: 99/255, green: 102/255, blue: 241/255).opacity(0.25),
                border: Color(red: 99/255, green: 102/255, blue: 241/255).opacity(0.5),
                text: Color(red: 129/255, green: 140/255, blue: 248/255),
                dot: Color(red: 99/255, green: 102/255, blue: 241/255)),
    PlayerColorSet(bg: Color(red: 139/255, green: 92/255, blue: 246/255).opacity(0.25),
                border: Color(red: 139/255, green: 92/255, blue: 246/255).opacity(0.5),
                text: Color(red: 167/255, green: 139/255, blue: 250/255),
                dot: Color(red: 139/255, green: 92/255, blue: 246/255)),
    PlayerColorSet(bg: Color(red: 16/255, green: 185/255, blue: 129/255).opacity(0.25),
                border: Color(red: 16/255, green: 185/255, blue: 129/255).opacity(0.5),
                text: Color(red: 52/255, green: 211/255, blue: 153/255),
                dot: Color(red: 16/255, green: 185/255, blue: 129/255)),
    PlayerColorSet(bg: Color(red: 245/255, green: 158/255, blue: 11/255).opacity(0.25),
                border: Color(red: 245/255, green: 158/255, blue: 11/255).opacity(0.5),
                text: Color(red: 251/255, green: 191/255, blue: 36/255),
                dot: Color(red: 245/255, green: 158/255, blue: 11/255)),
]
