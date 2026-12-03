import SwiftUI

// Shows the text, or "None" when the text is empty
struct ValueOrNoneText: View {
    var text: String

    var body: some View {
        Text(text.isEmpty ? "None" : text)
    }
}

#Preview {
    VStack {
        ValueOrNoneText(text: "+48 600 100 200")
        ValueOrNoneText(text: "")
    }
}
