import XCTest

/// Fragt aus der App heraus ein freies Modell, das auf demselben Rechner läuft. Ohne Modell wird übersprungen.
final class KiTests: Rolle {
    func testFreiesModellAntwortet() throws {
        guard let modell = ProcessInfo.processInfo.environment["KF_MODELL"], !modell.isEmpty else { throw XCTSkip("Kein Testmodell angegeben") }
        starte("-rolle", "2", "-messung", "-dienst", "http://localhost:11434/v1", "-modell", modell)
        tippe("auswerten")
        app.swipeUp()
        knopf("Mit dem Fuchs besprechen")
        XCTAssertTrue(finde("antwort").waitForExistence(timeout: 20))
        siehe("Überhitzung 22,3 K")
        bild("k1-geprueft")
        tippe("erklaeren")
        XCTAssertTrue(finde("ki-text").waitForExistence(timeout: 300))
        sleep(1)
        bild("k2-erklaerung")
        schreibe("frage", "Wärmepumpe im Garten sieht aus wie ein Iglu")
        tippe("senden")
        let treffer = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'Außengerät der Wärmepumpe vereist'")).firstMatch
        XCTAssertTrue(treffer.waitForExistence(timeout: 200))
        bild("k3-ausgewaehlt")
    }
}
