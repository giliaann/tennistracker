import Foundation
import Observation

@Observable
class PlannedMatchesViewModel {
    var plannedMatches: [PlannedMatch] = []

    func addPlannedMatch(playerId: UUID, courtId: UUID, date: Date, surface: Surface?,
                         isSparring: Bool, notes: String) {
        let match = PlannedMatch(playerId: playerId, courtId: courtId, date: date,
                                 surface: surface, isSparring: isSparring, notes: notes)
        plannedMatches.append(match)
        sortByDate()
    }

    // Replaces the planned match that has the same id with the edited version
    func updatePlannedMatch(match: PlannedMatch) {
        for index in plannedMatches.indices {
            if plannedMatches[index].id == match.id {
                plannedMatches[index] = match
            }
        }
        sortByDate()   // the date could have changed
    }

    // The nearest match is at the top of the list
    func sortByDate() {
        plannedMatches.sort { first, second in
            first.date < second.date
        }
    }

    // Number of planned matches counted by the filter
    func plannedCount(filter: MatchFilter) -> Int {
        var count = 0
        for match in plannedMatches {
            if filter.includes(isSparring: match.isSparring) {
                count += 1
            }
        }
        return count
    }

    // Removes one planned match (deleted or after its result was entered)
    func deletePlannedMatch(match: PlannedMatch) {
        for index in plannedMatches.indices {
            if plannedMatches[index].id == match.id {
                plannedMatches.remove(at: index)
                return
            }
        }
    }

    // Returns the planned match with the given id, or nil if there is none
    func findPlannedMatch(id: UUID) -> PlannedMatch? {
        for match in plannedMatches {
            if match.id == id {
                return match
            }
        }
        return nil
    }

    // true if there is at least one planned match on this court
    func hasPlannedMatches(courtId: UUID) -> Bool {
        for match in plannedMatches {
            if match.courtId == courtId {
                return true
            }
        }
        return false
    }

    // true if there is at least one planned match with this player
    func hasPlannedMatches(playerId: UUID) -> Bool {
        for match in plannedMatches {
            if match.playerId == playerId {
                return true
            }
        }
        return false
    }
}
