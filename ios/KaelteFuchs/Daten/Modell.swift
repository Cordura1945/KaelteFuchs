import SwiftUI
import Observation

@Observable final class Modell {
    static let gemeinsam = Modell()

    var d: Daten { didSet { sichernBald() } }
    @ObservationIgnored private var sichern: Task<Void, Never>?
    @ObservationIgnored let kern = Kern.gemeinsam

    let mittel: [Mittel]
    let profile: [Profil]
    let wissen: Wissen
    let rechner: [RechnerDef]
    let beobachtungen: [Beobachtung]
    /// Foto, das zur nächsten Frage gehört. Wird nicht gespeichert.
    var anhang: UIImage?
    var anhangText = ""

    init() {
        let arg = ProcessInfo.processInfo.arguments
        if arg.contains("-leer") { try? FileManager.default.removeItem(at: Ablage.datei) }
        let k = Kern.gemeinsam
        // Diese Inhalte liegen im App-Paket. Fehlen sie, ist das Paket beschädigt.
        mittel = try! k.frage("mittel")
        profile = try! k.frage("profile")
        wissen = try! k.frage("wissen")
        rechner = try! k.frage("rechner")
        beobachtungen = try! k.frage("beobachtungen")
        d = Ablage.lade() ?? Daten()
        Beispiele.anwenden(arg, auf: self)
    }

    private func sichernBald() {
        sichern?.cancel()
        sichern = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            self?.jetztSichern()
        }
    }
    func jetztSichern() { Ablage.schreibe(d) }

    // MARK: Messung
    var m: Messung { get { d.messung } set { d.messung = newValue } }
    var luftdruck: Double { 1.01325 * pow(1 - 2.25577e-5 * d.einst.hoehe, 5.25588) }
    var stufe: Int { d.einst.rolle == 0 ? 2 : d.einst.rolle }
    func mittel(_ n: String) -> Mittel { mittel.first { $0.n == n } ?? mittel[0] }
    func profil(_ id: String) -> Profil { profile.first { $0.id == id } ?? profile[0] }
    func felder(_ profil: String) -> [MessFeld] { (try? kern.frage("felder", profil)) ?? [] }
    func vorgabe(_ profil: String) -> [String: [Double]]? { d.einst.vorgaben[profil] }

    func setze(_ id: String, _ v: Double?) {
        var x = m
        x[keyPath: Messung.zahlPfad(id)] = v
        x.zeit = Date()
        x.befund = nil
        m = x
    }
    func setzeText(_ id: String, _ v: String?) {
        var x = m
        x[keyPath: Messung.textPfad(id)] = v
        x.zeit = Date()
        x.befund = nil
        m = x
    }
    /// Anlagenart und Expansionsorgan, die zum Kältemittel passen. Was schon passt, bleibt.
    func anlageZu(_ n: String, _ profil: String, _ ventil: String) -> AnlageZu { (try? kern.frage("anlageZu", n, profil, ventil)) ?? AnlageZu(profil: profil, ventil: ventil) }
    /// Das Expansionsorgan wechselt mit der Anlagenart, solange es auf dem üblichen stand
    func ventilZu(_ alt: String, _ neu: String, _ ventil: String) -> String { (try? kern.frage("ventilZu", alt, neu, ventil)) ?? ventil }
    var anlagenart: String {
        get { m.profil }
        set { if newValue != m.profil { var x = m; x.ventil = ventilZu(m.profil, newValue, m.ventil); x.profil = newValue; x.befund = nil; m = x } }
    }
    func waehleMittel(_ n: String) {
        if n != m.n {
            let z = anlageZu(n, m.profil, m.ventil)
            var x = m
            x.n = n; x.profil = z.profil; x.ventil = z.ventil; x.befund = nil
            m = x
        }
        var z = d.einst.zuletzt.filter { $0 != n }
        z.insert(n, at: 0)
        d.einst.zuletzt = Array(z.prefix(6))
    }
    func neueMessung(_ a: Anlage? = nil) {
        var x = Messung()
        x.n = a?.n ?? m.n
        x.profil = a?.profil ?? m.profil
        x.ventil = a?.ventil ?? m.ventil
        x.anlage = a?.id
        m = x
    }
    func instrument() -> Instrument? { try? kern.frage("instrument", m, luftdruck, vorgabe(m.profil)) }
    func auswertung() -> Auswertung { (try? kern.frage("auswertung", m, luftdruck, vorgabe(m.profil))) ?? .init(fehler: "Mit diesen Werten ist keine Auswertung möglich.", fehlt: nil, anzahl: nil, sicher: nil, warnungen: nil, kreis: nil, merkmale: nil, rang: nil, naechste: nil, sparen: nil) }

    // MARK: Anlagen
    static let tagFormat: DateFormatter = {
        let f = DateFormatter(); f.calendar = Calendar(identifier: .gregorian); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    var heute: String { Modell.tagFormat.string(from: Date()) }
    static func datum(_ iso: String) -> String { iso.split(separator: "-").reversed().joined(separator: ".") }
    func anlage(_ id: String?) -> Anlage? { d.anlagen.first { $0.id == id } }
    func eintraege(_ id: String) -> [Eintrag] { d.eintraege.filter { $0.anlage == id }.sorted { ($0.datum, $0.zeit) > ($1.datum, $1.zeit) } }

    private nonisolated struct AnlageKern: Encodable { let n, profil, bau, les, alter: String; let kg: Double?; let kontrolle: String? }
    private nonisolated struct EintragKern: Encodable { let art, datum: String; let kg: Double? }
    func frist(_ a: Anlage) -> Frist? {
        let e = d.eintraege.filter { $0.anlage == a.id && ($0.art == "dicht" || $0.art == "nach") }.map { EintragKern(art: $0.art, datum: $0.datum, kg: $0.kg) }
        return try? kern.frage("stand", AnlageKern(n: a.n, profil: a.profil, bau: a.bau, les: a.les, alter: a.alter, kg: a.kg, kontrolle: a.kontrolle), e, heute)
    }
    func sichere(_ a: Anlage) {
        var b = a
        b.geaendert = Date()
        if let i = d.anlagen.firstIndex(where: { $0.id == a.id }) { d.anlagen[i] = b } else { d.anlagen.append(b) }
    }
    func loesche(_ a: Anlage) {
        for e in d.eintraege where e.anlage == a.id { loescheBilder(e) }
        d.eintraege.removeAll { $0.anlage == a.id }
        d.anlagen.removeAll { $0.id == a.id }
        if m.anlage == a.id { m.anlage = nil }
    }
    func loesche(_ e: Eintrag) { loescheBilder(e); d.eintraege.removeAll { $0.id == e.id } }
    private func loescheBilder(_ e: Eintrag) { for b in e.bilder ?? [] { try? FileManager.default.removeItem(at: Ablage.bild(b)) } }
    func lege(_ e: Eintrag) { d.eintraege.append(e) }
    func speichereMessung(in id: String) {
        var x = m
        x.anlage = id
        let a = auswertung()
        lege(Eintrag(anlage: id, art: "messung", datum: heute, messung: x, vermutung: (a.anzahl ?? 0) >= 3 ? (a.rang ?? []).filter { $0.p > 0.12 }.prefix(2).map(\.name) : nil))
        m.anlage = id
    }

    // MARK: Suche
    private nonisolated struct Eigen: Encodable { let id, typ, titel, text, tags: String; let ziel: Verweis }
    private var eigene: [Eigen] {
        d.anlagen.map { Eigen(id: $0.id, typ: "Anlage", titel: $0.name, text: [$0.kunde, $0.ort, $0.hersteller, $0.modell, $0.n, $0.notiz].filter { !$0.isEmpty }.joined(separator: ", "), tags: "", ziel: Verweis(art: "anlage", id: $0.id)) }
        + d.notizen.map { Eigen(id: $0.id, typ: "Notiz", titel: $0.titel.isEmpty ? "Notiz" : $0.titel, text: $0.text, tags: "", ziel: Verweis(art: "notiz", id: $0.id)) }
        + d.codes.map { Eigen(id: $0.id, typ: "Dein Code", titel: "\($0.code), \($0.hersteller) \($0.modell)", text: $0.text, tags: "fehlercode alarm", ziel: Verweis(art: "eigenercode", id: $0.id)) }
    }
    func suche(_ q: String) -> [Treffer] { q.trimmingCharacters(in: .whitespaces).isEmpty ? [] : (try? kern.frage("suche", q, eigene, 30)) ?? [] }

    private nonisolated struct AuftragKern: Encodable { let frage: String; let verlauf: [Auftrag.Teil]; let stufe: Int; let m: Messung?; let vorgabe: [String: [Double]]?; let L: Double; let eigene: [Eigen]; let klein: Bool; let foto: String; let hatFoto: Bool; let sieht: Bool; let eigeneCodes: [GefundenerCode]; let gewaehlt: [String]? }
    private func auftragKern(_ f: String, klein: Bool, foto: String, hatFoto: Bool = false, sieht: Bool = false, gewaehlt: [String]? = nil, vor: [Nachricht]? = nil) -> AuftragKern {
        let mit = d.einst.messwerteMitgeben && m.p0u != nil && m.pcu != nil
        return AuftragKern(frage: f, verlauf: (vor ?? d.chat.dropLast()).filter { $0.rolle != "hinweis" }.map { .init(rolle: $0.rolle, text: $0.text) }, stufe: stufe, m: mit ? m : nil, vorgabe: vorgabe(m.profil), L: luftdruck, eigene: eigene, klein: klein, foto: foto, hatFoto: hatFoto, sieht: sieht, eigeneCodes: d.codes.map { GefundenerCode(code: $0.code, hersteller: $0.hersteller, modell: $0.modell, text: $0.text, quelle: "eigener Eintrag") }, gewaehlt: gewaehlt)
    }
    func auftrag(_ f: String, klein: Bool, foto: String, hatFoto: Bool, sieht: Bool, vor: [Nachricht]) throws -> Auftrag { try kern.frage("auftrag", auftragKern(f, klein: klein, foto: foto, hatFoto: hatFoto, sieht: sieht, vor: vor)) }
    func antwort(_ f: String, foto: String = "", hatFoto: Bool = false, gewaehlt: [String]? = nil) -> Antwort { (try? kern.frage("antwort", auftragKern(f, klein: false, foto: foto, hatFoto: hatFoto, gewaehlt: gewaehlt))) ?? Antwort() }
    func wahlauftrag(_ f: String) -> Wahlauftrag? { try? kern.frage("wahlauftrag", auftragKern(f, klein: true, foto: "")) }
    /// Kurze Antwort zum Vorlesen, unabhängig vom laufenden Gespräch
    func vorlesen(_ f: String) -> String { (try? kern.frage("vorlesen", auftragKern(f, klein: false, foto: "", vor: []))) ?? "Das konnte ich nicht nachschlagen." }
    func verwandt(_ t: String) -> [Treffer] { (try? kern.frage("verwandt", t)) ?? [] }
}
