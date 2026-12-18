import SwiftUI

// List of players with two search fields and an add button
struct PlayersView: View {
    var viewModel: PlayersViewModel
    var matchesViewModel: MatchesViewModel
    var plannedMatchesViewModel: PlannedMatchesViewModel
    @State private var showAddPlayer = false
    @State private var nameSearchText = ""
    @State private var locationSearchText = ""

    var body: some View {
        let foundPlayers = viewModel.searchPlayers(nameText: nameSearchText, locationText: locationSearchText)

        NavigationStack {
            VStack {
                // Search fields are always visible above the list
                VStack(spacing: 8) {
                    SearchField(title: "Search by name", systemImage: "magnifyingglass", text: $nameSearchText)
                    SearchField(title: "Search by location", systemImage: "mappin.and.ellipse", text: $locationSearchText)
                }
                .padding(.horizontal)

                List(foundPlayers) { player in
                    NavigationLink {
                        PlayerDetailView(viewModel: viewModel,
                                         matchesViewModel: matchesViewModel,
                                         plannedMatchesViewModel: plannedMatchesViewModel,
                                         playerId: player.id)
                    } label: {
                        // Name on the left, locations on the right in a lighter color
                        LabeledContent(player.name, value: player.locations.joined(separator: ", "))
                            // VoiceOver: "Player, Mark Brown, Warsaw"
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel("Player")
                            .accessibilityValue(([player.name] + player.locations).joined(separator: ", "))
                    }
                }
                .listStyle(.plain)
                .overlay {
                    if foundPlayers.isEmpty {
                        EmptyListMessage(title: "No players found", systemImage: "magnifyingglass")
                    }
                }
            }
            .navigationTitle("Players")
            .toolbar {
                Button("Add player", systemImage: "plus") {
                    showAddPlayer = true
                }
            }
            .sheet(isPresented: $showAddPlayer) {
                PlayerFormView(viewModel: viewModel)
            }
        }
    }
}

#Preview {
    PlayersView(viewModel: PlayersViewModel(),
                matchesViewModel: MatchesViewModel(),
                plannedMatchesViewModel: PlannedMatchesViewModel())
}
