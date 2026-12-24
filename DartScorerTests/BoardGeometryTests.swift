import XCTest
@testable import DartScorer

final class BoardGeometryTests: XCTestCase {
    func testBullScoring() {
        XCTAssertEqual(BoardGeometry.score(x: 0, y: 0).points, 50)
        XCTAssertEqual(BoardGeometry.score(x: 10, y: 0).points, 25)
    }

    func testTopSectorIsTwenty() {
        XCTAssertEqual(BoardGeometry.score(x: 0, y: 100).field, "T20")
    }

    func testOutsideBoardIsMiss() {
        XCTAssertEqual(BoardGeometry.score(x: 180, y: 0).field, "MISS")
    }
}
