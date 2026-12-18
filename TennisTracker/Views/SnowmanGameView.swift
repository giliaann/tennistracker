import SwiftUI

// Game screen: tap the snowman to serve its balls one by one.
// Served balls turn green.
struct SnowmanGameView: View {
    @State private var viewModel = SnowmanGameViewModel()

    // Ball sizes from the top (head) to the bottom
    private let ballSizes: [CGFloat] = [70, 100, 130]

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                VStack(spacing: 0) {
                    ForEach(0..<ballSizes.count, id: \.self) { index in
                        // Balls are served from the bottom, so the bottom ball has number 0
                        let ballNumber = ballSizes.count - 1 - index
                        Circle()
                            .fill(ballNumber < viewModel.servedBalls ? AppColors.win : Color.white)
                            .stroke(Color.gray, lineWidth: 2)
                            .frame(width: ballSizes[index], height: ballSizes[index])
                    }
                }
                .onTapGesture {
                    viewModel.serve()
                }
                // VoiceOver: "Snowman, 1 of 3 balls served, button"
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Snowman")
                .accessibilityValue("\(viewModel.servedBalls) of \(viewModel.ballCount) balls served")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction {
                    viewModel.serve()
                }

                Text(viewModel.message)
                    .font(.headline)

                if viewModel.isWon {
                    Button("Play again") {
                        viewModel.reset()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("Snowman serve")
        }
    }
}

#Preview {
    SnowmanGameView()
}
