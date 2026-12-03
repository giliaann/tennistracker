import Foundation

// How the match ended
enum MatchEnd: String {
    case normal = "Normal"
    case walkover = "Walkover"
    case retirement = "Retirement"
}

// Model: a single played match
struct Match: Identifiable {
    let id = UUID()
    var playerId: UUID      // id of the player from PlayersViewModel
    var courtId: UUID       // id of the court from CourtsViewModel
    var date: Date
    var surface: Surface?   // nil means the surface was not chosen
    var isSparring: Bool    // true for a sparring, false for a normal match
    var sets: [TennisSet]
    var end: MatchEnd
    var iWon: Bool
    var notes: String

    // Score for display, e.g. "6:4, 3:6, 7:5" or "Walkover"
    var scoreText: String {
        if end == .walkover {
            return "Walkover"
        }

        var parts: [String] = []
        for set in sets {
            parts.append("\(set.myGames):\(set.playerGames)")
        }
        var text = parts.joined(separator: ", ")

        if end == .retirement {
            text += " (ret.)"
        }
        return text
    }
}
