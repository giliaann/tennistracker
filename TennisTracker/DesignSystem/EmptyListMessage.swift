import SwiftUI

// Message shown in place of an empty list, e.g. "No matches".
// VoiceOver reads it as one item: label "Information", value "No matches, Add your first match…".
struct EmptyListMessage: View {
    var title: String
    var systemImage: String
    var description: String = ""

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            if !description.isEmpty {
                Text(description)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Information")
        .accessibilityValue(description.isEmpty ? title : "\(title), \(description)")
    }
}

#Preview {
    EmptyListMessage(title: "No matches",
                     systemImage: "tennisball",
                     description: "Add your first match with the + button")
}
