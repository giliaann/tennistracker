import SwiftUI

// One line with a label and a value, e.g. "Player: Anna Nowak".
// VoiceOver reads the label and the value separately: "Player, Anna Nowak".
struct DetailRow: View {
    var label: String
    var value: String

    var body: some View {
        Text("\(label): \(value)")
            .accessibilityLabel(label)
            .accessibilityValue(value)
    }
}

#Preview {
    List {
        DetailRow(label: "Player", value: "Anna Nowak")
        DetailRow(label: "Type", value: "Sparring")
    }
}
