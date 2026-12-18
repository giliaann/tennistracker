import SwiftUI

// Details of a single played match: sets and notes, with edit and delete buttons
struct MatchDetailView: View {
    var match: Match
    var viewModel: MatchesViewModel
    var playersViewModel: PlayersViewModel
    var courtsViewModel: CourtsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showEditMatch = false
    @State private var showDeleteConfirmation = false

    // The newest version of the match from the ViewModel (it changes after editing).
    // If the match was just deleted, the last known version is shown.
    var currentMatch: Match {
        if let foundMatch = viewModel.findMatch(id: match.id) {
            return foundMatch
        }
        return match
    }

    var body: some View {
        List {
            Section("Match") {
                DetailRow(label: "Player", value: playersViewModel.playerName(id: currentMatch.playerId))
                DetailRow(label: "Court", value: courtsViewModel.courtName(id: currentMatch.courtId))
                DetailRow(label: "Date", value: currentMatch.date.formatted(date: .numeric, time: .omitted))
                DetailRow(label: "Type", value: currentMatch.isSparring ? "Sparring" : "Match")
                if let surface = currentMatch.surface {
                    LabeledContent("Surface") {
                        SurfaceTag(surface: surface)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Surface")
                    .accessibilityValue(surface.rawValue)
                }
                DetailRow(label: "Ending", value: currentMatch.end.rawValue)
                ResultText(text: currentMatch.iWon ? "Win" : "Loss", isWin: currentMatch.iWon)
                    .accessibilityLabel("Result")
                    .accessibilityValue(currentMatch.iWon ? "Win" : "Loss")
            }

            if !currentMatch.sets.isEmpty {
                Section("Sets") {
                    ForEach(currentMatch.sets.indices, id: \.self) { index in
                        SetRow(number: index + 1, set: currentMatch.sets[index])
                    }
                }
            }

            Section("Notes") {
                ValueOrNoneText(label: "Notes", text: currentMatch.notes)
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
            MatchFormView(viewModel: viewModel,
                          playersViewModel: playersViewModel,
                          courtsViewModel: courtsViewModel,
                          match: currentMatch)
        }
        .alert("Delete this match?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                viewModel.deleteMatch(match: currentMatch)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This cannot be undone.")
        }
    }
}
