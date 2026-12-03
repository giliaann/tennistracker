import Foundation

// Model: the score of a single set, e.g. 6:4
struct TennisSet: Identifiable {
    let id = UUID()
    var myGames: Int
    var playerGames: Int
}
