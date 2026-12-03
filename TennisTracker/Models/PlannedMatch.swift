import Foundation

// Model: a match that has not been played yet
struct PlannedMatch: Identifiable {
    let id = UUID()
    var playerId: UUID      // id of the player from PlayersViewModel
    var courtId: UUID       // id of the court from CourtsViewModel
    var date: Date      // day and time of the match
    var surface: Surface?   // nil means the surface was not chosen
    var isSparring: Bool    // true for a sparring, false for a normal match
    var notes: String
}
