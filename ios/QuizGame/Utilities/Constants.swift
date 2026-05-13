import Foundation

let TOTAL_ROUNDS = 7
let ROUND_TIME_SECONDS = 20
let REVEAL_TIME_SECONDS = 5
let MIN_PLAYERS = 2
let MAX_PLAYERS = 4
let COOLDOWN_MS: Double = 60 * 24 * 60 * 60 * 1000

let STORAGE_KEY_PLAYER = "quiz_player"
let STORAGE_KEY_LANGUAGE = "quiz_language"
let STORAGE_KEY_COOLDOWN = "quiz_question_cooldown"

let SUPABASE_URL = "https://bbuqjfuikqseixpckvoa.supabase.co"
let SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJidXFqZnVpa3FzZWl4cGNrdm9hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg1Nzk3NDIsImV4cCI6MjA5NDE1NTc0Mn0.yu4p3BfVO1TcucEGmnEIL0-vMB63rF_7j52W0UzZX6Q"

// Test ad unit IDs
let TEST_BANNER_AD_ID = "ca-app-pub-3940256099942544/6300978111"
let TEST_INTERSTITIAL_AD_ID = "ca-app-pub-3940256099942544/1033173712"
