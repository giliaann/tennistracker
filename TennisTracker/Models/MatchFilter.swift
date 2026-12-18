import Foundation

// Which matches are counted in the statistics
enum MatchFilter: String, CaseIterable {
    case all = "All"
    case competitive = "Matches"     // only matches that are not sparrings
    case sparring = "Sparrings"

    // true if a match with this isSparring value is counted by the filter
    func includes(isSparring: Bool) -> Bool {
        switch self {
        case .all:
            return true
        case .competitive:
            return !isSparring
        case .sparring:
            return isSparring
        }
    }
}
