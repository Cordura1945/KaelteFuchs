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
    /// Meldet Befunde ins Protokoll, damit sie bewertet werden können
    func testBarrierefreiheit() throws {
        starte("-rolle", "2", "-messung", "-anlagen")
        func pruefe(_ ort: String) throws { try app.performAccessibilityAudit(for: [.contrast, .hitRegion, .sufficientElementDescription, .textClipped]) { b in print("KF: Prüfung \(ort): \(b.compactDescription) | \(b.element?.label ?? "-") | \(b.element?.identifier ?? "-")"); return true } }
        try pruefe("Start")
        tippe("auswerten"); try pruefe("Auswertung")
        reiter("Störung"); try pruefe("Störung")
        reiter("Anlagen"); try pruefe("Anlagen")
    }
}
