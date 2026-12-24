import XCTest

/// Fragt aus der App heraus einen nachgestellten KI-Dienst (kern/tests/attrappe.py). Geprüft werden Verbindung, Anzeige und das Ausblenden unbelegter Sätze, nicht die Klugheit eines Modells.
final class KiTests: Rolle {
    private func dienst() throws -> [String] {
        guard ProcessInfo.processInfo.environment["KF_MODELL"]?.isEmpty == false else { throw XCTSkip("Kein KI-Dienst nachgestellt") }
        return ["-dienst", "http://localhost:11434/v1", "-modell", "attrappe"]
    }
    private func frageFuchs(_ t: String) {
        reiter("Fuchs")
        let s = app.searchFields.firstMatch
        XCTAssertTrue(s.waitForExistence(timeout: 8)); s.tap(); s.typeText(t)
        tippe("fuchs-fragen")
        XCTAssertTrue(finde("antwort").waitForExistence(timeout: 30))
    }
    private func pruefeErklaerung(_ wort: String) {
        XCTAssertTrue(finde("ki-text").waitForExistence(timeout: 60))
        siehe(wort)
        siehe("Ausgeblendet, weil ohne Beleg: 99 bar")
    }

    func testErklaerungAufKnopfdruck() throws {
        let d = try dienst()
        starte("-rolle", "2", "-messung", "-erklaeren", d[0], d[1], d[2], d[3])
        tippe("auswerten")
        app.swipeUp()
        knopf("Mit dem Fuchs besprechen")
        XCTAssertTrue(finde("antwort").waitForExistence(timeout: 20))
        siehe("Überhitzung 22,3 K")
        bild("k1-geprueft")
        tippe("erklaeren")
        pruefeErklaerung("Sieh zuerst ins Schauglas")
        bild("k2-erklaerung")
        // Unklare Frage: Das Modell wählt aus, sonst fragt der Fuchs nach. In beiden Fällen kommt eine zweite Antwort.
        schreibe("frage", "Kunde möchte wissen, was ihn ein Leck kostet")
        tippe("senden")
        let antworten = app.descendants(matching: .any).matching(identifier: "antwort"), bis = Date().addingTimeInterval(60)
        while antworten.count < 2, Date() < bis { sleep(1) }
        XCTAssertGreaterThanOrEqual(antworten.count, 2)
        bild("k3-ausgewaehlt")
    }
    /// Mit „Bei jeder Frage mitantworten“ kommt die Ergänzung ohne weiteren Tipp
    func testAntwortetVonSelbstMit() throws {
        let d = try dienst()
        starte("-rolle", "1", "-erklaeren", "-immer", d[0], d[1], d[2], d[3])
        frageFuchs("Was macht ein Sammler?")
        pruefeErklaerung("Sieh zuerst ins Schauglas")
        bild("k4-von-selbst")
        zurueck()
        reiter("Messen")
        tippe("einstellungen")
        app.swipeUp(velocity: 500)
        siehe("Eigener KI-Dienst")
        bild("k6-einstellungen")
        app.swipeUp(velocity: 500)
        siehe("Bei jeder Frage mitantworten")
        bild("k7-einstellungen-ki")
    }
    /// Zur Frage gehört ein Foto: Das Modell bekommt das Bild, Abgelesenes bleibt stehen, Erfundenes nicht
    func testFrageMitFoto() throws {
        let d = try dienst()
        starte("-rolle", "2", "-erklaeren", "-foto", "schild", "-anhang", d[0], d[1], d[2], d[3])
        frageFuchs("Was steht auf dem Schild?")
        pruefeErklaerung("0,76 kg R32")
        bild("k5-foto")
    }
}
