import SwiftUI

// List of planned matches with an add button
struct PlannedMatchesView: View {
    var viewModel: PlannedMatchesViewModel
    var matchesViewModel: MatchesViewModel
    var playersViewModel: PlayersViewModel
    var courtsViewModel: CourtsViewModel
    @State private var showAddPlannedMatch = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.plannedMatches) { match in
                    NavigationLink {
                        PlannedMatchDetailView(match: match,
                                               viewModel: viewModel,
                                               matchesViewModel: matchesViewModel,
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
                            Text(match.date.formatted(date: .numeric, time: .shortened))
                            Text(courtsViewModel.courtName(id: match.courtId))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .overlay {
                if viewModel.plannedMatches.isEmpty {
                    ContentUnavailableView("No planned matches",
                                           systemImage: "calendar",
                                           description: Text("Plan a match with the + button"))
                }
            }
            .navigationTitle("Planned matches")
            .toolbar {
                Button("Add", systemImage: "plus") {
                    showAddPlannedMatch = true
                }
            }
            .sheet(isPresented: $showAddPlannedMatch) {
                PlannedMatchFormView(viewModel: viewModel,
                                     playersViewModel: playersViewModel,
                                     courtsViewModel: courtsViewModel)
            }
        }
    }
}

#Preview {
    PlannedMatchesView(viewModel: PlannedMatchesViewModel(),
                       matchesViewModel: MatchesViewModel(),
                       playersViewModel: PlayersViewModel(),
                       courtsViewModel: CourtsViewModel())
}
