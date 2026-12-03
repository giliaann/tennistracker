import SwiftUI

// Picker for choosing a player; "Choose" means no player is chosen yet
struct PlayerPicker: View {
    var players: [Player]
    @Binding var selectedPlayerId: UUID?

    var body: some View {
        Picker("Player", selection: $selectedPlayerId) {
            Text("Choose").tag(nil as UUID?)
            ForEach(players) { player in
                Text(player.name).tag(Optional(player.id))
            }
        }
    }
}

#Preview {
    Form {
        PlayerPicker(players: PlayersViewModel().players, selectedPlayerId: .constant(nil))
    }
}
