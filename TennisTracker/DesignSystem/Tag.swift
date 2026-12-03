import SwiftUI

// A small colored label in the shape of a capsule
struct Tag: View {
    var text: String
    var color: Color

    var body: some View {
        Text(text)
            .font(.caption)
            .padding(.vertical, 4)
            .padding(.horizontal, 10)
            .foregroundStyle(color)
            .background(color.opacity(0.15), in: Capsule())
    }
}

#Preview {
    HStack {
        Tag(text: "Sparring", color: AppColors.sparring)
        Tag(text: "Clay", color: .orange)
    }
}
