import XCTest

/// Gemeinsame Handgriffe für die Rollentests
class Rolle: XCTestCase {
    var app: XCUIApplication!
    override func setUp() { continueAfterFailure = true; XCUIDevice.shared.orientation = .portrait }

    func starte(_ arg: String...) {
        app = XCUIApplication()
        app.launchArguments = ["-leer", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"] + arg
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 90))
        XCTAssertTrue(app.buttons.firstMatch.waitForExistence(timeout: 60))
    }
    func bild(_ name: String) {
        let b = XCTAttachment(screenshot: app.screenshot())
        b.name = name
        b.lifetime = .keepAlways
        add(b)
    }
    func finde(_ id: String) -> XCUIElement { app.descendants(matching: .any).matching(identifier: id).firstMatch }

    /// Tippt ein Element an und scrollt vorher bei Bedarf dorthin
    func tippe(_ id: String, _ zeile: UInt = #line) {
        let e = finde(id)
        for _ in 0..<8 where !(e.exists && e.isHittable) { if !e.waitForExistence(timeout: 1.5) || !e.isHittable { app.swipeUp(velocity: 900) } }
        guard e.exists, e.isHittable else { bild("FEHLT-\(id)"); XCTFail("Nicht erreichbar: \(id)", line: zeile); return }
        e.tap()
    }
    func knopf(_ text: String, _ zeile: UInt = #line) {
        let e = app.buttons[text].firstMatch
        if !e.waitForExistence(timeout: 4) || !e.isHittable { app.swipeUp(velocity: 900) }
        guard e.exists else { bild("FEHLT-\(text)"); XCTFail("Knopf fehlt: \(text)", line: zeile); return }
        e.tap()
    }
    /// Am iPad liegen die Reiter oben und zählen dort nicht als Leiste
    func reiter(_ name: String) { let t = app.tabBars.buttons[name].firstMatch; (t.exists ? t : app.buttons[name].firstMatch).tap() }
    func zurueck() { app.navigationBars.buttons.element(boundBy: 0).tap() }
    func ziffern(_ s: String, fertig: Bool = true) {
        XCTAssertTrue(finde("taste-fertig").waitForExistence(timeout: 5))
        for z in s { finde(z == "-" ? "taste-vz" : "taste-\(z)").tap() }
        if fertig { finde("taste-fertig").tap() }
    }
    func siehe(_ text: String, _ zeile: UInt = #line) {
        let e = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", text)).firstMatch
        if !e.waitForExistence(timeout: 6) { bild("FEHLT-\(text)"); XCTFail("Nicht zu sehen: \(text)", line: zeile) }
    }
    func schreibe(_ id: String, _ text: String) {
        let e = finde(id)
        XCTAssertTrue(e.waitForExistence(timeout: 8))
        for _ in 0..<4 { e.tap(); if app.keyboards.firstMatch.waitForExistence(timeout: 6) { break } }
        e.typeText(text)
    }
}
