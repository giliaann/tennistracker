import SwiftUI

// One row with the score of a set, e.g. "Set 1:   6 : 4"
struct SetRow: View {
    var number: Int
    var set: TennisSet

    var body: some View {
        Text("Set \(number):   \(set.myGames) : \(set.playerGames)")
    }
}

#Preview {
    SetRow(number: 1, set: TennisSet(myGames: 6, playerGames: 4))
}
