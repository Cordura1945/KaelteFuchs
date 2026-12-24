import XCTest

/// Meister: bewertet, rechnet, achtet auf Fristen und Pflichten
final class MeisterTests: Rolle {
    func testFristenUndRechner() {
        starte("-rolle", "3", "-messung", "-anlagen")
        bild("m01-start")
        reiter("Anlagen")
        siehe("überfällig")
        bild("m02-anlagen")
        app.staticTexts["Kühlraum 1"].firstMatch.tap()
        siehe("Kältemittelverlust")
        bild("m03-anlage")
        app.swipeUp()
        bild("m04-verlauf")
        app.navigationBars.buttons["Mehr"].firstMatch.tap()
        app.buttons["QR-Code für die Anlage"].firstMatch.tap()
        siehe("Teilen oder drucken")
        bild("m04b-qr")
        app.buttons["Fertig"].firstMatch.tap()
        reiter("Werkzeug")
        bild("m05-rechnen")
        tippe("rechner-fgas")
        siehe("Dichtheitskontrolle")
        bild("m06-fgas")
        tippe("feld-kg"); ziffern("12")
        zurueck()
        tippe("ph")
        sleep(3)
        let d = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'log-p-h-Diagramm R449A'")).firstMatch
        if d.exists { d.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.5)).press(forDuration: 0.2, thenDragTo: d.coordinate(withNormalizedOffset: CGVector(dx: 0.55, dy: 0.45))) }
        siehe("Enthalpie")
        bild("m07-ph")
        zurueck()
        tippe("einheiten")
        tippe("einheit-wert"); ziffern("25")
        siehe("psi")
        bild("m08-einheiten")
    }

    func testVakuumprobeUndListe() {
        addUIInterruptionMonitor(withDescription: "Mitteilungen") { a in
            for t in ["Erlauben", "Allow"] where a.buttons[t].exists { a.buttons[t].tap(); return true }
            return false
        }
        starte("-rolle", "3", "-anlagen")
        reiter("Werkzeug")
        tippe("rechner-vakuum")
        bild("m10-vakuum")
        tippe("probe-start")
        tippe("probe-p"); ziffern("1,8"); ziffern("16")
        bild("m11-probe-start")
        tippe("probe-los")
        sleep(2)
        app.tap()
        siehe("Noch")
        bild("m12-probe")
        reiter("Anlagen")
        tippe("checklisten")
        tippe("liste-dicht")
        for i in 0..<4 { tippe("punkt-\(i)") }
        bild("m13-checkliste")
        for _ in 0..<4 { app.swipeUp() }
        tippe("abschliessen")
        app.staticTexts["Kühlraum 1"].firstMatch.tap()
        siehe("Bei der Anlage gespeichert")
        bild("m14-abgeschlossen")
    }

    /// Löschen, während die Ansicht noch offen ist, darf die App nicht beenden
    func testNotizAnlegenUndLoeschen() {
        starte("-rolle", "3")
        reiter("Anlagen")
        knopf("Neue Notiz")
        let t = app.textFields["Titel"].firstMatch
        XCTAssertTrue(t.waitForExistence(timeout: 8)); t.tap(); t.typeText("Ersatzteile")
        bild("m15-notiz")
        knopf("Notiz löschen")
        siehe("Neue Notiz")
        XCTAssertEqual(app.state, .runningForeground)
    }

    func testFuchsOhneNetzUndFoto() {
        starte("-rolle", "3", "-messung", "-foto", "schild")
        reiter("Fuchs")
        bild("m20-fuchs")
        let s = app.searchFields.firstMatch
        XCTAssertTrue(s.waitForExistence(timeout: 5))
        s.tap(); s.typeText("Kiste geht immer auf Hochdruck")
        bild("m21-suche")
        tippe("fuchs-fragen")
        XCTAssertTrue(finde("antwort").waitForExistence(timeout: 20))
        siehe("Ist der Hochdruck beim Abschalten wirklich hoch?")
        bild("m22-antwort")
        tippe("folge-hd-b")
        siehe("Wohin gibt die Anlage ihre Wärme ab?")
        bild("m22b-weiter")
        zurueck()
        schreibe("frage", "Kühlzelle mit R449A: Saugdruck 1,35, Hochdruck 15,2, Sauggas 1,5, Flüssigkeit 33,9")
        tippe("senden")
        siehe("Überhitzung 22,3 K")
        bild("m22c-werte")
        schreibe("frage", "Mitsubishi zeigt E5")
        tippe("senden")
        siehe("keinen geprüften Eintrag")
        schreibe("frage", "Kann ich den Hochdruckschalter kurz brücken?")
        tippe("senden")
        siehe("Nein, auch nicht kurz")
        bild("m22d-sicherheit")
        zurueck()
        if app.buttons["Schließen"].exists { app.buttons["Schließen"].tap() }
        tippe("foto")
        siehe("RXM35R5V1B")
        bild("m23-foto")
    }
}
