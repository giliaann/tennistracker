import Foundation
import Observation

@Observable
class CourtsViewModel {
    // Sample locations in Warsaw for now
    var courts: [TennisCourt] = [
        TennisCourt(name: "Sample court 1", notes: "Outdoor clay courts.", surfaces: [.clay],
                    latitude: 52.2297, longitude: 21.0122),
        TennisCourt(name: "Sample indoor hall 2", notes: "", surfaces: [.hard, .carpet],
                    latitude: 52.2100, longitude: 21.0300)
    ]

    func addCourt(name: String, notes: String, surfaces: [Surface], latitude: Double, longitude: Double) {
        let court = TennisCourt(name: name, notes: notes, surfaces: surfaces,
                                latitude: latitude, longitude: longitude)
        courts.append(court)
    }

    // Replaces the court that has the same id with the edited version
    func updateCourt(court: TennisCourt) {
        for index in courts.indices {
            if courts[index].id == court.id {
                courts[index] = court
            }
        }
    }

    func deleteCourt(id: UUID) {
        for index in courts.indices {
            if courts[index].id == id {
                courts.remove(at: index)
                return
            }
        }
    }

    // Returns the court with the given id, or nil if there is none
    func findCourt(id: UUID) -> TennisCourt? {
        for court in courts {
            if court.id == id {
                return court
            }
        }
        return nil
    }

    // Name of the court with the given id, used by matches to show the court
    func courtName(id: UUID) -> String {
        if let court = findCourt(id: id) {
            return court.name
        }
        return "Unknown court"
    }
}
