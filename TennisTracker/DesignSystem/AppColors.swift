import SwiftUI

// Colors used in the whole app, kept in one place
enum AppColors {
    static let win = Color.green
    static let loss = Color.red
    static let sparring = Color.gray

    // Christmas colors used by the snowman game
    static let festiveRed = Color(red: 0.85, green: 0.13, blue: 0.2)
    static let festiveGreen = Color(red: 0.1, green: 0.55, blue: 0.32)
    static let festiveGold = Color(red: 1.0, green: 0.82, blue: 0.3)
    static let nightSkyTop = Color(red: 0.04, green: 0.07, blue: 0.2)
    static let nightSkyBottom = Color(red: 0.16, green: 0.12, blue: 0.36)

    // Each surface has its own color
    static func surfaceColor(surface: Surface) -> Color {
        switch surface {
        case .clay:
            return .orange
        case .hard:
            return .blue
        case .grass:
            return .green
        case .artificialGrass:
            return .mint
        case .carpet:
            return .purple
        }
    }
}
