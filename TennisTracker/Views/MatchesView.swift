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
                    }
                }
            }
            .overlay {
                if viewModel.matches.isEmpty {
                    ContentUnavailableView("No matches",
                                           systemImage: "tennisball",
                                           description: Text("Add your first match with the + button"))
                }
            }
            .navigationTitle("Played matches")
            .toolbar {
                Button("Add", systemImage: "plus") {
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
}

#Preview {
    MatchesView(viewModel: MatchesViewModel(),
                playersViewModel: PlayersViewModel(),
                courtsViewModel: CourtsViewModel())
}
