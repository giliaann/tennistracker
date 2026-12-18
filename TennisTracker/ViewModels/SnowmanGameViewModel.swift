import Foundation
import Observation

// Result of a single serve
enum ServeResult {
    case inBox
    case out
}

// Snowman serve game: each tap serves the next ball of the snowman (from the bottom).
// A ball lands in the service box with probability 0.5.
// A miss starts the snowman from the beginning, three good serves in a row win the game.
@Observable
class SnowmanGameViewModel {
    let ballCount = 3
    // Names of the balls, from the bottom (number 0) to the head
    let ballNames = ["Bottom", "Middle", "Head"]
    // How many serves are kept in the history
    let historyLimit = 10

    var servedBalls = 0
    var lastResult: ServeResult? = nil
    // Serves in the current game
    var serves = 0
    // All faults since the screen was opened, used to start the "shake" animation
    var faults = 0
    // Results of the last serves in the current game, the newest is last
    var history: [ServeResult] = []
    // Kept between games
    var gamesWon = 0
    var bestStreak = 0

    var isWon: Bool {
        return servedBalls == ballCount
    }

    // Short headline of the current state, e.g. "In!"
    var statusTitle: String {
        if isWon {
            return "Snowman served!"
        }
        switch lastResult {
        case .none:
            return "Ready to serve"
        case .inBox:
            return "In!"
        case .out:
            return "Out!"
        }
    }

    // Longer description of what happened and what to do next
    var message: String {
        if isWon {
            let word = serves == 1 ? "serve" : "serves"
            return "All \(ballCount) balls landed in. It took you \(serves) \(word)."
        }
        let next = ballNames[servedBalls].lowercased()
        switch lastResult {
        case .none:
            return "Tap the snowman or the Serve button to serve the \(next) ball."
        case .inBox:
            return "Ball \(servedBalls) of \(ballCount) is in. Now serve the \(next) ball."
        case .out:
            return "Fault! The snowman melted, start again from the bottom ball."
        }
    }

    func serve() {
        if isWon {
            return
        }
        serves += 1
        let result: ServeResult = Double.random(in: 0..<1) < 0.5 ? .inBox : .out
        if result == .inBox {
            servedBalls += 1
            bestStreak = max(bestStreak, servedBalls)
            if isWon {
                gamesWon += 1
            }
        } else {
            servedBalls = 0
            faults += 1
        }
        lastResult = result
        history.append(result)
        if history.count > historyLimit {
            history.removeFirst()
        }
    }

    // Starts a new game, the number of won games and the best streak stay
    func reset() {
        servedBalls = 0
        lastResult = nil
        serves = 0
        history = []
    }
}
