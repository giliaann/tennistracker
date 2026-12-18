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
                        // VoiceOver reads the whole row at once: what it is, then its content
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(match.isSparring ? "Planned sparring" : "Planned match")
                        .accessibilityValue(spokenDetails(match: match))
                    }
                }
            }
            .overlay {
                if viewModel.plannedMatches.isEmpty {
                    EmptyListMessage(title: "No planned matches",
                                     systemImage: "calendar",
                                     description: "Plan a match with the + button")
                }
            }
            .navigationTitle("Planned matches")
            .toolbar {
                Button("Plan a match", systemImage: "plus") {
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

    // Row content for VoiceOver, e.g. "Mark Brown, 20 December 2026 at 18:00, Court A"
    func spokenDetails(match: PlannedMatch) -> String {
        var parts: [String] = []
        parts.append(playersViewModel.playerName(id: match.playerId))
        parts.append(match.date.formatted(date: .long, time: .shortened))
        parts.append(courtsViewModel.courtName(id: match.courtId))
        return parts.joined(separator: ", ")
    }
}

#Preview {
    PlannedMatchesView(viewModel: PlannedMatchesViewModel(),
                       matchesViewModel: MatchesViewModel(),
                       playersViewModel: PlayersViewModel(),
                       courtsViewModel: CourtsViewModel())
}
