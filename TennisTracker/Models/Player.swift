import Foundation

// Model: a player I play matches against
struct Player: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var phoneNumber: String   // text, because it can contain "+" and spaces
    var locations: [String]   // optional, a player can have several locations
    var notes: String
}
