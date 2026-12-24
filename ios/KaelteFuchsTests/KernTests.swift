import XCTest
import UIKit
@testable import KaelteFuchs

final class KernTests: XCTestCase {
    let k = Kern.gemeinsam

    func testSaettigungGegenReferenz() {
        XCTAssertEqual(k.saettigung("R290", druck: 4.7446).tau ?? .nan, 0, accuracy: 0.1)
        XCTAssertEqual(k.druck("R744", bei: 0).tau ?? .nan, 34.85, accuracy: 0.05)
        XCTAssertNil(k.saettigung("R32", druck: 500).tau)
    }

    private struct Prueffall: Decodable { let n: String; let sat: [[Double]] }
    private struct Pruefdatei: Decodable { let faelle: [Prueffall] }

    /// Dieselben Prüfpunkte wie im Kerntest unter Node, diesmal in JavaScriptCore auf iOS
    func testPruefpunkte() throws {
        let u = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appending(path: "kern/tests/testvektoren.json")
        guard let roh = try? Data(contentsOf: u) else { throw XCTSkip("Prüfpunkte nur im Quellbaum") }
        let v = try JSONDecoder().decode(Pruefdatei.self, from: roh)
        var n = 0, dT = 0.0, dp = 0.0
        for f in v.faelle { for z in f.sat {
            let s = k.druck(f.n, bei: z[0]), a = k.saettigung(f.n, druck: z[1]), b = k.saettigung(f.n, druck: z[4])
            dp = max(dp, abs(try XCTUnwrap(s.siede) / z[1] - 1), abs(try XCTUnwrap(s.tau) / z[4] - 1))
            dT = max(dT, abs(try XCTUnwrap(a.siede) - z[0]), abs(try XCTUnwrap(b.tau) - z[0]))
            n += 1
        } }
        print("KF: \(n) Prüfpunkte, größte Abweichung \(dT) K und \(dp * 100) %")
        XCTAssertGreaterThan(n, 100)
        XCTAssertLessThan(dT, 0.01)
        XCTAssertLessThan(dp, 0.001)
    }

    func testRechnerGebenErgebnisse() throws {
        let r: [RechnerDef] = try k.frage("rechner")
        XCTAssertEqual(r.count, 18)
        for x in r {
            let e: RechnerErgebnis = try k.frage("rechne", x.id, [String: JSONWert]())
            XCTAssertNil(e.fehler, x.id)
            XCTAssertFalse(e.zeilen.isEmpty, x.id)
            XCTAssertFalse(e.zeilen.contains { $0.t.contains("NaN") || $0.t.contains("undefined") }, x.id)
        }
    }

    /// Auf dem iPhone rechnet JavaScriptCore ohne Übersetzung in Maschinencode. Der Testlauf setzt dafür JSC_useJIT=0.
    func testGeschwindigkeit() {
        let m = Modell.gemeinsam
        m.m = Messung(n: "R454C", p0u: 1.9, pcu: 15.2, tS: 1.5, tF: 33.9)
        let uhr = ContinuousClock()
        let a = uhr.measure { for _ in 0..<100 { _ = m.instrument() } }
        let b = uhr.measure { for _ in 0..<10 { _ = m.auswertung() } }
        let c = uhr.measure { let _: PhLinien? = try? k.frage("phLinien", "R454C") }
        let d = uhr.measure { let _: Fall? = try? k.frage("fall", 7, false) }
        print("KF: Zeiten je Aufruf: Instrument \(a / 100), Auswertung \(b / 10), Diagramm \(c), Übungsfall \(d)")
    }
}

final class TestoTests: XCTestCase {
    /// Link, wie ihn testo Smart nach dem Export öffnet
    func testRueckgabeVonTestoSmart() throws {
        let m = Modell.gemeinsam
        let json = #"{"channels":[{"type":{"name":"LP"},"unit":{"name":"bar"},"values":[{"timeStamp":"1","value":1.35}]},{"type":{"name":"toh"},"unit":{"name":"°C"},"values":[{"timeStamp":"1","value":1.5}]}],"properties":[{"name":"refrigerant","description":"R449A","values":[]}],"device":{"name":"testo 558s"},"timeStamp":"1798099200"}"#
        let b = Data(json.utf8).base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: ",")
        let u = try XCTUnwrap(URL(string: "testoapp+de.kaeltefuchs.app://data?userinfo=messen&json=\(b)"))
        let t = try XCTUnwrap(Testo.lies(u, m))
        XCTAssertEqual(t.n, "R449A")
        XCTAssertEqual(t.werte?["p0u"], 1.35)
        XCTAssertEqual(t.werte?["tS"], 1.5)
        XCTAssertNil(t.fehler)
        XCTAssertNil(Testo.lies(try XCTUnwrap(URL(string: "kaeltefuchs://anlage/1")), m))
        XCTAssertNotNil(Testo.lies(try XCTUnwrap(URL(string: "testoapp+de.kaeltefuchs.app://data?userinfo=messen&json=kaputt")), m)?.fehler)
    }
    /// Derselbe Export als Datei, auch mit den unsichtbaren Zeichen am Anfang, die testo voranstellt
    func testExportAlsDatei() throws {
        let m = Modell.gemeinsam, u = URL.temporaryDirectory.appending(path: "Kälte.json")
        try ("\u{FEFF}" + #"{"channels":[{"type":{"name":"HP"},"unit":{"name":"bar"},"values":[{"timeStamp":"1","value":14.2}]}],"properties":[{"name":"refrigerant","description":"R449A","values":[]}],"device":{"name":"testo 570s"},"timeStamp":"1798099200"}"#).write(to: u, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: u) }
        let t = Testo.liesDatei(u, m)
        XCTAssertEqual(t.geraet, "testo 570s")
        XCTAssertEqual(t.werte?["pcu"], 14.2)
        try "{}".write(to: u, atomically: true, encoding: .utf8)
        XCTAssertNotNil(Testo.liesDatei(u, m).fehler)
        XCTAssertNotNil(Testo.liesDatei(URL.temporaryDirectory.appending(path: "gibt-es-nicht.json"), m).fehler)
    }
}

final class AblageTests: XCTestCase {
    func testSicherungHinUndZurueck() throws {
        var d = Daten()
        d.anlagen = [Anlage(name: "Kühlraum")]
        d.einst.rolle = 3
        let e = try Ablage.dekodiere(Ablage.kodiere(d))
        XCTAssertEqual(e.anlagen.first?.name, "Kühlraum")
        XCTAssertEqual(e.einst.rolle, 3)
    }
    /// Sicherungen älterer Versionen kennen neue Felder nicht
    func testAlteSicherung() throws {
        let e = try Ablage.dekodiere(Data(#"{"version":1,"anlagen":[],"einst":{"rolle":1}}"#.utf8))
        XCTAssertEqual(e.einst.rolle, 1)
        XCTAssertEqual(e.einst.anzeige, "auto")
        XCTAssertThrowsError(try Ablage.dekodiere(Data("[1]".utf8)))
        XCTAssertThrowsError(try Ablage.dekodiere(Data(#"{"hallo":1}"#.utf8)))
    }
    func testZahlen() {
        XCTAssertEqual(zahl(-20.84), "−20,8")
        XCTAssertEqual(zahl(-0.04), "0,0")
        XCTAssertEqual(zahl(nil), "–")
        XCTAssertEqual(zahlKnapp(1.35), "1,35")
    }
    func testGedankenWerdenEntfernt() {
        XCTAssertEqual(DienstModell.ohneGedanken("<think>hm</think>\nHallo"), "Hallo")
        XCTAssertEqual(DienstModell.ohneGedanken("<think>noch"), "")
        XCTAssertEqual(DienstModell.ohneGedanken("Klar."), "Klar.")
    }
}

final class TextTests: XCTestCase {
    func testTypenschildLesen() async throws {
        let g = CGSize(width: 1400, height: 700)
        let b = UIGraphicsImageRenderer(size: g).image { c in
            UIColor.white.setFill(); c.fill(CGRect(origin: .zero, size: g))
            for (i, z) in ["DAIKIN", "MODEL  RXM35R5V1B", "R32  Refrigerant charge 0.76 kg", "PS HIGH 4.17 MPa", "WEIGHT 32 kg"].enumerated() { (z as NSString).draw(at: CGPoint(x: 60, y: 60 + CGFloat(i) * 120), withAttributes: [.font: UIFont.systemFont(ofSize: 64, weight: .semibold)]) }
        }
        let t = await Texterkennung.lies(b)
        print("KF: Gelesen: \(t.replacingOccurrences(of: "\n", with: " | "))")
        let s: Typenschild = try Kern.gemeinsam.frage("typenschild", t)
        XCTAssertEqual(s.n, "R32")
        XCTAssertEqual(s.kg, 0.76)
    }
}

final class ZeichenTests: XCTestCase {
    /// Jedes verwendete Symbol muss es auf dem Gerät geben, sonst bleibt die Stelle leer.
    func testSymboleVorhanden() throws {
        let ordner = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "KaelteFuchs")
        guard let l = FileManager.default.enumerator(at: ordner, includingPropertiesForKeys: nil) else { throw XCTSkip("Nur im Quellbaum") }
        var namen = Set<String>()
        for case let u as URL in l where u.pathExtension == "swift" {
            let t = try String(contentsOf: u, encoding: .utf8)
            for re in [#/system(?:Name|Image): "([a-z0-9.]+)"/#, #/zeichen: "([a-z0-9.]+)"/#] { for m in t.matches(of: re) { namen.insert(String(m.1)) } }
            for m in t.matches(of: #/": "([a-z][a-z0-9]*(?:\.[a-z0-9]+)*)"/#) where t.contains("Zeichen = [") || t.contains("zeichen = [") { namen.insert(String(m.1)) }
        }
        let bekannt = Set(["ok", "warn"])
        let fehlt = namen.subtracting(bekannt).filter { UIImage(systemName: $0) == nil }.sorted()
        XCTAssertGreaterThan(namen.count, 40)
        XCTAssertEqual(fehlt, [], "Unbekannte Symbole")
    }
    /// Was Siri vorliest: echte Zahl aus dem Kern, keine Auszeichnung, kurz genug zum Zuhören
    @MainActor func testVorlesen() async throws {
        let r = try await FragFuchs(frage: "Welche Temperatur hat R32 bei 8 bar?").perform()
        XCTAssertTrue(r.value?.contains("3,3 °C") ?? false, r.value ?? "leer")
        for f in ["Kiste geht immer auf Hochdruck", "Kann ich den Hochdruckschalter kurz brücken?", "Was bedeutet U4 bei Daikin?", "Wie wird das Wetter?"] {
            let t = Modell.gemeinsam.vorlesen(f)
            XCTAssertFalse(t.contains("**") || t.contains("\n"), t)
            XCTAssertLessThan(t.count, 460, f)
            print("KF: \(f) → \(t)")
        }
    }
    /// Der gedruckte Code führt genau zu dieser Anlage
    func testQrCode() throws {
        let a = Anlage(id: "4711-ab", name: "Kühlraum 1")
        let b = try XCTUnwrap(QrBlatt.bild(QrBlatt.adresse(a))), ci = try XCTUnwrap(CIImage(image: b))
        let gelesen = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])?.features(in: ci).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
        XCTAssertEqual(gelesen, ["kaeltefuchs://anlage/4711-ab"])
        XCTAssertEqual(URL(string: gelesen?.first ?? "")?.lastPathComponent, "4711-ab")
    }
    /// Antworten kommen je nach Anbieter als Text oder in Teilen. Gedanken des Modells gehören nicht in die Antwort.
    func testAntwortstueckeLesen() {
        XCTAssertEqual(DienstModell.Stueck.lies(#"{"choices":[{"delta":{"content":"Hallo "}}]}"#), "Hallo ")
        XCTAssertEqual(DienstModell.Stueck.lies(#"{"choices":[{"delta":{"content":[{"type":"thinking","thinking":[{"type":"text","text":"grübel"}]},{"type":"text","text":"Antwort"}]}}]}"#), "Antwort")
        XCTAssertEqual(DienstModell.Stueck.lies(#"{"choices":[{"delta":{"content":[{"type":"thinking","thinking":[{"type":"text","text":"grübel"}]}]}}]}"#), "")
        XCTAssertNil(DienstModell.Stueck.lies(#"{"choices":[{"delta":{"role":"assistant"}}]}"#))
    }
    /// Starke Modelle dürfen auch ohne passenden Eintrag antworten, kleine nicht. Bei Schutzeinrichtungen schweigen beide.
    @MainActor func testWannDieKiMitredet() throws {
        let stark = DienstModell(basis: try XCTUnwrap(URL(string: "https://beispiel.de/v1")), modell: "stark", schluessel: "", sieht: true)
        let blind = DienstModell(basis: stark.basis, modell: "blind", schluessel: "", sieht: false), klein = AppleModell()
        for art in ["schutz", "ablassen", "herstellerwert", "notfall"] { XCTAssertFalse(Gespraech.darf(art, stark), art); XCTAssertFalse(Gespraech.darf(art, klein), art) }
        XCTAssertTrue(Gespraech.darf("wissen", klein))
        XCTAssertTrue(Gespraech.darf("nichts", stark))
        XCTAssertFalse(Gespraech.darf("nichts", klein))
        XCTAssertTrue(Gespraech.darf("foto", stark))
        XCTAssertFalse(Gespraech.darf("foto", blind))
    }
    func testSchriftGeladen() { XCTAssertNotNil(UIFont(name: "B612-Bold", size: 20)); XCTAssertNotNil(UIImage(named: "Fuchs")) }
}
