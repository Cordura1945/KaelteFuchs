import XCTest

/// Fragt aus der App heraus ein freies Modell, das auf demselben Rechner läuft. Ohne Modell wird übersprungen.
final class KiTests: Rolle {
    func testFreiesModellAntwortet() throws {
        guard let modell = ProcessInfo.processInfo.environment["KF_MODELL"], !modell.isEmpty else { throw XCTSkip("Kein Testmodell angegeben") }
        starte("-rolle", "2", "-messung", "-erklaeren", "-dienst", "http://localhost:11434/v1", "-modell", modell)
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
        // Unklare Frage: Das Modell wählt aus, sonst fragt der Fuchs nach. In beiden Fällen kommt eine zweite Antwort.
        schreibe("frage", "Kunde möchte wissen, was ihn ein Leck kostet")
        tippe("senden")
        let antworten = app.descendants(matching: .any).matching(identifier: "antwort")
        let bis = Date().addingTimeInterval(240)
        while antworten.count < 2, Date() < bis { sleep(2) }
        XCTAssertGreaterThanOrEqual(antworten.count, 2)
        bild("k3-ausgewaehlt")
    }
    /// Mit „Bei jeder Frage mitantworten“ kommt die Ergänzung ohne weiteren Tipp
    func testAntwortetVonSelbstMit() throws {
        guard let modell = ProcessInfo.processInfo.environment["KF_MODELL"], !modell.isEmpty else { throw XCTSkip("Kein Testmodell angegeben") }
        starte("-rolle", "1", "-erklaeren", "-immer", "-dienst", "http://localhost:11434/v1", "-modell", modell)
        reiter("Fuchs")
        schreibe("frage", "Was macht ein Sammler?")
        tippe("senden")
        XCTAssertTrue(finde("antwort").waitForExistence(timeout: 60))
        XCTAssertTrue(finde("ki-text").waitForExistence(timeout: 300))
        bild("k4-von-selbst")
    }
}
