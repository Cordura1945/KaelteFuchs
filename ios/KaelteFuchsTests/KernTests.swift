import XCTest
@testable import KaelteFuchs

final class KernTests: XCTestCase {
    func testSaettigung() {
        let t = Kern.gemeinsam.satT("R290", 4.7446)
        XCTAssertEqual(t.td ?? .nan, 0, accuracy: 0.1)
        XCTAssertEqual(Kern.gemeinsam.namen.count, 27)
    }
}
