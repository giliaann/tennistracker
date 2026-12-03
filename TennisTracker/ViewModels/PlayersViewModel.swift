import Foundation
import Observation

@Observable
class PlayersViewModel {
    var players: [Player] = [
        Player(name: "Mark Brown", phoneNumber: "+48 600 100 200", locations: ["Warsaw", "Legionowo"],
               notes: "Strong forehand, weaker backhand."),
        Player(name: "Peter White", phoneNumber: "", locations: [], notes: "")
    ]

    func addPlayer(name: String, phoneNumber: String, locations: [String], notes: String) {
        let player = Player(name: name, phoneNumber: phoneNumber, locations: locations, notes: notes)
        players.append(player)
    }

    // Replaces the player that has the same id with the edited version
    func updatePlayer(player: Player) {
        for index in players.indices {
            if players[index].id == player.id {
                players[index] = player
            }
        }
    }

    func deletePlayer(id: UUID) {
        for index in players.indices {
            if players[index].id == id {
                players.remove(at: index)
                return
            }
        }
    }

    // Returns the player with the given id, or nil if there is none
    func findPlayer(id: UUID) -> Player? {
        for player in players {
            if player.id == id {
                return player
            }
        }
        return nil
    }

    // Name of the player with the given id, used by matches to show the player
    func playerName(id: UUID) -> String {
        if let player = findPlayer(id: id) {
            return player.name
        }
        return "Unknown player"
    }

    // Players matching both search fields (case insensitive):
    // - the full name contains nameText
    // - at least one of the locations contains locationText
    // An empty field does not filter anything.
    func searchPlayers(nameText: String, locationText: String) -> [Player] {
        var result: [Player] = []
        for player in players {
            let nameFound = nameText.isEmpty || player.name.localizedCaseInsensitiveContains(nameText)

            var locationFound = locationText.isEmpty
            for location in player.locations {
                if location.localizedCaseInsensitiveContains(locationText) {
                    locationFound = true
                }
            }

            if nameFound && locationFound {
                result.append(player)
            }
        }
        return result
    }
}
