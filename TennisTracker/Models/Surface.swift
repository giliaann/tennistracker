import Foundation

// The closed list of court surfaces.
// Users can only choose from these values; a new surface can be added only here in code.
enum Surface: String, CaseIterable {
    case clay = "Clay"
    case hard = "Hard"
    case grass = "Grass"
    case artificialGrass = "Artificial grass"
    case carpet = "Carpet"
}
