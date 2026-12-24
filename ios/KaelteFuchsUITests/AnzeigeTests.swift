import XCTest

/// Sonne, Dunkelheit, große Schrift, Hilfstechnik
final class AnzeigeTests: Rolle {
    private let gross = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
    func testDunkelUndSonne() {
        for a in ["dunkel", "sonne"] {
            starte("-rolle", "2", "-messung", "-anlagen", "-anzeige", a)
            bild("z-\(a)-1-start")
            tippe("auswerten"); siehe("Vermutung")
            bild("z-\(a)-2-diagnose")
            reiter("Störung"); bild("z-\(a)-3-stoerung")
            reiter("Anlagen"); bild("z-\(a)-4-anlagen")
        }
    }
    func testGrosseSchrift() {
        app = XCUIApplication()
        app.launchArguments = ["-leer", "-rolle", "2", "-messung", "-anlagen"] + gross
        app.launch()
        bild("z-gross-1-start")
        tippe("auswerten"); bild("z-gross-2-diagnose")
        reiter("Störung"); bild("z-gross-3-stoerung")
        tippe("pfad-hd"); bild("z-gross-4-pfad")
        reiter("Anlagen"); bild("z-gross-5-anlagen")
    }
}
