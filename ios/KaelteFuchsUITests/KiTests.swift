import XCTest

/// Fragt aus der App heraus ein freies Modell, das auf demselben Rechner läuft. Ohne Modell wird übersprungen.
final class KiTests: Rolle {
    func testFreiesModellAntwortet() throws {
        guard let modell = ProcessInfo.processInfo.environment["KF_MODELL"], !modell.isEmpty else { throw XCTSkip("Kein Testmodell angegeben") }
        starte("-rolle", "2", "-messung", "-dienst", "http://localhost:11434/v1", "-modell", modell)
        tippe("auswerten")
        app.swipeUp()
        knopf("Mit dem Fuchs besprechen")
        XCTAssertTrue(finde("laeuft").waitForExistence(timeout: 20))
        bild("k1-laeuft")
        XCTAssertTrue(finde("antwort").waitForExistence(timeout: 300))
        sleep(1)
        bild("k2-antwort")
        let t = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Kältemittelmangel'"))
        XCTAssertGreaterThan(t.count, 0)
        schreibe("frage", "Was bedeutet Fehler U4 bei Daikin?")
        tippe("senden")
        let zweite = app.descendants(matching: .any).matching(identifier: "antwort")
        let bis = Date().addingTimeInterval(300)
        while zweite.count < 2, Date() < bis { sleep(2) }
        XCTAssertGreaterThanOrEqual(zweite.count, 2)
        bild("k3-ohne-daten")
    }
}
