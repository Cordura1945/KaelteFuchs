import UIKit

/// Startzustände für automatische Tests und Bildschirmfotos. Im normalen Betrieb ohne Wirkung.
enum Beispiele {
    static func wert(_ name: String) -> String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: name), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    static func anwenden(_ arg: [String], auf m: Modell) {
        #if DEBUG
        if let r = wert("-rolle").flatMap(Int.init) { m.d.einst.rolle = r; if r == 1 { m.d.einst.werkzeug = 2 } }
        if let a = wert("-anzeige") { m.d.einst.anzeige = a }
        if let u = wert("-dienst"), let n = wert("-modell") { m.d.einst.ki = "dienst"; m.d.einst.dienstURL = u; m.d.einst.dienstModell = n; Gespraech.gemeinsam.frist = .seconds(150) }
        if arg.contains("-erklaeren") { m.d.einst.erklaeren = true }
        if arg.contains("-immer") { m.d.einst.erklaerenImmer = true }
        if arg.contains("-anhang"), let b = foto { m.anhang = b; m.anhangText = "MODEL RXM35R5V1B\nR32 GWP: 675\nRefrigerant charge 0.76 kg\nPS HIGH 4.17 MPa" }
        if let j = wert("-testojson"), let u = URL(string: Testo.schema + "://data?userinfo=x&json=" + j) { Navigation.gemeinsam.testo = Testo.lies(u, m) }
        if arg.contains("-messung") { m.d.messung = Messung(n: "R449A", profil: "nk", ventil: "tev", p0u: 1.35, pcu: 15.2, tS: 1.5, tF: 33.9, zeit: Date()) }
        if arg.contains("-anlagen") {
            let a = Anlage(id: "a1", name: "Kühlraum 1", kunde: "Metzgerei Muster", ort: "Halle", hersteller: "Viessmann", modell: "TO2-CM 1230", serie: "7734567", n: "R449A", kg: 8.5, kontrolle: "2025-11-20")
            let b = Anlage(id: "a2", name: "Wärmepumpe Neubau", kunde: "Familie Beispiel", ort: "Leipzig", n: "R290", profil: "wpl", ventil: "eev", bau: "herm", kg: 1.2)
            m.d.anlagen = [a, b]
            m.d.eintraege = [Eintrag(id: "e1", anlage: "a1", art: "messung", datum: m.heute, messung: m.d.messung, vermutung: ["Kältemittelmangel"]), Eintrag(id: "e2", anlage: "a1", art: "nach", datum: "2026-06-01", kg: 0.6), Eintrag(id: "e3", anlage: "a1", art: "notiz", datum: "2026-06-01", text: "Bördel am Verdampfer undicht, nachgezogen und geprüft.")]
        }
        #endif
    }

    /// Gezeichnetes Typenschild, um die Texterkennung ohne Kamera zu prüfen
    static var foto: UIImage? {
        #if DEBUG
        guard wert("-foto") != nil else { return nil }
        let g = CGSize(width: 1400, height: 900)
        return UIGraphicsImageRenderer(size: g).image { c in
            UIColor(white: 0.86, alpha: 1).setFill(); c.fill(CGRect(origin: .zero, size: g))
            UIColor.black.setStroke(); c.cgContext.setLineWidth(6); c.stroke(CGRect(x: 30, y: 30, width: 1340, height: 840))
            let t = wert("-foto") == "plan" ? ["Stromlaufplan  Blatt 3", "-Q1   -F1   -F2", "-K1  A1 A2", "-K2  -B1 HD  -B2 ND", "-M1 Verdichter   -M2 Lüfter", "-T1  230/24 V   -X1"] : ["DAIKIN INDUSTRIES CZECH REPUBLIC", "MODEL  RXM35R5V1B", "1~ 50Hz 220-240V", "MFG. NO.  J012345", "R32   GWP: 675", "Refrigerant charge 0.76 kg", "PS HIGH 4.17 MPa   LOW 4.17 MPa", "WEIGHT 32 kg"]
            for (i, z) in t.enumerated() { (z as NSString).draw(at: CGPoint(x: 80, y: 80 + CGFloat(i) * 98), withAttributes: [.font: UIFont.systemFont(ofSize: 62, weight: .semibold), .foregroundColor: UIColor.black]) }
        }
        #else
        return nil
        #endif
    }
}
