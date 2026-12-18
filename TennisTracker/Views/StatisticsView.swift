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
                    .segmentedPickerAccessibility(label: "Filter", selection: $filter)
                }

                Section("Matches") {
                    LabeledContent("Played", value: "\(matchesViewModel.playedCount(filter: filter))")
                        .statisticAccessibility(label: "Played matches", value: matchesViewModel.playedCount(filter: filter))
                    LabeledContent("Planned", value: "\(plannedMatchesViewModel.plannedCount(filter: filter))")
                        .statisticAccessibility(label: "Planned matches", value: plannedMatchesViewModel.plannedCount(filter: filter))
                }

                Section("Results") {
                    LabeledContent("Won") {
                        ResultText(text: "\(matchesViewModel.wonCount(filter: filter))", isWin: true)
                    }
                    .statisticAccessibility(label: "Won matches", value: matchesViewModel.wonCount(filter: filter))
                    LabeledContent("Lost") {
                        ResultText(text: "\(matchesViewModel.lostCount(filter: filter))", isWin: false)
                    }
                    .statisticAccessibility(label: "Lost matches", value: matchesViewModel.lostCount(filter: filter))
                }
            }
            .navigationTitle("Statistics")
        }
    }
}

extension View {
    // One statistic for VoiceOver, e.g. label "Won matches", value "3"
    func statisticAccessibility(label: String, value: Int) -> some View {
        self
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue("\(value)")
    }
}

#Preview {
    StatisticsView(matchesViewModel: MatchesViewModel(),
                   plannedMatchesViewModel: PlannedMatchesViewModel())
}
