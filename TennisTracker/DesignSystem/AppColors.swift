import SwiftUI

// Colors used in the whole app, kept in one place
enum AppColors {
    static let win = Color.green
    static let loss = Color.red
    static let sparring = Color.gray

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
