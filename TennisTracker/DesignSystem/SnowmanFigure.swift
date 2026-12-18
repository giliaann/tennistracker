import SwiftUI

// Drawing of the Christmas snowman: top hat with holly, face, scarf, twig arms and buttons.
// A served ball turns into a green tennis ball. When all balls are served a star appears above the hat.
// The figure is only a picture, the game screen adds the VoiceOver description.
struct SnowmanFigure: View {
    var servedBalls: Int
    var isWon: Bool

    // Ball sizes from the top (head) to the bottom
    private let ballSizes: [CGFloat] = [70, 100, 130]

    var body: some View {
        VStack(spacing: -12) {
            ball(index: 0)
                .overlay { SnowmanFace() }
                .overlay(alignment: .top) {
                    VStack(spacing: 2) {
                        if isWon {
                            Image(systemName: "star.fill")
                                .font(.title)
                                .foregroundStyle(AppColors.festiveGold)
                                .shadow(color: AppColors.festiveGold, radius: 10)
                                .transition(.scale.combined(with: .opacity))
                        }
                        TopHat()
                    }
                    .alignmentGuide(.top) { dimensions in dimensions[.bottom] - 10 }
                }
                .overlay(alignment: .bottom) {
                    Scarf()
                        .offset(y: 8)
                }
                .zIndex(2)

            ball(index: 1)
                .overlay { CoalButtons() }
                .background {
                    TwigArms()
                        .stroke(Color.brown, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 220, height: 60)
                }
                .zIndex(1)

            ball(index: 2)
                .background(alignment: .bottom) {
                    // Snowdrift under the snowman
                    Ellipse()
                        .fill(.white.opacity(0.9))
                        .frame(width: 280, height: 36)
                        .offset(y: 14)
                        .blur(radius: 1)
                }
                .overlay(alignment: .bottomTrailing) {
                    HStack(alignment: .bottom, spacing: 4) {
                        Image(systemName: "gift.fill")
                            .font(.title)
                            .foregroundStyle(AppColors.festiveRed)
                        Image(systemName: "gift.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.festiveGreen)
                    }
                    .offset(x: 80, y: 6)
                }
        }
        .padding(.top, 60)
        .padding(.bottom, 20)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: servedBalls)
    }

    private func ball(index: Int) -> some View {
        let size = ballSizes[index]
        // Balls are served from the bottom, so the bottom ball has number 0
        let ballNumber = ballSizes.count - 1 - index
        let isServed = ballNumber < servedBalls
        let colors: [Color] = isServed
            ? [Color(red: 0.85, green: 1.0, blue: 0.45), AppColors.win]
            : [.white, Color(red: 0.8, green: 0.87, blue: 0.96)]

        return Circle()
            .fill(RadialGradient(colors: colors,
                                 center: UnitPoint(x: 0.35, y: 0.3),
                                 startRadius: 0,
                                 endRadius: size * 0.75))
            .overlay {
                if isServed {
                    TennisSeam()
                        .stroke(.white.opacity(0.8), lineWidth: 3)
                        .clipShape(Circle())
                }
            }
            .frame(width: size, height: size)
            .shadow(color: isServed ? AppColors.win.opacity(0.7) : .white.opacity(0.25),
                    radius: isServed ? 16 : 6)
            .scaleEffect(isServed ? 1.04 : 1)
    }
}

// Black top hat with a red band and a holly sprig
private struct TopHat: View {
    private let hatColor = Color(white: 0.1)

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 4)
                .fill(hatColor)
                .frame(width: 44, height: 38)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(AppColors.festiveRed)
                        .frame(height: 8)
                        .padding(.bottom, 4)
                }
                .overlay(alignment: .bottomTrailing) {
                    Holly()
                        .offset(x: 6, y: -2)
                }
            Capsule()
                .fill(hatColor)
                .frame(width: 70, height: 8)
        }
    }
}

// Two leaves and three red berries
private struct Holly: View {
    var body: some View {
        ZStack {
            Ellipse()
                .fill(AppColors.festiveGreen)
                .frame(width: 14, height: 7)
                .rotationEffect(.degrees(-30))
                .offset(x: -6, y: -2)
            Ellipse()
                .fill(AppColors.festiveGreen)
                .frame(width: 14, height: 7)
                .rotationEffect(.degrees(30))
                .offset(x: 6, y: -2)
            HStack(spacing: 1) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(Color.red)
                        .frame(width: 5, height: 5)
                }
            }
        }
    }
}

// Coal eyes, carrot nose and a coal smile
private struct SnowmanFace: View {
    // Vertical offsets of the smile dots, they form an arc
    private let smileOffsets: [CGFloat] = [0, 3, 4, 3, 0]

    var body: some View {
        ZStack {
            HStack(spacing: 16) {
                Circle().frame(width: 8, height: 8)
                Circle().frame(width: 8, height: 8)
            }
            .foregroundStyle(Color(white: 0.1))
            .offset(y: -10)

            CarrotNose()
                .fill(Color.orange)
                .frame(width: 20, height: 8)
                .offset(x: 10, y: 2)

            HStack(spacing: 4) {
                ForEach(0..<smileOffsets.count, id: \.self) { index in
                    Circle()
                        .fill(Color(white: 0.1))
                        .frame(width: 4, height: 4)
                        .offset(y: smileOffsets[index])
                }
            }
            .offset(y: 14)
        }
    }
}

// Red scarf with a hanging end
private struct Scarf: View {
    private let gradient = LinearGradient(colors: [AppColors.festiveRed, Color(red: 0.6, green: 0.05, blue: 0.12)],
                                          startPoint: .leading,
                                          endPoint: .trailing)

    var body: some View {
        Capsule()
            .fill(gradient)
            .frame(width: 66, height: 13)
            .overlay(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(gradient)
                    .frame(width: 13, height: 32)
                    .rotationEffect(.degrees(-10), anchor: .top)
                    .offset(x: -8, y: 6)
            }
    }
}

// Three coal buttons on the middle ball
private struct CoalButtons: View {
    var body: some View {
        VStack(spacing: 14) {
            ForEach(0..<3, id: \.self) { _ in
                Circle()
                    .fill(Color(white: 0.1))
                    .frame(width: 9, height: 9)
            }
        }
    }
}

// Triangle pointing right
private struct CarrotNose: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// Two twig arms: the left one hangs down, the right one waves
private struct TwigArms: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Left arm with a small twig
        path.move(to: CGPoint(x: rect.midX - 40, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + 4, y: rect.maxY - 4))
        path.move(to: CGPoint(x: rect.minX + 22, y: rect.maxY - 13))
        path.addLine(to: CGPoint(x: rect.minX + 12, y: rect.maxY - 26))
        // Right arm with a small twig
        path.move(to: CGPoint(x: rect.midX + 40, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - 4, y: rect.minY + 2))
        path.move(to: CGPoint(x: rect.maxX - 22, y: rect.minY + 12))
        path.addLine(to: CGPoint(x: rect.maxX - 8, y: rect.minY + 22))
        return path
    }
}

// The curved lines of a tennis ball
private struct TennisSeam: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY),
                          control: CGPoint(x: rect.midX - rect.width * 0.05, y: rect.midY))
        path.move(to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.maxY),
                          control: CGPoint(x: rect.midX + rect.width * 0.05, y: rect.midY))
        return path
    }
}

#Preview {
    HStack {
        SnowmanFigure(servedBalls: 1, isWon: false)
        SnowmanFigure(servedBalls: 3, isWon: true)
    }
    .padding()
    .background(AppColors.nightSkyTop)
}
