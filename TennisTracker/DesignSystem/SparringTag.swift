import SwiftUI

// A tag that marks a match as a sparring
struct SparringTag: View {
    var body: some View {
        Tag(text: "Sparring", color: AppColors.sparring)
    }
}

#Preview {
    SparringTag()
}
