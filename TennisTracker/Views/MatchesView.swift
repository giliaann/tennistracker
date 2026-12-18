import SwiftUI

// List of played matches with an add button
struct MatchesView: View {
    var viewModel: MatchesViewModel
    var playersViewModel: PlayersViewModel
    var courtsViewModel: CourtsViewModel
    @State private var showAddMatch = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.matches) { match in
                    NavigationLink {
                        MatchDetailView(match: match,
                                        viewModel: viewModel,
                                        playersViewModel: playersViewModel,
                                        courtsViewModel: courtsViewModel)
                    } label: {
                        VStack(alignment: .leading) {
                            HStack {
                                Text(playersViewModel.playerName(id: match.playerId))
                                    .font(.headline)
                                if match.isSparring {
                                    SparringTag()
                                }
                            }
                            ResultText(text: match.scoreText, isWin: match.iWon)
                            Text("\(courtsViewModel.courtName(id: match.courtId)), \(match.date.formatted(date: .numeric, time: .omitted))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        // VoiceOver reads the whole row at once: what it is, then its content
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(match.isSparring ? "Sparring" : "Match")
                        .accessibilityValue(spokenDetails(match: match))
                    }
                }
            }
            .overlay {
                if viewModel.matches.isEmpty {
                    EmptyListMessage(title: "No matches",
                                     systemImage: "tennisball",
                                     description: "Add your first match with the + button")
                }
            }
            .navigationTitle("Played matches")
            .toolbar {
                Button("Add match", systemImage: "plus") {
                    showAddMatch = true
                }
            }
            .sheet(isPresented: $showAddMatch) {
                MatchFormView(viewModel: viewModel,
                              playersViewModel: playersViewModel,
                              courtsViewModel: courtsViewModel)
            }
        }
    }

    // Row content for VoiceOver, e.g. "Mark Brown, Win, 6 to 4, 6 to 3, Court A, 18 December 2026"
    func spokenDetails(match: Match) -> String {
        var parts: [String] = []
        parts.append(playersViewModel.playerName(id: match.playerId))
        parts.append(match.iWon ? "Win" : "Loss")
        parts.append(match.spokenScoreText)
        parts.append(courtsViewModel.courtName(id: match.courtId))
        parts.append(match.date.formatted(date: .long, time: .omitted))
        return parts.joined(separator: ", ")
    }
}

#Preview {
    MatchesView(viewModel: MatchesViewModel(),
                playersViewModel: PlayersViewModel(),
                courtsViewModel: CourtsViewModel())
}
