import Foundation
import Observation

@Observable
class MatchesViewModel {
    var matches: [Match] = []

    // Number of played matches counted by the filter
    func playedCount(filter: MatchFilter) -> Int {
        var count = 0
        for match in matches {
            if filter.includes(isSparring: match.isSparring) {
                count += 1
            }
        }
        return count
    }

    // Number of won matches counted by the filter
    // (also walkovers and retirements won by me)
    func wonCount(filter: MatchFilter) -> Int {
        var count = 0
        for match in matches {
            if filter.includes(isSparring: match.isSparring) && match.iWon {
                count += 1
            }
        }
        return count
    }

    // Number of lost matches counted by the filter
    func lostCount(filter: MatchFilter) -> Int {
        return playedCount(filter: filter) - wonCount(filter: filter)
    }

    // winnerIsMe only matters for a walkover or a retirement.
    // For a normal match the winner is calculated from the sets.
    func addMatch(playerId: UUID, courtId: UUID, date: Date, surface: Surface?, isSparring: Bool,
                  sets: [TennisSet], end: MatchEnd, winnerIsMe: Bool, notes: String) {
        var matchSets = sets
        if end == .walkover {
            matchSets = []   // no sets are played in a walkover
        }

        let iWon = calculateIWon(sets: sets, end: end, winnerIsMe: winnerIsMe)
        let match = Match(playerId: playerId, courtId: courtId, date: date,
                          surface: surface, isSparring: isSparring,
                          sets: matchSets, end: end, iWon: iWon, notes: notes)
        matches.insert(match, at: 0)   // newest match at the top of the list
    }

    // Replaces the match that has the same id with the edited version
    func updateMatch(match: Match, winnerIsMe: Bool) {
        var editedMatch = match
        if editedMatch.end == .walkover {
            editedMatch.sets = []
        }
        editedMatch.iWon = calculateIWon(sets: editedMatch.sets, end: editedMatch.end, winnerIsMe: winnerIsMe)

        for index in matches.indices {
            if matches[index].id == match.id {
                matches[index] = editedMatch
            }
        }
    }

    // For a normal match: I won if I won more sets.
    // For a walkover or a retirement: the winner chosen in the form.
    func calculateIWon(sets: [TennisSet], end: MatchEnd, winnerIsMe: Bool) -> Bool {
        if end != .normal {
            return winnerIsMe
        }

        var mySets = 0
        var playerSets = 0
        for set in sets {
            if set.myGames > set.playerGames {
                mySets += 1
            } else {
                playerSets += 1
            }
        }
        return mySets > playerSets
    }

    func deleteMatch(match: Match) {
        for index in matches.indices {
            if matches[index].id == match.id {
                matches.remove(at: index)
                return
            }
        }
    }

    // Returns the match with the given id, or nil if there is none
    func findMatch(id: UUID) -> Match? {
        for match in matches {
            if match.id == id {
                return match
            }
        }
        return nil
    }

    // true if there is at least one played match on this court
    func hasMatches(courtId: UUID) -> Bool {
        for match in matches {
            if match.courtId == courtId {
                return true
            }
        }
        return false
    }

    // true if there is at least one played match with this player
    func hasMatches(playerId: UUID) -> Bool {
        for match in matches {
            if match.playerId == playerId {
                return true
            }
        }
        return false
    }
}
