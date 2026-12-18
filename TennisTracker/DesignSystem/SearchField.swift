import SwiftUI

// A search field in the style of the system search bar:
// icon, text field and a button that clears the text
struct SearchField: View {
    var title: String
    var systemImage: String
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: systemImage)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)   // only decoration, the field has its own label

            TextField(title, text: $text)
                .textFieldStyle(.plain)
                // VoiceOver: label "Search bar", value "Search by location" (and the typed text, if any)
                .accessibilityLabel("Search bar")
                .accessibilityValue(text.isEmpty ? title : "\(title), \(text)")

            if !text.isEmpty {
                Button("Clear text", systemImage: "xmark.circle.fill") {
                    text = ""
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(.secondary)
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(.fill.tertiary, in: Capsule())
    }
}

#Preview {
    SearchField(title: "Search by name", systemImage: "magnifyingglass", text: .constant(""))
        .padding()
}
