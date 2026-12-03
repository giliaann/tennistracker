import SwiftUI

// Statistics calculated from the played and planned matches.
// The filter at the top chooses: all matches, only matches or only sparrings.
struct StatisticsView: View {
    var matchesViewModel: MatchesViewModel
    var plannedMatchesViewModel: PlannedMatchesViewModel
    @State private var filter = MatchFilter.all

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Show", selection: $filter) {
                        Text(MatchFilter.all.rawValue).tag(MatchFilter.all)
                        Text(MatchFilter.competitive.rawValue).tag(MatchFilter.competitive)
                        Text(MatchFilter.sparring.rawValue).tag(MatchFilter.sparring)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Matches") {
                    LabeledContent("Played", value: "\(matchesViewModel.playedCount(filter: filter))")
                    LabeledContent("Planned", value: "\(plannedMatchesViewModel.plannedCount(filter: filter))")
                }

                Section("Results") {
                    LabeledContent("Won") {
                        ResultText(text: "\(matchesViewModel.wonCount(filter: filter))", isWin: true)
                    }
                    LabeledContent("Lost") {
                        ResultText(text: "\(matchesViewModel.lostCount(filter: filter))", isWin: false)
                    }
                }
            }
            .navigationTitle("Statistics")
        }
    }
}

#Preview {
    StatisticsView(matchesViewModel: MatchesViewModel(),
                   plannedMatchesViewModel: PlannedMatchesViewModel())
}
