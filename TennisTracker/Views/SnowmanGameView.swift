import SwiftUI

// Game screen: tap the snowman (or the Serve button) to serve its balls one by one.
// Served balls turn into green tennis balls. The screen shows the rules, which ball is next,
// the result of the last serve, the recent serves and the statistics.
struct SnowmanGameView: View {
    @State private var viewModel = SnowmanGameViewModel()

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [AppColors.nightSkyTop, AppColors.nightSkyBottom],
                               startPoint: .top,
                               endPoint: .bottom)
                    .ignoresSafeArea()
                Snowfall()
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        rulesCard
                        snowman
                        progressSteps
                        statusCard
                        statistics
                        actionButton
                    }
                    .padding()
                }
            }
            .navigationTitle("Snowman serve")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New game", systemImage: "arrow.counterclockwise") {
                        withAnimation {
                            viewModel.reset()
                        }
                    }
                    .disabled(viewModel.serves == 0)
                }
            }
        }
        // The game always uses the dark "winter night" look
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(trigger: viewModel.serves) { _, newValue in
            if newValue == 0 {
                return nil
            }
            return viewModel.lastResult == .inBox ? .success : .error
        }
        .onChange(of: viewModel.serves) { _, newValue in
            // VoiceOver reads the result of every serve
            if newValue > 0 {
                AccessibilityNotification.Announcement("\(viewModel.statusTitle) \(viewModel.message)").post()
            }
        }
    }

    // MARK: - Parts of the screen

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("How to play", systemImage: "snowflake")
                .font(.headline)
            Text("Serve all \(viewModel.ballCount) snowballs in a row, starting from the bottom. "
                 + "Each serve lands in with a 50% chance. One fault and the snowman melts, so you start again.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    private var snowman: some View {
        SnowmanFigure(servedBalls: viewModel.servedBalls, isWon: viewModel.isWon)
            .keyframeAnimator(initialValue: 0.0, trigger: viewModel.faults) { content, offset in
                content.offset(x: reduceMotion ? 0 : offset)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(-12, duration: 0.06)
                    LinearKeyframe(12, duration: 0.08)
                    LinearKeyframe(-8, duration: 0.08)
                    LinearKeyframe(6, duration: 0.08)
                    SpringKeyframe(0, duration: 0.2)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                serve()
            }
            // VoiceOver: "Snowman, 1 of 3 balls served, next: middle ball, button"
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Snowman")
            .accessibilityValue(snowmanDescription)
            .accessibilityHint(viewModel.isWon ? "" : "Double tap to serve")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                serve()
            }
    }

    // One step for every ball: served, next or waiting
    private var progressSteps: some View {
        HStack(spacing: 8) {
            ForEach(0..<viewModel.ballCount, id: \.self) { number in
                let isServed = number < viewModel.servedBalls
                let isNext = number == viewModel.servedBalls
                VStack(spacing: 4) {
                    Image(systemName: isServed ? "checkmark.circle.fill" : (isNext ? "circle.dotted" : "circle"))
                        .font(.title2)
                        .foregroundStyle(isServed ? AppColors.win : (isNext ? .white : .secondary))
                        .symbolEffect(.pulse, isActive: isNext && !reduceMotion)
                        .contentTransition(.symbolEffect(.replace))
                    Text(viewModel.ballNames[number])
                        .font(.caption.weight(.semibold))
                    Text(isServed ? "Served" : (isNext ? "Next" : "Waiting"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isNext ? Color.white.opacity(0.08) : .clear, in: .rect(cornerRadius: 14))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(viewModel.ballNames[number]) ball")
                .accessibilityValue(isServed ? "Served" : (isNext ? "Next to serve" : "Waiting"))
            }
        }
        .padding(6)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: statusIcon)
                    .font(.largeTitle)
                    .foregroundStyle(statusColor)
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.bounce, value: viewModel.serves)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.statusTitle)
                        .font(.title3.bold())
                        .contentTransition(.opacity)
                    Text(viewModel.message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }

            if !viewModel.history.isEmpty {
                Divider()
                serveHistory
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .glassEffect(.regular.tint(statusColor.opacity(0.25)), in: .rect(cornerRadius: 20))
        .animation(.easeInOut, value: viewModel.serves)
    }

    // Dots for the recent serves in this game: green = in, red = out
    private var serveHistory: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Recent serves")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(Array(viewModel.history.enumerated()), id: \.offset) { _, result in
                    Image(systemName: result == .inBox ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(result == .inBox ? AppColors.win : AppColors.loss)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Recent serves")
        .accessibilityValue(viewModel.history.map { $0 == .inBox ? "In" : "Out" }.joined(separator: ", "))
    }

    private var statistics: some View {
        HStack(spacing: 12) {
            StatTile(title: "Serves", value: "\(viewModel.serves)", systemImage: "tennisball.fill")
            StatTile(title: "Best streak", value: "\(viewModel.bestStreak)/\(viewModel.ballCount)", systemImage: "flame.fill")
            StatTile(title: "Snowmen", value: "\(viewModel.gamesWon)", systemImage: "trophy.fill")
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        if viewModel.isWon {
            Button {
                withAnimation {
                    viewModel.reset()
                }
            } label: {
                Label("Play again", systemImage: "arrow.counterclockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .tint(AppColors.festiveGreen)
            .controlSize(.large)
        } else {
            Button {
                serve()
            } label: {
                Label("Serve the \(viewModel.ballNames[viewModel.servedBalls].lowercased()) ball",
                      systemImage: "tennis.racket")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .tint(AppColors.festiveRed)
            .controlSize(.large)
        }
    }

    // MARK: - Helpers

    private func serve() {
        withAnimation {
            viewModel.serve()
        }
    }

    private var snowmanDescription: String {
        let served = "\(viewModel.servedBalls) of \(viewModel.ballCount) balls served"
        if viewModel.isWon {
            return served
        }
        return "\(served), next: \(viewModel.ballNames[viewModel.servedBalls].lowercased()) ball"
    }

    private var statusIcon: String {
        if viewModel.isWon {
            return "trophy.fill"
        }
        switch viewModel.lastResult {
        case .none:
            return "snowflake"
        case .inBox:
            return "checkmark.circle.fill"
        case .out:
            return "xmark.circle.fill"
        }
    }

    private var statusColor: Color {
        if viewModel.isWon {
            return AppColors.festiveGold
        }
        switch viewModel.lastResult {
        case .none:
            return .cyan
        case .inBox:
            return AppColors.win
        case .out:
            return AppColors.loss
        }
    }
}

// Small tile with one number, e.g. "Serves: 4"
private struct StatTile: View {
    var title: String
    var value: String
    var systemImage: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: systemImage)
                .foregroundStyle(AppColors.festiveGold)
            Text(value)
                .font(.title3.bold())
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassEffect(.regular, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}

#Preview {
    SnowmanGameView()
}
