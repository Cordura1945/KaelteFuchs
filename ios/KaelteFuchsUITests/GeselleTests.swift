import XCTest

/// Geselle im Kundendienst: allein vor einer Anlage, die nicht mehr kalt wird
final class GeselleTests: Rolle {
    func testMessenBisBericht() {
        starte()
        XCTAssertTrue(finde("rolle-2").waitForExistence(timeout: 20))
        tippe("rolle-2")
        XCTAssertTrue(finde("p0u").waitForExistence(timeout: 10))
        bild("g01-start-leer")
        tippe("p0u")
        bild("g02-tastatur")
        ziffern("1,35")
        ziffern("15,2")
        ziffern("1,5")
        ziffern("33,9")
        siehe("22,3 K")
        siehe("0,5 K")
        bild("g03-start-werte")
        tippe("auswerten")
        siehe("Kältemittelmangel")
        siehe("Als Nächstes messen")
        bild("g04-diagnose")
        app.swipeUp()
        bild("g05-diagnose-unten")
        app.swipeDown(); app.swipeDown()
        app.segmentedControls.buttons["Werte"].tap()
        bild("g06-werte")
        app.segmentedControls.buttons["Kreislauf"].tap()
        sleep(2)
        bild("g07-kreislauf")
        app.segmentedControls.buttons["Diagnose"].tap()
        tippe("speichern")
        schreibe("anlagenname", "Kühlraum Metzgerei")
        tippe("anlegen")
        siehe("Messung gespeichert")
        reiter("Anlagen")
        bild("g08-anlagen")
        app.staticTexts["Kühlraum Metzgerei"].firstMatch.tap()
        bild("g09-anlage")
        tippe("aktion-Bericht")
        schreibe("arbeiten", "Leck am Schauglas gefunden und abgedichtet.")
        bild("g10-bericht")
        app.swipeUp()
        tippe("pdf")
        XCTAssertTrue(app.navigationBars["Vorschau"].waitForExistence(timeout: 20))
        sleep(2)
        bild("g11-pdf")
    }

    func testStoerungUndCode() {
        starte("-rolle", "2")
        reiter("Störung")
        bild("g20-stoerung")
        tippe("pfad-hd")
        siehe("Ist der Hochdruck")
        bild("g21-pfad-frage")
        tippe("antwort-b"); tippe("antwort-w1"); tippe("antwort-w2"); tippe("antwort-e_sieb")
        siehe("Schmutzfänger zugesetzt")
        bild("g22-pfad-ergebnis")
        knopf("Schritt zurück")
        siehe("Wasserseite")
        zurueck()
        tippe("codes")
        let s = app.searchFields.firstMatch
        XCTAssertTrue(s.waitForExistence(timeout: 5)); s.tap(); s.typeText("E27")
        siehe("Abtaufühler")
        bild("g23-codes")
        tippe("code-E27")
        siehe("Widerstand messen")
        bild("g24-naechster-schritt")
    }

    func testDiktatUndFremdgas() {
        starte("-rolle", "2")
        tippe("diktat")
        schreibe("diktattext", "R 32, Saugdruck 8,5, Hochdruck 24, Sauggas 9 Grad, Flüssigkeit 32 Grad")
        siehe("Kältemittel R32")
        bild("g30-diktat")
        if app.keyboards.firstMatch.exists { app.swipeUp() }
        tippe("uebernehmen")
        siehe("R32")
        siehe("Klimagerät")
        siehe("üblich 3 bis 10 K")
        bild("g31-nach-diktat")
        tippe("mittel")
        siehe("Anlagenart")
        bild("g31b-mittelwahl")
        app.buttons["Schließen"].firstMatch.tap()
        reiter("Störung")
        app.swipeUp()
        knopf("Fremdgastest, Ist Luft oder Stickstoff im Kreislauf?")
        tippe("still-p"); ziffern("16"); ziffern("22")
        siehe("Bewertung")
        bild("g32-fremdgas")
    }

    /// Werte kommen als Export aus testo Smart zurück
    func testMesswerteVonTesto() {
        func k(_ n: String, _ e: String, _ v: Double) -> String { "{\"type\":{\"name\":\"\(n)\"},\"unit\":{\"name\":\"\(e)\"},\"values\":[{\"timeStamp\":\"1798099200\",\"value\":\(v)}]}" }
        let json = "{\"type\":{\"name\":\"Kälte\"},\"timeStamp\":\"1798099200\",\"device\":[{\"name\":\"testo 570s\"}],\"properties\":[{\"name\":\"refrigerant\",\"values\":[{\"name\":\"refrigerantValue\",\"value\":\"R32\"}]}],\"channels\":[\(k("LP", "bar", 9.2)),\(k("HP", "bar", 26.9)),\(k("toh", "°C", 12.8)),\(k("tcu", "°C", 37.5))]}"
        let b = Data(json.utf8).base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: ",")
        starte("-rolle", "2", "-testo", "-testojson", b)
        siehe("testo 570s")
        siehe("26,90 bar")
        bild("g40-testo")
        tippe("testo-uebernehmen")
        siehe("Klimagerät")
        siehe("passt, üblich 3 bis 10 K")
        bild("g41-testo-uebernommen")
    }

    func testMagnetfeld() {
        for (art, wort) in [("wechsel", "Wechselfeld"), ("gleich", "Gleichfeld"), ("nichts", "Kein Feld")] {
            starte("-rolle", "2", "-magnet", art)
            reiter("Werkzeug")
            tippe("magnet")
            siehe(wort)
            bild("g5-magnet-\(art)")
        }
    }

    /// Notruf steht oben, die Schritte sofort darunter. Der Fuchs erkennt den Ernstfall an der Frage.
    func testNotfall() {
        starte("-rolle", "2")
        reiter("Störung")
        tippe("notfall")
        siehe("112 anrufen")
        bild("g60-notfall")
        tippe("notfall-strom")
        siehe("Strom abschalten")
        bild("g61-stromunfall")
        reiter("Fuchs")
        let s = app.searchFields.firstMatch
        XCTAssertTrue(s.waitForExistence(timeout: 8)); s.tap(); s.typeText("Kältemittel ins Auge bekommen\n")
        XCTAssertTrue(finde("notruf").waitForExistence(timeout: 20))
        siehe("lauwarmem Wasser")
        bild("g62-fuchs-notfall")
    }
    /// Der neue Bereich für Regler: Frage, Antwort, Ergebnis
    func testRegler() {
        starte("-rolle", "2")
        reiter("Störung")
        tippe("pfad-regler")
        siehe("Was stimmt am Regler nicht?")
        bild("g63-regler")
        tippe("antwort-f"); tippe("antwort-f2"); tippe("antwort-e_typ")
        siehe("Fühlertyp oder Abgleich")
        bild("g64-regler-ergebnis")
    }
    /// Ohne Gerät fragt der Fuchs nach, ein Tipp führt zur Bedeutung und zum nächsten Schritt
    func testCodeOhneGeraet() {
        starte("-rolle", "2")
        reiter("Fuchs")
        let s = app.searchFields.firstMatch
        XCTAssertTrue(s.waitForExistence(timeout: 8)); s.tap(); s.typeText("Fehler E1")
        tippe("fuchs-fragen")
        siehe("Welches Gerät ist es?")
        bild("g67-welches-geraet")
        app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "Carel MPXPRO E1")).firstMatch.tap()
        siehe("Fühler S1 gestört.")
        siehe("Widerstand messen")
        bild("g68-code-mit-geraet")
    }
    /// Der Fuchs erklärt einen Parameter und führt zur Liste der Baureihe, dort stehen Parameter unter den Codes
    func testReglerparameter() {
        starte("-rolle", "2")
        reiter("Fuchs")
        let s = app.searchFields.firstMatch
        XCTAssertTrue(s.waitForExistence(timeout: 8)); s.tap(); s.typeText("Was ist dP beim Carel easy?")
        tippe("fuchs-fragen")
        siehe("Längste Dauer der Abtauung")
        bild("g65-parameter")
        app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "dP, Carel easy")).firstMatch.tap()
        let ziel = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", "Zeit zwischen zwei Abtauungen")).firstMatch
        for _ in 0..<8 where !ziel.waitForExistence(timeout: 1) { app.swipeUp() }
        siehe("Zeit zwischen zwei Abtauungen")
        bild("g66-parameterliste")
    }
}
