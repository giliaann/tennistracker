import SwiftUI

// Form for planning a new match or editing a planned one.
// plannedMatch == nil means we are planning a new match.
struct PlannedMatchFormView: View {
    var viewModel: PlannedMatchesViewModel
    var playersViewModel: PlayersViewModel
    var courtsViewModel: CourtsViewModel
    var plannedMatch: PlannedMatch? = nil
    @Environment(\.dismiss) private var dismiss

    // ids of the chosen player and court
    @State private var selectedPlayerId: UUID?
    @State private var selectedCourtId: UUID?
    @State private var date = Date()
    @State private var surface: Surface?
    @State private var isSparring = false
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Match") {
                    PlayerPicker(players: playersViewModel.players, selectedPlayerId: $selectedPlayerId)
                    CourtPicker(courts: courtsViewModel.courts, selectedCourtId: $selectedCourtId)
                    // Only today or later can be chosen
                    DatePicker("Date", selection: $date, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    SurfacePicker(selectedSurface: $surface)
                    Toggle("Sparring", isOn: $isSparring)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...10)
                }
            }
            .navigationTitle(plannedMatch == nil ? "Plan a match" : "Edit planned match")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(selectedPlayerId == nil || selectedCourtId == nil)
                }
            }
            .onAppear {
                fillForm()
            }
        }
    }

    // When editing, fill the fields with the current data
    func fillForm() {
        if let plannedMatch = plannedMatch {
            selectedPlayerId = plannedMatch.playerId
            selectedCourtId = plannedMatch.courtId
            date = plannedMatch.date
            surface = plannedMatch.surface
            isSparring = plannedMatch.isSparring
            notes = plannedMatch.notes
        }
    }

    func save() {
        if let playerId = selectedPlayerId, let courtId = selectedCourtId {
            if var editedMatch = plannedMatch {
                editedMatch.playerId = playerId
                editedMatch.courtId = courtId
                editedMatch.date = date
                editedMatch.surface = surface
                editedMatch.isSparring = isSparring
                editedMatch.notes = notes
                viewModel.updatePlannedMatch(match: editedMatch)
            } else {
                viewModel.addPlannedMatch(playerId: playerId, courtId: courtId, date: date,
                                          surface: surface, isSparring: isSparring, notes: notes)
            }
            dismiss()
        }
    }
}

#Preview {
    PlannedMatchFormView(viewModel: PlannedMatchesViewModel(),
                         playersViewModel: PlayersViewModel(),
                         courtsViewModel: CourtsViewModel())
}
