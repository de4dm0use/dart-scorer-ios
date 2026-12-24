import Foundation
import SwiftUI

struct ScoredDart: Equatable {
    let field: String
    let points: Int
    let isDouble: Bool
}

struct PlayerState: Identifiable {
    let id = UUID()
    var name: String
    var remaining: Int
    var legs: Int = 0
}

@MainActor
final class X01Game: ObservableObject {
    @Published private(set) var players: [PlayerState] = [
        PlayerState(name: "Player 1", remaining: 501),
        PlayerState(name: "Player 2", remaining: 501)
    ]
    @Published private(set) var currentPlayer = 0
    @Published private(set) var currentTurn: [ScoredDart] = []
    @Published private(set) var statusMessage = "Ready"
    @Published private(set) var isFinished = false
    @Published private(set) var startingScore = 501

    private var history: Snapshot = Snapshot()
    private var turnStartScore = 501
    private var doubleOut = true

    var canUndo: Bool { !history.entries.isEmpty }

    func newGame(startingScore: Int, playerCount: Int = 2, doubleOut: Bool = true) {
        let count = min(max(playerCount, 1), 4)
        self.startingScore = startingScore
        self.doubleOut = doubleOut
        players = (0..<count).map { PlayerState(name: "Player \($0 + 1)", remaining: startingScore) }
        currentPlayer = 0
        currentTurn = []
        isFinished = false
        statusMessage = "Ready"
        turnStartScore = startingScore
        history = Snapshot()
    }

    func add(field: String) {
        guard !isFinished, currentTurn.count < 3,
              let dart = Self.parse(field) else { return }
        if history.entries.isEmpty || history.entries.last?.turnCount != currentTurn.count {
            history.entries.append(snapshot())
        }
        currentTurn.append(dart)
        let total = currentTurn.reduce(0) { $0 + $1.points }
        let remainder = turnStartScore - total
        let bust = remainder < 0 || (doubleOut && remainder == 1) ||
            (doubleOut && remainder == 0 && !dart.isDouble)
        if bust {
            players[currentPlayer].remaining = turnStartScore
            statusMessage = "BUST — score returned"
            return
        }
        players[currentPlayer].remaining = remainder
        if remainder == 0 {
            isFinished = true
            statusMessage = "LEG WON"
        } else if currentTurn.count == 3 {
            statusMessage = "Visit complete"
        } else {
            statusMessage = " \(remainder) remaining"
        }
    }

    func endTurn() {
        guard !currentTurn.isEmpty, !isFinished else { return }
        turnStartScore = players[currentPlayer].remaining
        currentTurn = []
        currentPlayer = (currentPlayer + 1) % players.count
        turnStartScore = players[currentPlayer].remaining
        statusMessage = "Player \(currentPlayer + 1) throwing"
    }

    func undo() {
        guard let previous = history.entries.popLast() else { return }
        players = previous.players
        currentPlayer = previous.currentPlayer
        currentTurn = previous.currentTurn
        statusMessage = previous.statusMessage
        isFinished = previous.isFinished
        turnStartScore = previous.turnStartScore
    }

    private func snapshot() -> Snapshot.Entry {
        Snapshot.Entry(players: players, currentPlayer: currentPlayer,
                       currentTurn: currentTurn, statusMessage: statusMessage,
                       isFinished: isFinished, turnStartScore: turnStartScore,
                       turnCount: currentTurn.count)
    }

    private static func parse(_ raw: String) -> ScoredDart? {
        let value = raw.uppercased().trimmingCharacters(in: .whitespaces)
        if ["MISS", "0", "X"].contains(value) { return ScoredDart(field: "MISS", points: 0, isDouble: false) }
        if ["BULL", "25"].contains(value) { return ScoredDart(field: "BULL", points: 25, isDouble: false) }
        if ["BULLSEYE", "DBULL", "50"].contains(value) { return ScoredDart(field: "BULLSEYE", points: 50, isDouble: true) }
        let multiplier: Int
        let numberText: String
        if let first = value.first, let number = Int(value.dropFirst()) {
            switch first {
            case "S": multiplier = 1
            case "D": multiplier = 2
            case "T": multiplier = 3
            default: return nil
            }
            numberText = String(number)
        } else if Int(value) != nil {
            multiplier = 1
            numberText = value
        } else { return nil }
        guard let number = Int(numberText), (1...20).contains(number) else { return nil }
        let prefix = multiplier == 1 ? "S" : (multiplier == 2 ? "D" : "T")
        return ScoredDart(field: "\(prefix)\(number)", points: number * multiplier, isDouble: multiplier == 2)
    }

    private struct Snapshot {
        var entries: [Entry] = []
        struct Entry {
            let players: [PlayerState]
            let currentPlayer: Int
            let currentTurn: [ScoredDart]
            let statusMessage: String
            let isFinished: Bool
            let turnStartScore: Int
            let turnCount: Int
        }
    }
}
