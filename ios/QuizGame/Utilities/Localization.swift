import Foundation

enum AppLanguage: String, CaseIterable {
    case en, de, fr, es, ar
    
    var label: String {
        switch self {
        case .en: return "English"
        case .de: return "Deutsch"
        case .fr: return "Français"
        case .es: return "Español"
        case .ar: return "العربية"
        }
    }
    
    var dir: String {
        self == .ar ? "rtl" : "ltr"
    }
}

struct Translations {
    let lang: String
    let label: String
    let dir: String
    let homeTitle: String
    let homeSubtitle: String
    let create: String
    let join: String
    let createGame: String
    let yourName: String
    let creating: String
    let joinGame: String
    let roomCode: String
    let joining: String
    let shareCode: String
    let players: String
    let host: String
    let startGame: String
    let waitingPlayers: String
    let waitingHost: String
    let answered: String
    let timeRemaining: String
    let correctAnswer: String
    let results: String
    let timeOut: String
    let you: String
    let pts: String
    let `continue`: String
    let nextRound: String
    let gameOver: String
    let finalResults: String
    let playAgain: String
    let leaveRoom: String
    let waitingNewGame: String
    let loading: String
    let gameNotFound: String
    let goHome: String
    let loadingResults: String
    let round: String
    let of: String
    let settings: String
    let language: String
    let failedCreateGame: String
    let failedCreatePlayer: String
    let somethingWentWrong: String
    let gameAlreadyStarted: String
    let gameFull: String
    let nameTaken: String
    let failedJoin: String
    let needPlayers: String
    let failedQuestions: String
    let failedStart: String
    let settingsTitle: String
    let settingsSubtitle: String
    let selectLanguage: String
    let copyCode: String
    let copied: String
    let medal1st: String
    let medal2nd: String
    let medal3rd: String
    let answerLocked: String
    let optionalSlot: String
    let others: String
    let connectionLost: String
}

func translations(for lang: AppLanguage) -> Translations {
    switch lang {
    case .en: return enTranslations
    case .de: return deTranslations
    case .fr: return frTranslations
    case .es: return esTranslations
    case .ar: return arTranslations
    }
}

let enTranslations = Translations(
    lang: "en", label: "English", dir: "ltr",
    homeTitle: "Quiz Game",
    homeSubtitle: "Hard trivia. 7 rounds. 2\u{2013}4 players.",
    create: "Create", join: "Join",
    createGame: "Create a Game", yourName: "Your name", creating: "Creating\u{2026}",
    joinGame: "Join a Game", roomCode: "Room code", joining: "Joining\u{2026}",
    shareCode: "Share this code with your friends",
    players: "Players", host: "Host", startGame: "Start Game",
    waitingPlayers: "Waiting for players", waitingHost: "Waiting for host to start the game\u{2026}",
    answered: "answered", timeRemaining: "Time remaining",
    correctAnswer: "Correct answer:", results: "Results", timeOut: "Time out",
    you: "(you)", pts: "pts", continue: "Continue",
    nextRound: "Next round in {n}s\u{2026}",
    gameOver: "Game Over", finalResults: "Final Results",
    playAgain: "Play Again", leaveRoom: "Leave Room",
    waitingNewGame: "Waiting for host to start a new game\u{2026}",
    loading: "Loading game\u{2026}", gameNotFound: "Game not found",
    goHome: "Go Home", loadingResults: "Loading results\u{2026}",
    round: "Round", of: "of",
    settings: "Settings", language: "Language",
    failedCreateGame: "Failed to create game",
    failedCreatePlayer: "Failed to create player",
    somethingWentWrong: "Something went wrong",
    gameAlreadyStarted: "Game has already started",
    gameFull: "Game is full", nameTaken: "Name already taken",
    failedJoin: "Failed to join", needPlayers: "Need at least 2 players",
    failedQuestions: "Failed to generate questions",
    failedStart: "Failed to start game",
    settingsTitle: "Settings", settingsSubtitle: "Customize your game experience",
    selectLanguage: "Select Language",
    copyCode: "Copy code", copied: "Copied!",
    medal1st: "1st", medal2nd: "2nd", medal3rd: "3rd",
    answerLocked: "Answer locked in — waiting for others\u{2026}",
    optionalSlot: "Optional slot",
    others: "others",
    connectionLost: "Connection lost — trying to reconnect\u{2026}"
)

let deTranslations = Translations(
    lang: "de", label: "Deutsch", dir: "ltr",
    homeTitle: "Quiz-Spiel",
    homeSubtitle: "Schwierige Fragen. 7 Runden. 2\u{2013}4 Spieler.",
    create: "Erstellen", join: "Beitreten",
    createGame: "Spiel erstellen", yourName: "Dein Name", creating: "Erstelle\u{2026}",
    joinGame: "Spiel beitreten", roomCode: "Raumcode", joining: "Trete bei\u{2026}",
    shareCode: "Teile diesen Code mit deinen Freunden",
    players: "Spieler", host: "Gastgeber", startGame: "Spiel starten",
    waitingPlayers: "Warte auf Spieler", waitingHost: "Warte auf Gastgeber\u{2026}",
    answered: "beantwortet", timeRemaining: "Verbleibende Zeit",
    correctAnswer: "Richtige Antwort:", results: "Ergebnisse", timeOut: "Zeit abgelaufen",
    you: "(du)", pts: "Pkt.", continue: "Weiter",
    nextRound: "Nächste Runde in {n}s\u{2026}",
    gameOver: "Spiel vorbei", finalResults: "Endergebnisse",
    playAgain: "Nochmal spielen", leaveRoom: "Raum verlassen",
    waitingNewGame: "Warte auf Gastgeber\u{2026}",
    loading: "Lade Spiel\u{2026}", gameNotFound: "Spiel nicht gefunden",
    goHome: "Zurück", loadingResults: "Lade Ergebnisse\u{2026}",
    round: "Runde", of: "von",
    settings: "Einstellungen", language: "Sprache",
    failedCreateGame: "Spiel konnte nicht erstellt werden",
    failedCreatePlayer: "Spieler konnte nicht erstellt werden",
    somethingWentWrong: "Etwas ist schiefgelaufen",
    gameAlreadyStarted: "Spiel hat bereits begonnen",
    gameFull: "Spiel ist voll", nameTaken: "Name bereits vergeben",
    failedJoin: "Beitritt fehlgeschlagen", needPlayers: "Mindestens 2 Spieler erforderlich",
    failedQuestions: "Fragen konnten nicht generiert werden",
    failedStart: "Spielstart fehlgeschlagen",
    settingsTitle: "Einstellungen", settingsSubtitle: "Passe dein Spielerlebnis an",
    selectLanguage: "Sprache auswählen",
    copyCode: "Code kopieren", copied: "Kopiert!",
    medal1st: "1.", medal2nd: "2.", medal3rd: "3.",
    answerLocked: "Antwort gesperrt — warte auf andere\u{2026}",
    optionalSlot: "Optionaler Platz",
    others: "andere",
    connectionLost: "Verbindung verloren — versuche erneut zu verbinden\u{2026}"
)

let frTranslations = Translations(
    lang: "fr", label: "Français", dir: "ltr",
    homeTitle: "Quiz Game",
    homeSubtitle: "Questions difficiles. 7 rounds. 2\u{2013}4 joueurs.",
    create: "Créer", join: "Rejoindre",
    createGame: "Créer une partie", yourName: "Ton nom", creating: "Création\u{2026}",
    joinGame: "Rejoindre une partie", roomCode: "Code de la salle", joining: "Connexion\u{2026}",
    shareCode: "Partage ce code avec tes amis",
    players: "Joueurs", host: "Hôte", startGame: "Commencer",
    waitingPlayers: "Attente de joueurs", waitingHost: "Attente de l'hôte\u{2026}",
    answered: "répondu", timeRemaining: "Temps restant",
    correctAnswer: "Bonne réponse :", results: "Résultats", timeOut: "Temps écoulé",
    you: "(toi)", pts: "pts", continue: "Continuer",
    nextRound: "Prochain round dans {n}s\u{2026}",
    gameOver: "Partie terminée", finalResults: "Résultats finaux",
    playAgain: "Rejouer", leaveRoom: "Quitter",
    waitingNewGame: "Attente de l'hôte\u{2026}",
    loading: "Chargement\u{2026}", gameNotFound: "Partie introuvable",
    goHome: "Accueil", loadingResults: "Chargement des résultats\u{2026}",
    round: "Round", of: "sur",
    settings: "Paramètres", language: "Langue",
    failedCreateGame: "Échec de la création", failedCreatePlayer: "Échec de création du joueur",
    somethingWentWrong: "Quelque chose s'est mal passé",
    gameAlreadyStarted: "La partie a déjà commencé", gameFull: "Partie complète",
    nameTaken: "Nom déjà pris", failedJoin: "Échec de la connexion",
    needPlayers: "Au moins 2 joueurs requis",
    failedQuestions: "Échec de génération des questions", failedStart: "Échec du démarrage",
    settingsTitle: "Paramètres", settingsSubtitle: "Personnalise ton expérience",
    selectLanguage: "Choisir la langue",
    copyCode: "Copier", copied: "Copié !",
    medal1st: "1er", medal2nd: "2e", medal3rd: "3e",
    answerLocked: "Réponse verrouillée — attente des autres\u{2026}",
    optionalSlot: "Emplacement optionnel",
    others: "autres",
    connectionLost: "Connexion perdue — tentative de reconnexion\u{2026}"
)

let esTranslations = Translations(
    lang: "es", label: "Español", dir: "ltr",
    homeTitle: "Quiz Game",
    homeSubtitle: "Preguntas difíciles. 7 rondas. 2\u{2013}4 jugadores.",
    create: "Crear", join: "Unirse",
    createGame: "Crear partida", yourName: "Tu nombre", creating: "Creando\u{2026}",
    joinGame: "Unirse a partida", roomCode: "Código de sala", joining: "Entrando\u{2026}",
    shareCode: "Comparte este código con tus amigos",
    players: "Jugadores", host: "Anfitrión", startGame: "Empezar",
    waitingPlayers: "Esperando jugadores", waitingHost: "Esperando al anfitrión\u{2026}",
    answered: "respondió", timeRemaining: "Tiempo restante",
    correctAnswer: "Respuesta correcta:", results: "Resultados", timeOut: "Sin tiempo",
    you: "(tú)", pts: "pts", continue: "Continuar",
    nextRound: "Siguiente ronda en {n}s\u{2026}",
    gameOver: "Juego terminado", finalResults: "Resultados finales",
    playAgain: "Jugar de nuevo", leaveRoom: "Salir",
    waitingNewGame: "Esperando al anfitrión\u{2026}",
    loading: "Cargando\u{2026}", gameNotFound: "Juego no encontrado",
    goHome: "Inicio", loadingResults: "Cargando resultados\u{2026}",
    round: "Ronda", of: "de",
    settings: "Ajustes", language: "Idioma",
    failedCreateGame: "Error al crear", failedCreatePlayer: "Error al crear jugador",
    somethingWentWrong: "Algo salió mal",
    gameAlreadyStarted: "El juego ya comenzó", gameFull: "Juego lleno",
    nameTaken: "Nombre ya usado", failedJoin: "Error al unirse",
    needPlayers: "Se necesitan al menos 2 jugadores",
    failedQuestions: "Error al generar preguntas", failedStart: "Error al iniciar",
    settingsTitle: "Ajustes", settingsSubtitle: "Personaliza tu experiencia",
    selectLanguage: "Seleccionar idioma",
    copyCode: "Copiar", copied: "¡Copiado!",
    medal1st: "1ro", medal2nd: "2do", medal3rd: "3ro",
    answerLocked: "Respuesta bloqueada — esperando a los demás\u{2026}",
    optionalSlot: "Espacio opcional",
    others: "otros",
    connectionLost: "Conexión perdida — intentando reconectar\u{2026}"
)

let arTranslations = Translations(
    lang: "ar", label: "العربية", dir: "rtl",
    homeTitle: "لعبة الأسئلة",
    homeSubtitle: "أسئلة صعبة. 7 جولات. 2\u{2013}4 لاعبين.",
    create: "إنشاء", join: "انضمام",
    createGame: "إنشاء لعبة", yourName: "اسمك", creating: "جارٍ الإنشاء\u{2026}",
    joinGame: "انضمام إلى لعبة", roomCode: "رمز الغرفة", joining: "جارٍ الانضمام\u{2026}",
    shareCode: "شارك هذا الرمز مع أصدقائك",
    players: "اللاعبون", host: "المضيف", startGame: "بدء اللعبة",
    waitingPlayers: "انتظار اللاعبين", waitingHost: "انتظار المضيف لبدء اللعبة\u{2026}",
    answered: "أجاب", timeRemaining: "الوقت المتبقي",
    correctAnswer: "الإجابة الصحيحة:", results: "النتائج", timeOut: "انتهى الوقت",
    you: "(أنت)", pts: "نقطة", continue: "متابعة",
    nextRound: "الجولة القادمة بعد {n}ث\u{2026}",
    gameOver: "انتهت اللعبة", finalResults: "النتائج النهائية",
    playAgain: "العب مرة أخرى", leaveRoom: "غادر الغرفة",
    waitingNewGame: "انتظار المضيف لبدء لعبة جديدة\u{2026}",
    loading: "جارٍ التحميل\u{2026}", gameNotFound: "لم يتم العثور على اللعبة",
    goHome: "الصفحة الرئيسية", loadingResults: "جارٍ تحميل النتائج\u{2026}",
    round: "الجولة", of: "من",
    settings: "الإعدادات", language: "اللغة",
    failedCreateGame: "فشل في إنشاء اللعبة",
    failedCreatePlayer: "فشل في إنشاء اللاعب",
    somethingWentWrong: "حدث خطأ ما",
    gameAlreadyStarted: "اللعبة قد بدأت بالفعل",
    gameFull: "اللعبة ممتلئة", nameTaken: "الاسم مستخدم بالفعل",
    failedJoin: "فشل في الانضمام", needPlayers: "يلزم لاعبين على الأقل",
    failedQuestions: "فشل في توليد الأسئلة",
    failedStart: "فشل في بدء اللعبة",
    settingsTitle: "الإعدادات", settingsSubtitle: "خصص تجربة اللعب الخاصة بك",
    selectLanguage: "اختر اللغة",
    copyCode: "نسخ الرمز", copied: "تم النسخ!",
    medal1st: "الأول", medal2nd: "الثاني", medal3rd: "الثالث",
    answerLocked: "تم تأمين الإجابة — انتظار الآخرين\u{2026}",
    optionalSlot: "مقعد اختياري",
    others: "آخرون",
    connectionLost: "انقطع الاتصال — جاري إعادة الاتصال\u{2026}"
)
