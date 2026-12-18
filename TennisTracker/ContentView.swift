import SwiftUI

// Main view with the tab bar at the bottom.
// The ViewModels are created here so that different screens share the same data
// (e.g. the match form needs the list of players and courts).
struct ContentView: View {
    @State private var courtsViewModel = CourtsViewModel()
    @State private var playersViewModel = PlayersViewModel()
    @State private var matchesViewModel = MatchesViewModel()
    @State private var plannedMatchesViewModel = PlannedMatchesViewModel()

    var body: some View {
        TabView {
            Tab("Courts", systemImage: "map") {
                CourtsView(viewModel: courtsViewModel,
                           matchesViewModel: matchesViewModel,
                           plannedMatchesViewModel: plannedMatchesViewModel)
            }
            Tab("Statistics", systemImage: "chart.bar") {
                StatisticsView(matchesViewModel: matchesViewModel,
                               plannedMatchesViewModel: plannedMatchesViewModel)
            }
            Tab("Played", systemImage: "list.bullet") {
                MatchesView(viewModel: matchesViewModel,
                            playersViewModel: playersViewModel,
                            courtsViewModel: courtsViewModel)
            }
            Tab("Planned", systemImage: "calendar") {
                PlannedMatchesView(viewModel: plannedMatchesViewModel,
                                   matchesViewModel: matchesViewModel,
                                   playersViewModel: playersViewModel,
                                   courtsViewModel: courtsViewModel)
            }
            Tab("Players", systemImage: "person.2") {
                PlayersView(viewModel: playersViewModel,
                            matchesViewModel: matchesViewModel,
                            plannedMatchesViewModel: plannedMatchesViewModel)
            }
            Tab("Game", systemImage: "snowflake") {
                SnowmanGameView()
            }
        }
    }
}


