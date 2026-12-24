import Foundation

// Formen der Antworten des Rechenkerns (kern/bruecke.js)

nonisolated struct Mittel: Codable, Identifiable, Hashable, Sendable {
    struct Anteil: Codable, Hashable, Sendable { let s: String; let a: Double }
    let n, name, handel, sk, oel, oz, ersatz, hinweis: String
    let selten: Bool
    let gwp, hfc, hfo, Tmin, Tmax: Double
    /// Praktischer Grenzwert, nur wo ein Beleg vorliegt
    let pg: Double?
    let zus: [Anteil]
    let Tc, pc, siede, tau: Double?
    let gefahr: String?
    let bitzer, honeywell: [Double]?
    var id: String { n }
    var gleit: Double { (tau ?? 0) - (siede ?? 0) }
    /// Name oder Handelsname, Sicherheitsgruppe, GWP
    @MainActor var kurzinfo: String { [handel, sk, "GWP \(zahl(gwp, gwp > 0 && gwp < 10 ? 2 : 0))"].filter { !$0.isEmpty }.joined(separator: ", ") }
    func passt(_ suche: String) -> Bool {
        let q = suche.lowercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "-", with: "")
        return q.isEmpty || "\(n) \(name) \(handel) \(sk) \(n == "R744" ? "co2" : "")".lowercased().replacingOccurrences(of: " ", with: "").contains(q)
    }
}

nonisolated struct DruckZeile: Codable, Identifiable, Sendable { let t, siede, tau: Double; var id: Double { t } }

nonisolated struct Profil: Codable, Identifiable, Hashable, Sendable {
    let id, name, kurz: String
    let heizen, quelleLuft, senkeLuft: Bool
    let bereiche: [String: [Double]]
}

/// Übliche Anlagenart zu einem Kältemittel
nonisolated struct AnlageZu: Codable, Sendable { let profil, ventil: String }

nonisolated struct MessFeld: Codable, Identifiable, Hashable, Sendable {
    let id, name, kurz, e, hinweis: String
    let d: Int
    let min, max: Double
}

nonisolated struct Beobachtung: Codable, Identifiable, Hashable, Sendable { let id, name, wie: String; let optionen: [String] }

nonisolated struct Instrument: Codable, Sendable {
    struct Seite: Codable, Sendable {
        let t, t2, wert, lo, hi: Double?
        let stufe: Int?
        let zustand: String
    }
    let nd, hd: Seite
    let Tmin, Tmax: Double
}

nonisolated struct Zeile: Codable, Hashable, Sendable {
    let l, t, e: String
    var haupt: Bool? = nil
    var s: String? = nil
}

nonisolated struct Kreis: Codable, Sendable {
    let fehler: String?
    let p0, pc, h1, h2, h2s, h3, h4: Double?
    let t0, tc, sh, sc, pi, epsK: Double?
    let trans: Bool?
    let zeilen: [Zeile]?
    let hinweise: [String]?
}

nonisolated struct Auswertung: Codable, Sendable {
    struct Merkmal: Codable, Identifiable, Sendable { let id, name: String; let wert, lo, hi: Double?; let text: String?; let stufe: Int? }
    struct Verdacht: Codable, Identifiable, Sendable { let id, name, wort, warum, best, tun: String; let p: Double; let dafuer, dagegen: [String] }
    struct Naechste: Codable, Sendable { let id, name, wie: String; let felder, optionen: [String] }
    struct Sparen: Codable, Sendable { let tc, t0: Double }
    let fehler: String?
    let fehlt: [String]?
    let anzahl: Int?
    let sicher: Bool?
    let warnungen: [String]?
    let kreis: Kreis?
    let merkmale: [Merkmal]?
    let rang: [Verdacht]?
    let naechste: Naechste?
    let sparen: Sparen?
}

nonisolated struct Stillstand: Codable, Sendable { let fehler: String?; let soll, d: Double?; let urteil: String? }

nonisolated struct RechnerDef: Codable, Identifiable, Hashable, Sendable {
    struct Option: Codable, Hashable, Sendable { let w, t: String }
    struct Feld: Codable, Identifiable, Hashable, Sendable { let id, l, e, typ: String; let zahl: Double?; let wahl: String?; let leer: Bool; let optionen: [Option] }
    let id, gruppe, name, kurz, formel, quelle: String
    let felder: [Feld]
}

nonisolated struct RechnerErgebnis: Codable, Sendable { let fehler: String?; let zeilen: [Zeile]; let hinweis: String? }

nonisolated struct EinheitenGruppe: Codable, Identifiable, Hashable, Sendable { let g: String; let e: [String]; var id: String { g } }
nonisolated struct Umrechnung: Codable, Identifiable, Sendable { let e, t: String; let v: Double; var id: String { e } }

nonisolated struct PhLinien: Codable, Sendable {
    struct Iso: Codable, Sendable { let T: Double; let pts: [[Double]] }
    struct Isen: Codable, Sendable { let s: Double; let pts: [[Double]] }
    struct Anteil: Codable, Sendable { let x: Double; let pts: [[Double]] }
    struct Grenzen: Codable, Sendable { let h0, h1, p0, p1: Double }
    let glocke: [[Double]]
    let iso: [Iso]
    let isen: [Isen]
    let xl: [Anteil]
    let grenzen: Grenzen
}

nonisolated struct Zustand: Codable, Sendable { let T: Double; let x, sh, sc: Double?; let s, rho: Double; let gebiet: String }

nonisolated struct Wissen: Codable, Sendable {
    struct Antwort: Codable, Hashable, Sendable { let t, z: String }
    struct Knoten: Codable, Sendable { let f, h, u, w, p, t, g: String?; let o: [Antwort] }
    struct Pfad: Codable, Identifiable, Sendable { let id, titel, kurz: String; let g: [String]; let k: [String: Knoten] }
    struct Bauteil: Codable, Identifiable, Hashable, Sendable { let id, name, ort, fkt: String; let fehler, pruefen: [String] }
    struct Thema: Codable, Identifiable, Hashable, Sendable { let id, titel: String; let s: [String] }
    struct Frage: Codable, Hashable, Sendable { let s: Int; let th, f, e: String; let a: [String] }
    struct Punkt: Codable, Hashable, Sendable { let t: String; let e: String? }
    struct Liste: Codable, Identifiable, Hashable, Sendable { let id, name: String; let p: [Punkt] }
    struct Recht: Codable, Identifiable, Hashable, Sendable { let id, titel, stand, url: String; let p: [String] }
    struct Code: Codable, Hashable, Sendable {
        let c, t: String
        /// Einzelne Codes in Kleinschrift, „u1…u5“ ist hier aufgelöst
        let s: [String]
        /// Frage an den Fuchs, wenn es zu dieser Bedeutung einen nächsten Schritt gibt
        let f: String?
    }
    struct Codes: Codable, Identifiable, Hashable, Sendable { let id, hersteller, modell, quelle, url: String; let c: [Code] }
    struct Formel: Codable, Hashable, Sendable { let n, f, h, r: String }
    struct Kenn: Codable, Hashable, Sendable { let k, neu, alt: String }
    let gefahr: [String: String]
    let pfade: [Pfad]
    let bauteile: [Bauteil]
    let themen: [Thema]
    let quiz: [Frage]
    let listen: [Liste]
    let recht: [Recht]
    let codes: [Codes]
    let formeln: [Formel]
    let kenn: [Kenn]
    /// Schritte in der Reihenfolge, in der sie zählen
    struct Notfall: Codable, Identifiable, Hashable, Sendable { let id, titel, kurz: String; let p: [String] }
    let notfall: [Notfall]
    let notfalltext: String
    let test: String
}

nonisolated struct Verweis: Codable, Hashable, Sendable { let art, id: String; var knoten: String? = nil }
nonisolated struct Treffer: Codable, Identifiable, Hashable, Sendable { let id, typ, titel, text, stand: String; let ziel: Verweis }

nonisolated struct AufgabenArt: Codable, Identifiable, Hashable, Sendable { let id, name: String; let stufe: Int }
nonisolated struct Aufgabe: Codable, Sendable { let id, name, frage, e, lt: String; let stufe: Int; let l, tol: Double; let w: [String] }

nonisolated struct Fall: Codable, Sendable {
    struct Wahl: Codable, Identifiable, Hashable, Sendable { let id, name: String }
    let seed: Int
    let schwer: Bool
    let n, profil, anlage, klage, fehler: String
    let werte, namen: [String: String]
    let roh: JSONWert
    let auswahl: [Wahl]
}
nonisolated struct FallLoesung: Codable, Sendable { let richtig: Bool; let name, getippt, warum, best: String; let dafuer: [String] }

nonisolated struct Frist: Codable, Sendable {
    let pflicht, naechste, verbot: String
    let tage: Double?
    let ueberfaellig, verlustOk, les: Bool
    let verlust, grenze, tco2: Double?
    let monate: Int
}

nonisolated struct Auftrag: Codable, Sendable {
    struct Teil: Codable, Sendable { let rolle, text: String }
    let system, prompt, grundlage: String
    let verlauf: [Teil]
    let quellen: [Beleg]
}
nonisolated struct Beleg: Codable, Hashable, Identifiable, Sendable { let nr: Int; let typ, titel: String; let ziel: Verweis; var id: Int { nr } }
/// Antwort aus geprüften Sätzen und berechneten Zahlen, ohne Sprachmodell
nonisolated struct Antwort: Codable, Sendable {
    /// Antippbar: mit id zeigt der Fuchs den Eintrag als Antwort, sonst führt ziel in die App
    struct Folge: Codable, Hashable, Sendable { let t, unter, id: String; let ziel: Verweis }
    var art = "nichts", text = "Dazu steht nichts im Nachschlagewerk."
    var quellen: [Beleg] = []
    var fragen: [Folge] = []
    var gefahr: [String] = []
    /// Mehrere Einträge kommen infrage. Dann darf ein Sprachmodell auswählen.
    var unsicher = false
    var uebernehmen: Messung?
}
nonisolated struct Wahlauftrag: Codable, Sendable { let ids: [String]; let system, prompt: String }
/// Antwort eines Modells nach der Prüfung. `fakten`: vom Rechenkern ergänzt, wenn das Modell einen Druck vom Foto abgelesen hat
nonisolated struct Bereinigt: Codable, Sendable { let text: String; let weg: [String]; let fakten: [String] }

nonisolated struct Typenschild: Codable, Equatable, Sendable {
    var hersteller, n, modell, serie, baujahr, spannung: String?
    var kg, psHD, psND, strom, gwp: Double?
}
nonisolated struct Kennzeichen: Codable, Identifiable, Sendable { let k, neu, alt: String; var id: String { k } }
nonisolated struct GefundenerCode: Codable, Hashable, Sendable { let code, hersteller, modell, text, quelle: String; var url: String? = nil }

/// Beliebiger JSON-Wert zum Durchreichen
nonisolated enum JSONWert: Codable, Sendable {
    case text(String), zahl(Double), wahr(Bool), liste([JSONWert]), objekt([String: JSONWert]), nichts
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .nichts }
        else if let x = try? c.decode(Bool.self) { self = .wahr(x) }
        else if let x = try? c.decode(Double.self) { self = .zahl(x) }
        else if let x = try? c.decode(String.self) { self = .text(x) }
        else if let x = try? c.decode([JSONWert].self) { self = .liste(x) }
        else { self = .objekt(try c.decode([String: JSONWert].self)) }
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .text(let x): try c.encode(x)
        case .zahl(let x): try c.encode(x)
        case .wahr(let x): try c.encode(x)
        case .liste(let x): try c.encode(x)
        case .objekt(let x): try c.encode(x)
        case .nichts: try c.encodeNil()
        }
    }
}
