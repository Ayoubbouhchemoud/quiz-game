import Foundation

func shuffledQuestions(count: Int = TOTAL_ROUNDS, lang: String = "en") -> [RawQuestion] {
    let pool = rawQuestions(for: lang)
    let now = Date().timeIntervalSince1970 * 1000
    var cooldown = getCooldownMap()

    let available = pool.filter { q in
        if let lastUsed = cooldown[q.text] {
            return (now - lastUsed) > COOLDOWN_MS
        }
        return true
    }

    let source = available.count >= count ? available : pool
    let shuffled = source.shuffled()
    let picked = Array(shuffled.prefix(count))

    for q in picked {
        cooldown[q.text] = now
    }
    saveCooldownMap(cooldown)

    return picked
}

func generateRoomCode() -> String {
    let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    return String((0..<6).map { _ in chars.randomElement()! })
}

private func getCooldownMap() -> [String: Double] {
    UserDefaults.standard.dictionary(forKey: STORAGE_KEY_COOLDOWN) as? [String: Double] ?? [:]
}

private func saveCooldownMap(_ map: [String: Double]) {
    UserDefaults.standard.set(map, forKey: STORAGE_KEY_COOLDOWN)
}

private func rawQuestions(for lang: String) -> [RawQuestion] {
    switch AppLanguage(rawValue: lang) ?? .en {
    case .de: return deQuestions
    case .fr: return frQuestions
    case .es: return esQuestions
    case .ar: return arQuestions
    case .en: return enQuestions
    }
}

// MARK: - English

private let enQuestions: [RawQuestion] = [
    RawQuestion(text: "Which country has the most official languages?", options: ["India", "South Africa", "Bolivia", "Switzerland"], correctIndex: 2, category: "Geography"),
    RawQuestion(text: "What year was the first-ever written constitution adopted?", options: ["1215", "1639", "1776", "1789"], correctIndex: 1, category: "History"),
    RawQuestion(text: "Which novel is written entirely in the second person?", options: ["If on a winter's night a traveler", "Bright Lights, Big City", "The Night Circus", "House of Leaves"], correctIndex: 1, category: "Literature"),
    RawQuestion(text: "In which language does the word \"saudade\" have no direct English translation?", options: ["Spanish", "Italian", "Portuguese", "Romanian"], correctIndex: 2, category: "Language"),
    RawQuestion(text: "Which artist sold a banana taped to a wall for $120,000?", options: ["Damien Hirst", "Banksy", "Maurizio Cattelan", "Jeff Koons"], correctIndex: 2, category: "Art"),
    RawQuestion(text: "What is the longest-running Broadway show in history?", options: ["The Phantom of the Opera", "Chicago", "The Lion King", "Wicked"], correctIndex: 2, category: "Pop Culture"),
    RawQuestion(text: "Which invention predates the other?", options: ["Printing press predates compass", "Compass predates printing press", "Both appeared the same century", "Neither — both are from ancient China but the compass is older"], correctIndex: 1, category: "History"),
    RawQuestion(text: "What does the HTTP 418 status code mean?", options: ["Request Timeout", "Teapot", "I'm a Teapot", "Unavailable for Legal Reasons"], correctIndex: 2, category: "Technology"),
    RawQuestion(text: "Which country drives on the left but is not a former British colony?", options: ["Japan", "Thailand", "Suriname", "Both Japan and Thailand"], correctIndex: 0, category: "Geography"),
    RawQuestion(text: "Which word is the only English word ending in \"-mt\"?", options: ["Dreamt", "Prompt", "Attempt", "Exempt"], correctIndex: 0, category: "Language"),
    RawQuestion(text: "What is the rarest M&M color?", options: ["Blue", "Green", "Brown", "Red"], correctIndex: 2, category: "Pop Culture"),
    RawQuestion(text: "Which country has no rectangular flag?", options: ["Switzerland", "Nepal", "Both Switzerland and Nepal", "Vatican City"], correctIndex: 1, category: "Geography"),
    RawQuestion(text: "The term \"cromulent\" was coined by which TV show?", options: ["The Simpsons", "Family Guy", "South Park", "Futurama"], correctIndex: 0, category: "Pop Culture"),
    RawQuestion(text: "Which author wrote under the pseudonym \"Currer Bell\"?", options: ["Emily Brontë", "Charlotte Brontë", "Anne Brontë", "George Eliot"], correctIndex: 1, category: "Literature"),
    RawQuestion(text: "What is the only letter that does not appear in any U.S. state name?", options: ["Q", "X", "Z", "Both Q and X"], correctIndex: 0, category: "Geography"),
    RawQuestion(text: "Which film holds the record for most Academy Award nominations without a win?", options: ["The Turning Point", "The Color Purple", "Gangs of New York", "The Irishman"], correctIndex: 0, category: "Pop Culture"),
    RawQuestion(text: "What is the meaning of the word \"defenestration\"?", options: ["To break a window", "To throw someone out of a window", "To cleanse heresy", "To formally protest"], correctIndex: 1, category: "Language"),
    RawQuestion(text: "Which country is the only one to have won the FIFA World Cup in three different continents?", options: ["Brazil", "Germany", "Italy", "France"], correctIndex: 1, category: "Pop Culture"),
    RawQuestion(text: "What is the smallest country by both area and population?", options: ["Monaco", "Vatican City", "San Marino", "Liechtenstein"], correctIndex: 1, category: "Geography"),
    RawQuestion(text: "Which board game was originally called \"The Checkered Game of Life\"?", options: ["Checkers", "The Game of Life", "Chess", "Backgammon"], correctIndex: 1, category: "Pop Culture"),
    RawQuestion(text: "The word \"nerd\" first appeared in which Dr. Seuss book?", options: ["Green Eggs and Ham", "If I Ran the Zoo", "Horton Hears a Who!", "The Cat in the Hat"], correctIndex: 1, category: "Literature"),
    RawQuestion(text: "Which country has the longest coastline in the world?", options: ["Canada", "Australia", "Russia", "Indonesia"], correctIndex: 0, category: "Geography"),
    RawQuestion(text: "Which composer was completely deaf by the time he wrote his 9th Symphony?", options: ["Mozart", "Beethoven", "Bach", "Tchaikovsky"], correctIndex: 1, category: "Art"),
    RawQuestion(text: "Which English word has the most definitions in the Oxford English Dictionary?", options: ["Run", "Set", "Go", "Take"], correctIndex: 1, category: "Language"),
    RawQuestion(text: "The first webcam was invented to monitor…", options: ["Weather patterns", "A coffee pot", "Traffic", "Laboratory mice"], correctIndex: 1, category: "Technology"),
    RawQuestion(text: "Which novelist had a pet cheetah named \"Johnny\"?", options: ["Ernest Hemingway", "F. Scott Fitzgerald", "Gabriel García Márquez", "Virginia Woolf"], correctIndex: 0, category: "Literature"),
    RawQuestion(text: "Which country consumes the most chocolate per capita?", options: ["Belgium", "Switzerland", "Germany", "Austria"], correctIndex: 1, category: "Geography"),
    RawQuestion(text: "What is the only country whose name starts with \"Q\"?", options: ["Qatar", "None — there is no country starting with Q", "Qatar and one other", "There are three"], correctIndex: 1, category: "Geography"),
    RawQuestion(text: "What is the most stolen car in America?", options: ["Honda Civic", "Toyota Camry", "Ford F-150", "Chevrolet Silverado"], correctIndex: 1, category: "Pop Culture"),
    RawQuestion(text: "What is the only planet named after a Greek god (not Roman)?", options: ["Mars", "Venus", "Uranus", "Neptune"], correctIndex: 2, category: "History"),
]

// MARK: - German

private let deQuestions: [RawQuestion] = [
    RawQuestion(text: "Welches Land hat die meisten Amtssprachen?", options: ["Indien", "Südafrika", "Bolivien", "Schweiz"], correctIndex: 2, category: "Geografie"),
    RawQuestion(text: "In welchem Jahr wurde die erste schriftliche Verfassung verabschiedet?", options: ["1215", "1639", "1776", "1789"], correctIndex: 1, category: "Geschichte"),
    RawQuestion(text: "Welcher Roman ist vollständig in der zweiten Person geschrieben?", options: ["Wenn ein Reisender in einer Winternacht", "Bright Lights, Big City", "The Night Circus", "House of Leaves"], correctIndex: 1, category: "Literatur"),
    RawQuestion(text: "In welcher Sprache hat das Wort \"saudade\" keine direkte englische Übersetzung?", options: ["Spanisch", "Italienisch", "Portugiesisch", "Rumänisch"], correctIndex: 2, category: "Sprache"),
    RawQuestion(text: "Welcher Künstler verkaufte eine an die Wand geklebte Banane für 120.000 Dollar?", options: ["Damien Hirst", "Banksy", "Maurizio Cattelan", "Jeff Koons"], correctIndex: 2, category: "Kunst"),
    RawQuestion(text: "Was ist das am längsten laufende Broadway-Stück aller Zeiten?", options: ["Das Phantom der Oper", "Chicago", "Der König der Löwen", "Wicked"], correctIndex: 2, category: "Popkultur"),
    RawQuestion(text: "Welche Erfindung ist älter?", options: ["Der Buchdruck ist älter als der Kompass", "Der Kompass ist älter als der Buchdruck", "Beide im gleichen Jahrhundert", "Keiner — beide aus dem alten China, aber der Kompass ist älter"], correctIndex: 1, category: "Geschichte"),
    RawQuestion(text: "Was bedeutet der HTTP-Statuscode 418?", options: ["Request Timeout", "Teekanne", "I'm a Teapot", "Unavailable for Legal Reasons"], correctIndex: 2, category: "Technologie"),
    RawQuestion(text: "Welches Land fährt links, war aber keine britische Kolonie?", options: ["Japan", "Thailand", "Suriname", "Japan und Thailand"], correctIndex: 0, category: "Geografie"),
    RawQuestion(text: "Welches englische Wort endet als einziges auf \"-mt\"?", options: ["Dreamt", "Prompt", "Attempt", "Exempt"], correctIndex: 0, category: "Sprache"),
    RawQuestion(text: "Was ist die seltenste M&M-Farbe?", options: ["Blau", "Grün", "Braun", "Rot"], correctIndex: 2, category: "Popkultur"),
    RawQuestion(text: "Welches Land hat keine rechteckige Flagge?", options: ["Schweiz", "Nepal", "Schweiz und Nepal", "Vatikanstadt"], correctIndex: 1, category: "Geografie"),
    RawQuestion(text: "Der Begriff \"cromulent\" wurde von welcher Fernsehserie geprägt?", options: ["Die Simpsons", "Family Guy", "South Park", "Futurama"], correctIndex: 0, category: "Popkultur"),
    RawQuestion(text: "Welcher Autor schrieb unter dem Pseudonym \"Currer Bell\"?", options: ["Emily Brontë", "Charlotte Brontë", "Anne Brontë", "George Eliot"], correctIndex: 1, category: "Literatur"),
    RawQuestion(text: "Welcher Buchstabe kommt in keinem US-Bundesstaat vor?", options: ["Q", "X", "Z", "Q und X"], correctIndex: 0, category: "Geografie"),
    RawQuestion(text: "Welcher Film hält den Rekord für die meisten Oscar-Nominierungen ohne Sieg?", options: ["The Turning Point", "The Color Purple", "Gangs of New York", "The Irishman"], correctIndex: 0, category: "Popkultur"),
    RawQuestion(text: "Was bedeutet \"Defenestration\"?", options: ["Ein Fenster zerbrechen", "Jemanden aus dem Fenster werfen", "Ketzerei reinigen", "Formell protestieren"], correctIndex: 1, category: "Sprache"),
    RawQuestion(text: "Welches Land hat als einziges die FIFA WM auf drei verschiedenen Kontinenten gewonnen?", options: ["Brasilien", "Deutschland", "Italien", "Frankreich"], correctIndex: 1, category: "Popkultur"),
    RawQuestion(text: "Was ist das kleinste Land nach Fläche und Bevölkerung?", options: ["Monaco", "Vatikanstadt", "San Marino", "Liechtenstein"], correctIndex: 1, category: "Geografie"),
    RawQuestion(text: "Welches Brettspiel hieß ursprünglich \"The Checkered Game of Life\"?", options: ["Dame", "Das Spiel des Lebens", "Schach", "Backgammon"], correctIndex: 1, category: "Popkultur"),
    RawQuestion(text: "Das Wort \"nerd\" erschien erstmals in welchem Dr.-Seuss-Buch?", options: ["Green Eggs and Ham", "If I Ran the Zoo", "Horton Hears a Who!", "The Cat in the Hat"], correctIndex: 1, category: "Literatur"),
    RawQuestion(text: "Welches Land hat die längste Küstenlinie der Welt?", options: ["Kanada", "Australien", "Russland", "Indonesien"], correctIndex: 0, category: "Geografie"),
    RawQuestion(text: "Welcher Komponist war völlig taub, als er seine 9. Sinfonie schrieb?", options: ["Mozart", "Beethoven", "Bach", "Tschaikowski"], correctIndex: 1, category: "Kunst"),
    RawQuestion(text: "Welches englische Wort hat die meisten Definitionen im Oxford English Dictionary?", options: ["Run", "Set", "Go", "Take"], correctIndex: 1, category: "Sprache"),
    RawQuestion(text: "Die erste Webcam wurde erfunden, um… zu überwachen", options: ["Wetterphänomene", "Eine Kaffeekanne", "Verkehr", "Labormäuse"], correctIndex: 1, category: "Technologie"),
    RawQuestion(text: "Welcher Schriftsteller hatte einen Geparden namens \"Johnny\"?", options: ["Ernest Hemingway", "F. Scott Fitzgerald", "Gabriel García Márquez", "Virginia Woolf"], correctIndex: 0, category: "Literatur"),
    RawQuestion(text: "Welches Land isst pro Kopf am meisten Schokolade?", options: ["Belgien", "Schweiz", "Deutschland", "Österreich"], correctIndex: 1, category: "Geografie"),
    RawQuestion(text: "Was ist das chemische Symbol für Gold?", options: ["Au", "Go", "Gd", "Gl"], correctIndex: 0, category: "Wissenschaft"),
    RawQuestion(text: "Welches Auto wird in Amerika am häufigsten gestohlen?", options: ["Honda Civic", "Toyota Camry", "Ford F-150", "Chevrolet Silverado"], correctIndex: 1, category: "Popkultur"),
    RawQuestion(text: "Welcher Planet ist nach einem griechischen Gott benannt (nicht römisch)?", options: ["Mars", "Venus", "Uranus", "Neptun"], correctIndex: 2, category: "Geschichte"),
]

// MARK: - French

private let frQuestions: [RawQuestion] = [
    RawQuestion(text: "Quel pays a le plus de langues officielles\u{a0}?", options: ["Inde", "Afrique du Sud", "Bolivie", "Suisse"], correctIndex: 2, category: "Géographie"),
    RawQuestion(text: "En quelle année la première constitution écrite a-t-elle été adoptée\u{a0}?", options: ["1215", "1639", "1776", "1789"], correctIndex: 1, category: "Histoire"),
    RawQuestion(text: "Quel roman est entièrement écrit à la deuxième personne\u{a0}?", options: ["Si par une nuit d'hiver un voyageur", "Bright Lights, Big City", "The Night Circus", "House of Leaves"], correctIndex: 1, category: "Littérature"),
    RawQuestion(text: "Dans quelle langue le mot \"saudade\" n'a-t-il pas de traduction anglaise directe\u{a0}?", options: ["Espagnol", "Italien", "Portugais", "Roumain"], correctIndex: 2, category: "Langue"),
    RawQuestion(text: "Quel artiste a vendu une banane scotchée au mur pour 120\u{a0}000\u{a0}$\u{a0}?", options: ["Damien Hirst", "Banksy", "Maurizio Cattelan", "Jeff Koons"], correctIndex: 2, category: "Art"),
    RawQuestion(text: "Quel est le spectacle de Broadway le plus long de l'histoire\u{a0}?", options: ["Le Fantôme de l'Opéra", "Chicago", "Le Roi Lion", "Wicked"], correctIndex: 2, category: "Culture pop"),
    RawQuestion(text: "Quelle invention est antérieure à l'autre\u{a0}?", options: ["L'imprimerie avant la boussole", "La boussole avant l'imprimerie", "Même siècle", "Aucune — toutes deux de la Chine ancienne mais la boussole est plus vieille"], correctIndex: 1, category: "Histoire"),
    RawQuestion(text: "Que signifie le code HTTP 418\u{a0}?", options: ["Request Timeout", "Teapot", "I'm a Teapot", "Unavailable for Legal Reasons"], correctIndex: 2, category: "Technologie"),
    RawQuestion(text: "Quel pays roule à gauche sans avoir été une colonie britannique\u{a0}?", options: ["Japon", "Thaïlande", "Suriname", "Japon et Thaïlande"], correctIndex: 0, category: "Géographie"),
    RawQuestion(text: "Quel mot anglais est le seul se terminant par \"-mt\"\u{a0}?", options: ["Dreamt", "Prompt", "Attempt", "Exempt"], correctIndex: 0, category: "Langue"),
    RawQuestion(text: "Quelle est la couleur de M&M la plus rare\u{a0}?", options: ["Bleu", "Vert", "Marron", "Rouge"], correctIndex: 2, category: "Culture pop"),
    RawQuestion(text: "Quel pays n'a pas de drapeau rectangulaire\u{a0}?", options: ["Suisse", "Népal", "Suisse et Népal", "Vatican"], correctIndex: 1, category: "Géographie"),
    RawQuestion(text: "Le terme \"cromulent\" a été inventé par quelle série TV\u{a0}?", options: ["Les Simpson", "Family Guy", "South Park", "Futurama"], correctIndex: 0, category: "Culture pop"),
    RawQuestion(text: "Quel auteur a écrit sous le pseudonyme \"Currer Bell\"\u{a0}?", options: ["Emily Brontë", "Charlotte Brontë", "Anne Brontë", "George Eliot"], correctIndex: 1, category: "Littérature"),
    RawQuestion(text: "Quelle lettre n'apparaît dans aucun État américain\u{a0}?", options: ["Q", "X", "Z", "Q et X"], correctIndex: 0, category: "Géographie"),
    RawQuestion(text: "Quel film détient le record de nominations aux Oscars sans victoire\u{a0}?", options: ["The Turning Point", "The Color Purple", "Gangs of New York", "The Irishman"], correctIndex: 0, category: "Culture pop"),
    RawQuestion(text: "Que signifie le mot \"défenestration\"\u{a0}?", options: ["Casser une fenêtre", "Jeter quelqu'un par la fenêtre", "Purifier l'hérésie", "Protester formellement"], correctIndex: 1, category: "Langue"),
    RawQuestion(text: "Quel pays est le seul à avoir gagné la Coupe du Monde FIFA sur trois continents\u{a0}?", options: ["Brésil", "Allemagne", "Italie", "France"], correctIndex: 1, category: "Culture pop"),
    RawQuestion(text: "Quel est le plus petit pays par superficie et population\u{a0}?", options: ["Monaco", "Vatican", "Saint-Marin", "Liechtenstein"], correctIndex: 1, category: "Géographie"),
    RawQuestion(text: "Quel jeu de société s'appelait à l'origine \"The Checkered Game of Life\"\u{a0}?", options: ["Dames", "Le Jeu de la Vie", "Échecs", "Backgammon"], correctIndex: 1, category: "Culture pop"),
    RawQuestion(text: "Le mot \"nerd\" est apparu pour la première fois dans quel livre de Dr. Seuss\u{a0}?", options: ["Green Eggs and Ham", "If I Ran the Zoo", "Horton Hears a Who!", "The Cat in the Hat"], correctIndex: 1, category: "Littérature"),
    RawQuestion(text: "Quel pays a le plus long littoral du monde\u{a0}?", options: ["Canada", "Australie", "Russie", "Indonésie"], correctIndex: 0, category: "Géographie"),
    RawQuestion(text: "Quel compositeur était complètement sourd quand il a écrit sa 9e symphonie\u{a0}?", options: ["Mozart", "Beethoven", "Bach", "Tchaïkovski"], correctIndex: 1, category: "Art"),
    RawQuestion(text: "Quel mot anglais a le plus de définitions dans l'Oxford English Dictionary\u{a0}?", options: ["Run", "Set", "Go", "Take"], correctIndex: 1, category: "Langue"),
    RawQuestion(text: "La première webcam a été inventée pour surveiller…", options: ["La météo", "Une cafetière", "Le trafic", "Des souris de laboratoire"], correctIndex: 1, category: "Technologie"),
    RawQuestion(text: "Quel écrivain avait un guépard nommé \"Johnny\"\u{a0}?", options: ["Ernest Hemingway", "F. Scott Fitzgerald", "Gabriel García Márquez", "Virginia Woolf"], correctIndex: 0, category: "Littérature"),
    RawQuestion(text: "Quel pays consomme le plus de chocolat par habitant\u{a0}?", options: ["Belgique", "Suisse", "Allemagne", "Autriche"], correctIndex: 1, category: "Géographie"),
    RawQuestion(text: "Quel est le symbole chimique de l'or\u{a0}?", options: ["Au", "Go", "Gd", "Gl"], correctIndex: 0, category: "Science"),
    RawQuestion(text: "Quelle est la voiture la plus volée en Amérique\u{a0}?", options: ["Honda Civic", "Toyota Camry", "Ford F-150", "Chevrolet Silverado"], correctIndex: 1, category: "Culture pop"),
    RawQuestion(text: "Quelle planète porte le nom d'un dieu grec (pas romain)\u{a0}?", options: ["Mars", "Vénus", "Uranus", "Neptune"], correctIndex: 2, category: "Histoire"),
]

// MARK: - Spanish

private let esQuestions: [RawQuestion] = [
    RawQuestion(text: "¿Qué país tiene más idiomas oficiales?", options: ["India", "Sudáfrica", "Bolivia", "Suiza"], correctIndex: 2, category: "Geografía"),
    RawQuestion(text: "¿En qué año se adoptó la primera constitución escrita?", options: ["1215", "1639", "1776", "1789"], correctIndex: 1, category: "Historia"),
    RawQuestion(text: "¿Qué novela está escrita enteramente en segunda persona?", options: ["Si una noche de invierno un viajero", "Bright Lights, Big City", "The Night Circus", "House of Leaves"], correctIndex: 1, category: "Literatura"),
    RawQuestion(text: "¿En qué idioma la palabra \"saudade\" no tiene traducción directa al inglés?", options: ["Español", "Italiano", "Portugués", "Rumano"], correctIndex: 2, category: "Idioma"),
    RawQuestion(text: "¿Qué artista vendió un plátano pegado a la pared por 120.000 dólares?", options: ["Damien Hirst", "Banksy", "Maurizio Cattelan", "Jeff Koons"], correctIndex: 2, category: "Arte"),
    RawQuestion(text: "¿Cuál es el espectáculo de Broadway más longevo?", options: ["El Fantasma de la Ópera", "Chicago", "El Rey León", "Wicked"], correctIndex: 2, category: "Cultura pop"),
    RawQuestion(text: "¿Qué invento es anterior al otro?", options: ["La imprenta precede a la brújula", "La brújula precede a la imprenta", "Ambos en el mismo siglo", "Ninguno — ambos de la China antigua pero la brújula es más antigua"], correctIndex: 1, category: "Historia"),
    RawQuestion(text: "¿Qué significa el código de estado HTTP 418?", options: ["Request Timeout", "Teapot", "I'm a Teapot", "Unavailable for Legal Reasons"], correctIndex: 2, category: "Tecnología"),
    RawQuestion(text: "¿Qué país conduce por la izquierda sin haber sido colonia británica?", options: ["Japón", "Tailandia", "Surinam", "Japón y Tailandia"], correctIndex: 0, category: "Geografía"),
    RawQuestion(text: "¿Qué palabra en inglés es la única que termina en \"-mt\"?", options: ["Dreamt", "Prompt", "Attempt", "Exempt"], correctIndex: 0, category: "Idioma"),
    RawQuestion(text: "¿Cuál es el color de M&M más raro?", options: ["Azul", "Verde", "Marrón", "Rojo"], correctIndex: 2, category: "Cultura pop"),
    RawQuestion(text: "¿Qué país no tiene bandera rectangular?", options: ["Suiza", "Nepal", "Suiza y Nepal", "Ciudad del Vaticano"], correctIndex: 1, category: "Geografía"),
    RawQuestion(text: "El término \"cromulent\" fue acuñado por ¿qué serie de TV?", options: ["Los Simpson", "Family Guy", "South Park", "Futurama"], correctIndex: 0, category: "Cultura pop"),
    RawQuestion(text: "¿Qué autor escribió bajo el seudónimo \"Currer Bell\"?", options: ["Emily Brontë", "Charlotte Brontë", "Anne Brontë", "George Eliot"], correctIndex: 1, category: "Literatura"),
    RawQuestion(text: "¿Qué letra no aparece en ningún estado de EE.UU.?", options: ["Q", "X", "Z", "Q y X"], correctIndex: 0, category: "Geografía"),
    RawQuestion(text: "¿Qué película tiene más nominaciones al Oscar sin ganar?", options: ["The Turning Point", "The Color Purple", "Gangs of New York", "The Irishman"], correctIndex: 0, category: "Cultura pop"),
    RawQuestion(text: "¿Qué significa \"defenestración\"?", options: ["Romper una ventana", "Lanzar a alguien por la ventana", "Purificar la herejía", "Protestar formalmente"], correctIndex: 1, category: "Idioma"),
    RawQuestion(text: "¿Qué país es el único que ha ganado la Copa Mundial FIFA en tres continentes?", options: ["Brasil", "Alemania", "Italia", "Francia"], correctIndex: 1, category: "Cultura pop"),
    RawQuestion(text: "¿Cuál es el país más pequeño por área y población?", options: ["Mónaco", "Ciudad del Vaticano", "San Marino", "Liechtenstein"], correctIndex: 1, category: "Geografía"),
    RawQuestion(text: "¿Qué juego de mesa se llamaba originalmente \"The Checkered Game of Life\"?", options: ["Damas", "El Juego de la Vida", "Ajedrez", "Backgammon"], correctIndex: 1, category: "Cultura pop"),
    RawQuestion(text: "La palabra \"nerd\" apareció por primera vez en ¿qué libro de Dr. Seuss?", options: ["Green Eggs and Ham", "If I Ran the Zoo", "Horton Hears a Who!", "The Cat in the Hat"], correctIndex: 1, category: "Literatura"),
    RawQuestion(text: "¿Qué país tiene la costa más larga del mundo?", options: ["Canadá", "Australia", "Rusia", "Indonesia"], correctIndex: 0, category: "Geografía"),
    RawQuestion(text: "¿Qué compositor estaba completamente sordo cuando escribió su 9ª sinfonía?", options: ["Mozart", "Beethoven", "Bach", "Chaikovski"], correctIndex: 1, category: "Arte"),
    RawQuestion(text: "¿Qué palabra inglesa tiene más definiciones en el Oxford English Dictionary?", options: ["Run", "Set", "Go", "Take"], correctIndex: 1, category: "Idioma"),
    RawQuestion(text: "La primera webcam se inventó para monitorear…", options: ["El clima", "Una cafetera", "El tráfico", "Ratones de laboratorio"], correctIndex: 1, category: "Tecnología"),
    RawQuestion(text: "¿Qué novelista tenía un guepardo llamado \"Johnny\"?", options: ["Ernest Hemingway", "F. Scott Fitzgerald", "Gabriel García Márquez", "Virginia Woolf"], correctIndex: 0, category: "Literatura"),
    RawQuestion(text: "¿Qué país consume más chocolate per cápita?", options: ["Bélgica", "Suiza", "Alemania", "Austria"], correctIndex: 1, category: "Geografía"),
    RawQuestion(text: "¿Cuál es el símbolo químico del oro?", options: ["Au", "Go", "Gd", "Gl"], correctIndex: 0, category: "Ciencia"),
    RawQuestion(text: "¿Cuál es el coche más robado en América?", options: ["Honda Civic", "Toyota Camry", "Ford F-150", "Chevrolet Silverado"], correctIndex: 1, category: "Cultura pop"),
    RawQuestion(text: "¿Qué planeta lleva el nombre de un dios griego (no romano)?", options: ["Marte", "Venus", "Urano", "Neptuno"], correctIndex: 2, category: "Historia"),
]

// MARK: - Arabic

private let arQuestions: [RawQuestion] = [
    RawQuestion(text: "ما هي الدولة التي لديها أكثر لغات رسمية؟", options: ["الهند", "جنوب أفريقيا", "بوليفيا", "سويسرا"], correctIndex: 2, category: "الجغرافيا"),
    RawQuestion(text: "في أي عام تم اعتماد أول دستور مكتوب؟", options: ["1215", "1639", "1776", "1789"], correctIndex: 1, category: "التاريخ"),
    RawQuestion(text: "ما هي الرواية المكتوبة بالكامل بضمير المخاطب؟", options: ["إذا كان مسافراً في ليلة شتاء", "أضواء ساطعة، مدينة كبيرة", "سيرك الليل", "بيت من أوراق"], correctIndex: 1, category: "الأدب"),
    RawQuestion(text: "في أي لغة ليس لكلمة \"saudade\" ترجمة مباشرة إلى الإنجليزية؟", options: ["الإسبانية", "الإيطالية", "البرتغالية", "الرومانية"], correctIndex: 2, category: "لغة"),
    RawQuestion(text: "من هو الفنان الذي باع موزة ملصقة على الحائط بـ 120,000 دولار؟", options: ["دامين هيرست", "بانكسي", "موريزيو كاتيلان", "جيف كونز"], correctIndex: 2, category: "الفن"),
    RawQuestion(text: "ما هو أطول عرض برودواي في التاريخ؟", options: ["شبح أوبرا", "شيكاغو", "الأسد الملك", "ويكد"], correctIndex: 2, category: "الثقافة الشعبية"),
    RawQuestion(text: "أي اختراع يسبق الآخر؟", options: ["الطباعة تسبق البوصلة", "البوصلة تسبق الطباعة", "كلاهما ظهر في نفس القرن", "لا واحد — كلاهما من الصين القديمة ولكن البوصلة أقدم"], correctIndex: 1, category: "التاريخ"),
    RawQuestion(text: "ماذا يعني رمز الحالة HTTP 418؟", options: ["انقضاء المهلة", "إبريق شاي", "I'm a Teapot", "غير متاح لأسباب قانونية"], correctIndex: 2, category: "التكنولوجيا"),
    RawQuestion(text: "ما هي الدولة التي تقود على اليسار ولم تكن مستعمرة بريطانية؟", options: ["اليابان", "تايلاند", "سورينام", "اليابان وتايلاند"], correctIndex: 0, category: "الجغرافيا"),
    RawQuestion(text: "ما هي الكلمة الإنجليزية الوحيدة التي تنتهي بـ \"-mt\"؟", options: ["Dreamt", "Prompt", "Attempt", "Exempt"], correctIndex: 0, category: "لغة"),
    RawQuestion(text: "ما هو أندر لون لحلوى M&M؟", options: ["أزرق", "أخضر", "بني", "أحمر"], correctIndex: 2, category: "الثقافة الشعبية"),
    RawQuestion(text: "ما هي الدولة التي ليس لها علم مستطيل؟", options: ["سويسرا", "نيبال", "سويسرا ونيبال", "الفاتيكان"], correctIndex: 1, category: "الجغرافيا"),
    RawQuestion(text: "مصطلح \"cromulent\" صيغ بواسطة أي برنامج تلفزيوني؟", options: ["عائلة سمبسون", "Family Guy", "South Park", "Futurama"], correctIndex: 0, category: "الثقافة الشعبية"),
    RawQuestion(text: "من هو الكاتب الذي كتب تحت اسم مستعار \"Currer Bell\"؟", options: ["إيميلي برونتي", "شارلوت برونتي", "أن برونتي", "جورج إليوت"], correctIndex: 1, category: "الأدب"),
    RawQuestion(text: "ما هو الحرف الوحيد الذي لا يظهر في أي ولاية أمريكية؟", options: ["Q", "X", "Z", "Q و X"], correctIndex: 0, category: "الجغرافيا"),
    RawQuestion(text: "ما هو الفيلم الذي له أكثر ترشيح لجائزة الأوسكار دون فوز؟", options: ["The Turning Point", "The Color Purple", "Gangs of New York", "The Irishman"], correctIndex: 0, category: "الثقافة الشعبية"),
    RawQuestion(text: "ما معنى كلمة \"defenestration\"؟", options: ["كسر نافذة", "رمي شخص من النافذة", "تطهير الهرطقة", "الاحتجاج رسمياً"], correctIndex: 1, category: "لغة"),
    RawQuestion(text: "ما هي الدولة الوحيدة التي فازت بكأس العالم لكرة القدم في ثلاث قارات مختلفة؟", options: ["البرازيل", "ألمانيا", "إيطاليا", "فرنسا"], correctIndex: 1, category: "الثقافة الشعبية"),
    RawQuestion(text: "ما هي أصغر دولة من حيث المساحة والسكان؟", options: ["موناكو", "الفاتيكان", "سان مارينو", "ليختنشتاين"], correctIndex: 1, category: "الجغرافيا"),
    RawQuestion(text: "ما هي لعبة اللوح التي كانت تسمى أصلاً \"The Checkered Game of Life\"؟", options: ["الدامة", "لعبة الحياة", "الشطرنج", "الباكجامون"], correctIndex: 1, category: "الثقافة الشعبية"),
    RawQuestion(text: "كلمة \"nerd\" ظهرت لأول مرة في أي كتاب لدكتور سيوس؟", options: ["Green Eggs and Ham", "If I Ran the Zoo", "Horton Hears a Who!", "The Cat in the Hat"], correctIndex: 1, category: "الأدب"),
    RawQuestion(text: "ما هي الدولة ذات أطول ساحل في العالم؟", options: ["كندا", "أستراليا", "روسيا", "إندونيسيا"], correctIndex: 0, category: "الجغرافيا"),
    RawQuestion(text: "أي ملحن كان أصم تماماً عند كتابة السيمفونية التاسعة؟", options: ["موزارت", "بيثفن", "باخ", "تشايكوفسكي"], correctIndex: 1, category: "الفن"),
    RawQuestion(text: "ما هي الكلمة الإنجليزية التي لها أكثر تعاريف في قاموس أكسفورد؟", options: ["Run", "Set", "Go", "Take"], correctIndex: 1, category: "لغة"),
    RawQuestion(text: "تم اختراع أول كاميرا ويب لمراقبة…", options: ["أنماط الطقس", "إبريق قهوة", "المرور", "فئران المختبر"], correctIndex: 1, category: "التكنولوجيا"),
    RawQuestion(text: "من هو الروائي الذي كان لديه فهد اسمه \"Johnny\"؟", options: ["إرنست هيمنغوي", "F. Scott Fitzgerald", "جابرييل غارسيا ماركيز", "فيرجينيا وولف"], correctIndex: 0, category: "الأدب"),
    RawQuestion(text: "ما هي الدولة التي تستهلك أكثر الشوكولاتة للفرد؟", options: ["بلجيكا", "سويسرا", "ألمانيا", "النمسا"], correctIndex: 1, category: "الجغرافيا"),
    RawQuestion(text: "ما هو الرمز الكيميائي للذهب؟", options: ["Au", "Go", "Gd", "Gl"], correctIndex: 0, category: "العلوم"),
    RawQuestion(text: "ما هي أكثر سيارة مسروقة في أمريكا؟", options: ["Honda Civic", "Toyota Camry", "Ford F-150", "Chevrolet Silverado"], correctIndex: 1, category: "الثقافة الشعبية"),
    RawQuestion(text: "ما هو الكوكب الوحيد المسمى باسم إله يوناني (ليس روماني)؟", options: ["المريخ", "الزهرة", "أورانوس", "نبتون"], correctIndex: 2, category: "التاريخ"),
]
