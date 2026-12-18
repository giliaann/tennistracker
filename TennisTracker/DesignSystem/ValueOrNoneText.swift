import SwiftUI

// Shows the text, or "None" when the text is empty.
// label says what the text is (e.g. "Phone number"); VoiceOver reads it as "Phone number, +48 600 100 200".
struct ValueOrNoneText: View {
    var label: String
    var text: String

    var body: some View {
        let shownText = text.isEmpty ? "None" : text

        Text(shownText)
            .accessibilityLabel(label)
            .accessibilityValue(shownText)
    }
}

#Preview {
    VStack {
        ValueOrNoneText(label: "Phone number", text: "+48 600 100 200")
        ValueOrNoneText(label: "Notes", text: "")
    }
}
