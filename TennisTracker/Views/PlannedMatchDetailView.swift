import SwiftUI

// Details of a single planned match with edit, delete and "Enter result" buttons
struct PlannedMatchDetailView: View {
    var match: PlannedMatch
    var viewModel: PlannedMatchesViewModel
    var matchesViewModel: MatchesViewModel
    var playersViewModel: PlayersViewModel
    var courtsViewModel: CourtsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showEditMatch = false
    @State private var showEnterResult = false
    @State private var showDeleteConfirmation = false

    // The newest version of the match from the ViewModel (it changes after editing).
    // If the match was just deleted, the last known version is shown.
    var currentMatch: PlannedMatch {
        if let foundMatch = viewModel.findPlannedMatch(id: match.id) {
            return foundMatch
        }
        return match
    }

    var body: some View {
        List {
            Section("Match") {
                DetailRow(label: "Player", value: playersViewModel.playerName(id: currentMatch.playerId))
                DetailRow(label: "Court", value: courtsViewModel.courtName(id: currentMatch.courtId))
                DetailRow(label: "Date", value: currentMatch.date.formatted(date: .numeric, time: .shortened))
                DetailRow(label: "Type", value: currentMatch.isSparring ? "Sparring" : "Match")
                if let surface = currentMatch.surface {
                    LabeledContent("Surface") {
                        SurfaceTag(surface: surface)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Surface")
                    .accessibilityValue(surface.rawValue)
                }
            }

            Section("Notes") {
                ValueOrNoneText(label: "Notes", text: currentMatch.notes)
            }

            Section {
                Button("Enter result") {
                    showEnterResult = true
                }
            }
        }
        .navigationTitle(playersViewModel.playerName(id: currentMatch.playerId))
        .toolbar {
            Button("Delete") {
                showDeleteConfirmation = true
            }
            Button("Edit") {
                showEditMatch = true
            }
        }
        .sheet(isPresented: $showEditMatch) {
            PlannedMatchFormView(viewModel: viewModel,
                                 playersViewModel: playersViewModel,
                                 courtsViewModel: courtsViewModel,
                                 plannedMatch: currentMatch)
        }
        .sheet(isPresented: $showEnterResult, onDismiss: {
            // If the result was saved, the planned match no longer exists,
            // so we go back to the list of planned matches
            if viewModel.findPlannedMatch(id: match.id) == nil {
                dismiss()
            }
        }) {
            MatchFormView(viewModel: matchesViewModel,
                          playersViewModel: playersViewModel,
                          courtsViewModel: courtsViewModel,
                          plannedMatch: currentMatch,
                          plannedMatchesViewModel: viewModel)
        }
        .alert("Delete this planned match?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                viewModel.deletePlannedMatch(match: currentMatch)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This cannot be undone.")
        }
    }
}
