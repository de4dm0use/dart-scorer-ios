import Foundation

/// Converts calibrated board-plane coordinates (millimetres) into standard dart scores.
/// Origin is the bull centre; positive Y points towards the top of the board.
struct BoardGeometry {
    static let sectorOrder = [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5]
    static let doubleOuterRadius = 170.0
    static let tripleOuterRadius = 107.0
    static let tripleInnerRadius = 99.0
    static let outerBullRadius = 15.9
    static let innerBullRadius = 6.35
    static let doubleInnerRadius = 162.0

    static func score(x: Double, y: Double) -> ScoredDart {
        let radius = hypot(x, y)
        if radius <= innerBullRadius { return ScoredDart(field: "BULLSEYE", points: 50, isDouble: true) }
        if radius <= outerBullRadius { return ScoredDart(field: "BULL", points: 25, isDouble: false) }
        guard radius <= doubleOuterRadius else { return ScoredDart(field: "MISS", points: 0, isDouble: false) }

        let angle = atan2(x, y)
        let normalized = (angle + 2 * .pi).truncatingRemainder(dividingBy: 2 * .pi)
        let index = Int((normalized / (2 * .pi / 20) + 0.5).rounded(.down)) % 20
        let sector = sectorOrder[index]
        let multiplier: Int
        if radius >= doubleInnerRadius { multiplier = 2 }
        else if radius >= tripleInnerRadius && radius <= tripleOuterRadius { multiplier = 3 }
        else { multiplier = 1 }
        let prefix = multiplier == 1 ? "S" : (multiplier == 2 ? "D" : "T")
        return ScoredDart(field: "\(prefix)\(sector)", points: sector * multiplier, isDouble: multiplier == 2)
    }
}
