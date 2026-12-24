import XCTest

final class AblaufTests: XCTestCase {
    func testStart() {
        let app = XCUIApplication(); app.launch()
        let b = XCTAttachment(screenshot: app.screenshot()); b.name = "start"; b.lifetime = .keepAlways; add(b)
    }
}
