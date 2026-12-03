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

            TextField(title, text: $text)
                .textFieldStyle(.plain)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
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
