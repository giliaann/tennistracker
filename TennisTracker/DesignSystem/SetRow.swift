import SwiftUI

// One row with the score of a set, e.g. "Set 1:   6 : 4"
struct SetRow: View {
    var number: Int
    var set: TennisSet

    var body: some View {
        Text("Set \(number):   \(set.myGames) : \(set.playerGames)")
            // VoiceOver: label "Set 1 result", value "6 to 4"
            .accessibilityLabel("Set \(number) result")
            .accessibilityValue("\(set.myGames) to \(set.playerGames)")
    }
}

#Preview {
    SetRow(number: 1, set: TennisSet(myGames: 6, playerGames: 4))
}
