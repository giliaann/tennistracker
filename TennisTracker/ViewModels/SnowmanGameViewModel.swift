import Foundation
import Observation

// Snowman serve game: each tap serves the next ball of the snowman (from the bottom).
// A ball lands in the service box with probability 0.5.
// A miss starts the snowman from the beginning, three good serves in a row win the game.
@Observable
class SnowmanGameViewModel {
    let ballCount = 3
    var servedBalls = 0
    var message = "Tap the snowman to serve"

    var isWon: Bool {
        return servedBalls == ballCount
    }

    func serve() {
        if isWon {
            return
        }
        if Double.random(in: 0..<1) < 0.5 {
            servedBalls += 1
            message = isWon ? "You won! The whole snowman is served." : "In! Serve the next ball."
        } else {
            servedBalls = 0
            message = "Out! Start again from the bottom."
        }
    }

    func reset() {
        servedBalls = 0
        message = "Tap the snowman to serve"
    }
}
