import Foundation

nonisolated struct Messung: Codable, Equatable, Sendable {
    var n = "R449A"
    var profil = "nk"
    var ventil = "tev"
    var p0u, pcu, tS, tF, tH, qe, qa, se, sa: Double?
    var strom, glas, trockner, eis, raum, still: String?
    var befund: String?
    var zeit: Date?
    var anlage: String?

    static let zahlen: [WritableKeyPath<Messung, Double?>] = [\.p0u, \.pcu, \.tS, \.tF, \.tH, \.qe, \.qa, \.se, \.sa]
    static func zahlPfad(_ id: String) -> WritableKeyPath<Messung, Double?> {
        switch id {
        case "p0u": \.p0u
        case "pcu": \.pcu
        case "tS": \.tS
        case "tF": \.tF
        case "tH": \.tH
        case "qe": \.qe
        case "qa": \.qa
        case "se": \.se
        default: \.sa
        }
    }
    static func textPfad(_ id: String) -> WritableKeyPath<Messung, String?> {
        switch id {
        case "strom": \.strom
        case "glas": \.glas
        case "trockner": \.trockner
        case "eis": \.eis
        case "raum": \.raum
        default: \.still
        }
    }
    var leer: Bool { Messung.zahlen.allSatisfy { self[keyPath: $0] == nil } && [strom, glas, trockner, eis, raum, still].allSatisfy { $0 == nil } }
}

nonisolated struct Anlage: Codable, Identifiable, Equatable, Hashable, Sendable {
    var id = UUID().uuidString
    var name = "", kunde = "", ort = "", hersteller = "", modell = "", serie = "", baujahr = ""
    var n = "R449A", profil = "nk", ventil = "tev", bau = "offen", les = "nein", alter = "neu"
    var kg, psHD, psND: Double?
    var kontrolle: String?
    var notiz = ""
    var geaendert = Date()
}

nonisolated struct Punkt: Codable, Equatable, Sendable { var ok = false; var v: Double? }

nonisolated struct Eintrag: Codable, Identifiable, Equatable, Sendable {
    var id = UUID().uuidString
    var anlage: String
    var art: String
    var datum: String
    var zeit = Date()
    var text: String?
    var kg: Double?
    var messung: Messung?
    var vermutung: [String]?
    var liste: String?
    var punkte: [Punkt]?
    var bilder: [String]?

    static let namen = ["messung": "Messung", "notiz": "Notiz", "liste": "Checkliste", "nach": "Nachgefüllt", "dicht": "Dichtheitskontrolle", "foto": "Foto", "probe": "Druck- oder Vakuumprobe", "bericht": "Arbeitsbericht"]
    static let zeichen = ["messung": "gauge.with.dots.needle.33percent", "notiz": "note.text", "liste": "checklist", "nach": "arrow.down.to.line", "dicht": "checkmark.shield", "foto": "photo", "probe": "timer", "bericht": "doc.text"]
}

nonisolated struct OffeneListe: Codable, Identifiable, Equatable, Sendable {
    var id = UUID().uuidString
    var liste: String
    var anlage: String?
    var punkte: [Punkt]
    var bemerkung = ""
    var zeit = Date()
}

nonisolated struct Notiz: Codable, Identifiable, Equatable, Hashable, Sendable { var id = UUID().uuidString; var titel = ""; var text = ""; var zeit = Date() }
nonisolated struct EigenerCode: Codable, Identifiable, Equatable, Sendable { var id = UUID().uuidString; var hersteller = "", modell = "", code = "", text = "", quelle = ""; var zeit = Date() }

/// Laufende Halteprobe: Druck mit Stickstoff oder Standprobe im Vakuum
nonisolated struct Probe: Codable, Identifiable, Equatable, Hashable, Sendable {
    var id = UUID().uuidString
    var art = "druck"
    var start = Date()
    var ende = Date()
    var p1 = 0.0
    var t1 = 20.0
    var anlage: String?
}

nonisolated struct Lernstand: Codable, Equatable, Sendable {
    var fragen: [String: Int] = [:]
    var fragenN = 0, fragenOk = 0, rechnenN = 0, rechnenOk = 0, faelleN = 0, faelleOk = 0
}

nonisolated struct Nachricht: Codable, Identifiable, Equatable, Sendable {
    var id = UUID().uuidString
    var rolle: String
    var text: String
    var belege: [Beleg] = []
    var modell = ""
    var foto = false
    var art: String?
    var fragen: [Antwort.Folge]?
    var gefahr: [String]?
    var uebernehmen: Messung?
    /// Freie Erklärung eines Sprachmodells, von der geprüften Antwort getrennt
    var ki: String?
    /// Angaben, die das Modell ohne Beleg gemacht hat. Die Sätze sind ausgeblendet.
    var weg: [String]?
    /// Vom Rechenkern ergänzt, wenn das Modell einen Druck vom Foto abgelesen hat
    var gerechnet: [String]?
    static func == (a: Nachricht, b: Nachricht) -> Bool { a.id == b.id && a.text == b.text && a.ki == b.ki }
}

nonisolated struct Einstellungen: Codable, Equatable, Sendable {
    var rolle = 0
    var anzeige = "auto"
    var hoehe = 0.0
    var betrieb = "", techniker = ""
    var ki = "auto"
    var dienstURL = "", dienstModell = ""
    /// Versteht das Modell des eigenen Dienstes Bilder?
    var dienstSieht = true
    var psi = false
    var favoriten: [String] = ["fgas", "wasser", "drucktest"]
    var zuletzt: [String] = ["R449A", "R290", "R32", "R410A"]
    var vorgaben: [String: [String: [Double]]] = [:]
    var werkzeug = 0
    var messwerteMitgeben = true
    /// Darf ein Sprachmodell Antworten in eigenen Worten erklären?
    var erklaeren = false
    /// Ein starkes Modell antwortet dann bei jeder Frage mit, ohne weiteren Tipp
    var erklaerenImmer = false
    /// Nach der ersten gelungenen Übernahme öffnet der Knopf testo Smart ohne Anleitung
    var testoKlappt = false
}

nonisolated struct Daten: Codable, Sendable {
    var version = 1
    var messung = Messung()
    var anlagen: [Anlage] = []
    var eintraege: [Eintrag] = []
    var listen: [OffeneListe] = []
    var notizen: [Notiz] = []
    var codes: [EigenerCode] = []
    var proben: [Probe] = []
    var rechner: [String: [String: JSONWert]] = [:]
    var lernen = Lernstand()
    var einst = Einstellungen()
    var chat: [Nachricht] = []
    /// Entwürfe der Arbeitsberichte je Anlage
    var berichte: [String: String] = [:]
}

nonisolated enum Ablage {
    static let ordner: URL = {
        let u = URL.applicationSupportDirectory.appending(path: "KaelteFuchs", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: u.appending(path: "Bilder"), withIntermediateDirectories: true)
        return u
    }()
    static var datei: URL { ordner.appending(path: "daten.json") }
    static func bild(_ id: String) -> URL { ordner.appending(path: "Bilder/\(id).jpg") }

    static func kodiere(_ d: Daten) throws -> Data {
        let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; e.outputFormatting = [.sortedKeys]
        return try e.encode(d)
    }
    /// Fehlende Felder älterer Sicherungen bekommen die Vorgabewerte.
    static func dekodiere(_ roh: Data) throws -> Daten {
        let basis = try JSONSerialization.jsonObject(with: kodiere(Daten())) as? [String: Any] ?? [:]
        guard let neu = try JSONSerialization.jsonObject(with: roh) as? [String: Any] else { throw KernFehler(text: "Die Datei ist keine KälteFuchs-Sicherung.") }
        guard neu["anlagen"] != nil, neu["einst"] != nil else { throw KernFehler(text: "Die Datei ist keine KälteFuchs-Sicherung.") }
        let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601
        return try d.decode(Daten.self, from: JSONSerialization.data(withJSONObject: mische(basis, neu)))
    }
    private static func mische(_ a: [String: Any], _ b: [String: Any]) -> [String: Any] {
        a.merging(b) { x, y in
            if let x = x as? [String: Any], let y = y as? [String: Any] { return mische(x, y) }
            return y
        }
    }
    static func lade() -> Daten? { (try? Data(contentsOf: datei)).flatMap { try? dekodiere($0) } }
    static func schreibe(_ d: Daten) {
        guard let roh = try? kodiere(d) else { return }
        try? roh.write(to: datei, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}
