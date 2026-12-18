import SwiftUI

// Details of a single player with edit and delete buttons.
// The player is read from the ViewModel, so the screen shows the data after editing.
struct PlayerDetailView: View {
    var viewModel: PlayersViewModel
    var matchesViewModel: MatchesViewModel
    var plannedMatchesViewModel: PlannedMatchesViewModel
    var playerId: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var showEditPlayer = false
    @State private var showDeleteConfirmation = false
    @State private var showCannotDeleteAlert = false

    // A player can be deleted only when there are no played or planned matches with them
    var canDelete: Bool {
        if matchesViewModel.hasMatches(playerId: playerId) {
            return false
        }
        if plannedMatchesViewModel.hasPlannedMatches(playerId: playerId) {
            return false
        }
        return true
    }

    var body: some View {
        if let player = viewModel.findPlayer(id: playerId) {
            List {
                Section("Phone number") {
                    ValueOrNoneText(label: "Phone number", text: player.phoneNumber)
                }

                if !player.locations.isEmpty {
                    Section("Locations") {
                        ForEach(player.locations.indices, id: \.self) { index in
                            Text(player.locations[index])
                                .accessibilityLabel("Location")
                                .accessibilityValue(player.locations[index])
                        }
                    }
                }

                Section("Description") {
                    ValueOrNoneText(label: "Description", text: player.notes)
                }
            }
            .navigationTitle(player.name)
            .toolbar {
                Button("Delete") {
                    if canDelete {
                        showDeleteConfirmation = true
                    } else {
                        showCannotDeleteAlert = true
                    }
                }
                Button("Edit") {
                    showEditPlayer = true
                }
            }
            .sheet(isPresented: $showEditPlayer) {
                PlayerFormView(viewModel: viewModel, player: player)
            }
            .alert("Delete \(player.name)?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    viewModel.deletePlayer(id: playerId)
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This cannot be undone.")
            }
            .alert("Cannot delete player", isPresented: $showCannotDeleteAlert) {
                Button("OK") { }
            } message: {
                Text("Delete all played and planned matches with \(player.name) first.")
            }
        }
    }
}

#Preview {
    let viewModel = PlayersViewModel()
    NavigationStack {
        PlayerDetailView(viewModel: viewModel,
                         matchesViewModel: MatchesViewModel(),
                         plannedMatchesViewModel: PlannedMatchesViewModel(),
                         playerId: viewModel.players[0].id)
    }
}
