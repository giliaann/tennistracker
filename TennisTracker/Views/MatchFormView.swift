import SwiftUI

// Form for adding a new played match or editing an existing one.
// - match is given: we edit that match
// - plannedMatch is given: the form is filled with its data
//   and the planned match is removed after saving the result
// - nothing is given: we add a new match
struct MatchFormView: View {
    var viewModel: MatchesViewModel
    var playersViewModel: PlayersViewModel
    var courtsViewModel: CourtsViewModel
    var match: Match? = nil
    var plannedMatch: PlannedMatch? = nil
    var plannedMatchesViewModel: PlannedMatchesViewModel? = nil
    @Environment(\.dismiss) private var dismiss

    // Match data
    // ids of the chosen player and court
    @State private var selectedPlayerId: UUID?
    @State private var selectedCourtId: UUID?
    @State private var date = Date()
    @State private var surface: Surface?
    @State private var isSparring = false
    @State private var sets: [TennisSet] = []
    @State private var end = MatchEnd.normal
    @State private var winnerIsMe = true
    @State private var notes = ""

    // Fields for the set being entered (empty at start)
    @State private var myGamesText = ""
    @State private var playerGamesText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Match") {
                    PlayerPicker(players: playersViewModel.players, selectedPlayerId: $selectedPlayerId)
                    CourtPicker(courts: courtsViewModel.courts, selectedCourtId: $selectedCourtId)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    SurfacePicker(selectedSurface: $surface)
                    Toggle("Sparring", isOn: $isSparring)
                }

                Section("Match ending") {
                    Picker("Ending", selection: $end) {
                        Text("Normal").tag(MatchEnd.normal)
                        Text("Walkover").tag(MatchEnd.walkover)
                        Text("Retirement").tag(MatchEnd.retirement)
                    }
                    .pickerStyle(.segmented)
                    .segmentedPickerAccessibility(label: "Match ending", selection: $end)

                    if end != .normal {
                        Picker("Winner", selection: $winnerIsMe) {
                            Text("Me").tag(true)
                            Text("Player").tag(false)
                        }
                    }
                }

                // No sets are entered for a walkover
                if end != .walkover {
                    Section("Sets") {
                        ForEach(sets.indices, id: \.self) { index in
                            SetRow(number: index + 1, set: sets[index])
                        }
                        .onDelete { indexes in
                            sets.remove(atOffsets: indexes)
                        }

                        HStack {
                            TextField("Me", text: $myGamesText)
                                .multilineTextAlignment(.center)
                                .accessibilityLabel("My games")
                            Text(":")
                                .accessibilityHidden(true)
                            TextField("Player", text: $playerGamesText)
                                .multilineTextAlignment(.center)
                                .accessibilityLabel("Player's games")
                            Button("Add set") {
                                addSet()
                            }
                            .disabled(Int(myGamesText) == nil || Int(playerGamesText) == nil)
                        }
                    }
                }

                Section("Notes") {
                    TextField("Match description, conclusions", text: $notes, axis: .vertical)
                        .accessibilityLabel("Notes")
                        .lineLimit(3...10)
                }
            }
            .navigationTitle(match == nil ? "New match" : "Edit match")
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
                    .disabled(!canSave)
                }
            }
            .onAppear {
                fillForm()
            }
        }
    }

    // Fills the fields with the data of the edited or planned match
    func fillForm() {
        if let match = match {
            selectedPlayerId = match.playerId
            selectedCourtId = match.courtId
            date = match.date
            surface = match.surface
            isSparring = match.isSparring
            sets = match.sets
            end = match.end
            winnerIsMe = match.iWon
            notes = match.notes
        }
        if let plannedMatch = plannedMatch {
            selectedPlayerId = plannedMatch.playerId
            selectedCourtId = plannedMatch.courtId
            date = plannedMatch.date
            surface = plannedMatch.surface
            isSparring = plannedMatch.isSparring
            notes = plannedMatch.notes
        }
    }

    // Saving is allowed when a player and a court are chosen
    // and a normal match has at least one set
    var canSave: Bool {
        if selectedPlayerId == nil || selectedCourtId == nil {
            return false
        }
        if end == .normal && sets.isEmpty {
            return false
        }
        return true
    }

    func addSet() {
        if let myGames = Int(myGamesText), let playerGames = Int(playerGamesText) {
            sets.append(TennisSet(myGames: myGames, playerGames: playerGames))
            myGamesText = ""
            playerGamesText = ""
        }
    }

    func save() {
        if let playerId = selectedPlayerId, let courtId = selectedCourtId {
            if var editedMatch = match {
                editedMatch.playerId = playerId
                editedMatch.courtId = courtId
                editedMatch.date = date
                editedMatch.surface = surface
                editedMatch.isSparring = isSparring
                editedMatch.sets = sets
                editedMatch.end = end
                editedMatch.notes = notes
                viewModel.updateMatch(match: editedMatch, winnerIsMe: winnerIsMe)
            } else {
                viewModel.addMatch(playerId: playerId, courtId: courtId, date: date,
                                   surface: surface, isSparring: isSparring,
                                   sets: sets, end: end, winnerIsMe: winnerIsMe, notes: notes)

                // The match has been played, so it is no longer planned
                if let plannedMatch = plannedMatch, let plannedMatchesViewModel = plannedMatchesViewModel {
                    plannedMatchesViewModel.deletePlannedMatch(match: plannedMatch)
                }
            }
            dismiss()
        }
    }
}

#Preview {
    MatchFormView(viewModel: MatchesViewModel(),
                  playersViewModel: PlayersViewModel(),
                  courtsViewModel: CourtsViewModel())
}
