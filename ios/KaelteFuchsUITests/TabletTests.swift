import XCTest

/// Meister oder Planer am iPad, hochkant und quer
final class TabletTests: Rolle {
    func testTablet() {
        for (n, lage) in [("hoch", UIDeviceOrientation.portrait), ("quer", .landscapeLeft)] {
            starte("-rolle", "3", "-messung", "-anlagen")
            XCUIDevice.shared.orientation = lage
            sleep(2)
            bild("t-\(n)-1-start")
            tippe("auswerten"); siehe("Vermutung"); bild("t-\(n)-2-auswertung")
            app.segmentedControls.buttons["Kreislauf"].tap(); sleep(2); bild("t-\(n)-3-kreislauf")
            reiter("Störung"); bild("t-\(n)-4-stoerung")
            reiter("Werkzeug"); bild("t-\(n)-5-werkzeug")
            reiter("Anlagen"); bild("t-\(n)-6-anlagen")
            app.staticTexts["Kühlraum 1"].firstMatch.tap(); bild("t-\(n)-7-anlage")
            reiter("Fuchs"); bild("t-\(n)-8-fuchs")
        }
    }
}
