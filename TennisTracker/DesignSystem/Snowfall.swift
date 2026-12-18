import SwiftUI

// Decorative falling snow, drawn with Canvas.
// With "Reduce Motion" turned on the flakes stay still.
struct Snowfall: View {
    var flakeCount = 70

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<flakeCount {
                    let seed = Double(index)
                    let radius = 1 + pseudoRandom(seed + 0.3) * 2.5
                    // Bigger flakes are closer, so they fall faster
                    let speed = 15 + radius * 12
                    let height = size.height + 10
                    let y = (pseudoRandom(seed + 0.1) * height + time * speed)
                        .truncatingRemainder(dividingBy: height) - 5
                    let x = pseudoRandom(seed + 0.2) * size.width + sin(time * 0.8 + seed) * 12
                    let flake = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                    let opacity = 0.35 + pseudoRandom(seed + 0.4) * 0.55
                    context.fill(Path(ellipseIn: flake), with: .color(.white.opacity(opacity)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // Always the same number from 0 to 1 for the same seed, so the flakes do not jump between frames
    private func pseudoRandom(_ seed: Double) -> Double {
        let value = sin(seed * 12.9898) * 43758.5453
        return value - floor(value)
    }
}

#Preview {
    Snowfall()
        .background(AppColors.nightSkyTop)
}
