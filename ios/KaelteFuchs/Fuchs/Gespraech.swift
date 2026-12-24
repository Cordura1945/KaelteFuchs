import SwiftUI
import Observation

/// Führt das Gespräch. Zuerst kommt immer die geprüfte Antwort aus dem Kern.
/// Ein Sprachmodell darf auswählen, wenn mehrere Einträge infrage kommen, und auf Wunsch erklären.
@Observable final class Gespraech {
    static let gemeinsam = Gespraech()
    var laufend = ""
    var laeuft = false
    /// Nachricht, zu der gerade eine Erklärung entsteht
    var erklaert: String?
    /// Wie lange das Modell zum Auswählen Zeit hat
    @ObservationIgnored var frist: Duration = .seconds(12)
    @ObservationIgnored private var lauf: Task<Void, Never>?
    /// Fotos der letzten Fragen, nur solange die App läuft
    @ObservationIgnored private var fotos: [String: (bild: CGImage?, text: String)] = [:]

    /// Welches Modell hilft? nil heißt: nur Nachschlagewerk
    static func modell(_ e: Einstellungen) -> (any Sprachmodell)? {
        switch e.ki {
        case "aus": nil
        case "dienst": dienst(e)
        default: AppleModell.zustand == .bereit ? AppleModell() : dienst(e)
        }
    }
    private static func dienst(_ e: Einstellungen) -> (any Sprachmodell)? {
        guard let u = URL(string: e.dienstURL), u.scheme == "https" || u.scheme == "http" && ["localhost", "127.0.0.1"].contains(u.host() ?? "") || u.scheme == "http" && (u.host() ?? "").hasSuffix(".local"), !e.dienstModell.isEmpty else { return nil }
        return DienstModell(basis: u, modell: e.dienstModell, schluessel: Schluesselbund.lies(), sieht: e.dienstSieht)
    }
    static func status(_ e: Einstellungen) -> String {
        let basis = "Antworten kommen aus Rechenkern und Nachschlagewerk."
        if let m = modell(e) { return basis + " Bei unklaren Fragen sucht \(m.name) den passenden Eintrag heraus." }
        return e.ki == "aus" ? basis : basis + " " + AppleModell.warum(AppleModell.zustand)
    }

    /// Frage war gesprochen, dann liest der Fuchs die Antwort auch vor
    @ObservationIgnored private var vorlesen = false

    func frage(_ text: String, _ m: Modell, gesprochen: Bool = false) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !laeuft, !t.isEmpty || m.anhang != nil else { return }
        vorlesen = gesprochen
        let foto = m.anhangText, hat = m.anhang != nil, bild = m.anhang?.verkleinertFuerText().cgImage
        let fr = t.isEmpty ? "Was erkennst du auf dem Foto?" : t
        let n = Nachricht(rolle: "nutzer", text: fr, foto: hat)
        if hat { fotos[n.id] = (bild, foto) }
        m.d.chat.append(n)
        m.anhang = nil
        m.anhangText = ""
        let a = m.antwort(fr, foto: foto, hatFoto: hat)
        guard a.unsicher, !hat, let modell = Self.modell(m.d.einst), let w = m.wahlauftrag(fr) else {
            zeige(a, m)
            ergaenze(hat, m)
            return
        }
        laeuft = true
        lauf = Task {
            let wahl: [String] = await modell.waehle(w, frist: frist).flatMap { try? m.kern.frage("wahlErgebnis", $0, w.ids) } ?? []
            if !Task.isCancelled { zeige(wahl.isEmpty ? a : m.antwort(fr, gewaehlt: wahl), m, wahl: wahl.isEmpty ? nil : modell.name) }
            laeuft = false
            if !Task.isCancelled { ergaenze(false, m) }
        }
    }
    /// Darf dieses Modell zu dieser Antwort etwas sagen? Bei Schutzeinrichtungen und Herstellerwerten bleibt es bei der festen Antwort.
    /// Kleine Modelle erklären nur, was geprüft dasteht. Starke dürfen auch dann antworten, wenn kein Eintrag passt.
    static func darf(_ art: String, _ ki: any Sprachmodell) -> Bool {
        switch art {
        case "schutz", "ablassen", "herstellerwert", "notfall": false
        case "foto": ki.sieht
        case "nichts", "auswahl": !ki.klein
        default: true
        }
    }
    /// Zu einem Foto antwortet ein Modell, das Bilder sieht, von selbst. Sonst nur, wenn der Nutzer das für jede Frage will.
    private func ergaenze(_ foto: Bool, _ m: Modell) {
        guard m.d.einst.erklaeren, let ki = Self.modell(m.d.einst), let l = m.d.chat.last, Self.darf(l.art ?? "", ki) else { return }
        if foto ? ki.sieht : m.d.einst.erklaerenImmer && !ki.klein { erklaere(l.id, m) }
    }
    /// Der Nutzer hat einen vorgeschlagenen Eintrag angetippt
    func nimm(_ f: Antwort.Folge, _ m: Modell) {
        guard !laeuft else { return }
        m.d.chat.append(Nachricht(rolle: "nutzer", text: f.t))
        zeige(m.antwort(f.t, gewaehlt: [f.id]), m)
        ergaenze(false, m)
    }
    private func zeige(_ a: Antwort, _ m: Modell, wahl: String? = nil) {
        m.d.chat.append(Nachricht(rolle: "fuchs", text: a.text, belege: a.quellen, modell: wahl.map { "Ausgewählt mit \($0)" } ?? "", art: a.art, fragen: a.fragen.isEmpty ? nil : a.fragen, gefahr: a.gefahr.isEmpty ? nil : a.gefahr, uebernehmen: a.uebernehmen))
        if m.d.chat.count > 60 { m.d.chat.removeFirst(m.d.chat.count - 60) }
        if vorlesen, let n = m.d.chat.last { vorlesen = false; Vorleser.gemeinsam.lies(n, m) }
    }

    /// Freie Erklärung zur geprüften Antwort. Sätze mit unbelegten Angaben werden ausgeblendet.
    func erklaere(_ id: String, _ m: Modell) {
        guard !laeuft, let i = m.d.chat.firstIndex(where: { $0.id == id }), i > 0, let modell = Self.modell(m.d.einst) else { return }
        let fr = m.d.chat[i - 1].text, vor = Array(m.d.chat.prefix(i - 1)), foto = fotos[m.d.chat[i - 1].id]
        laeuft = true
        laufend = ""
        erklaert = id
        lauf = Task {
            @MainActor func setze(_ f: (inout Nachricht) -> Void) { if let k = m.d.chat.firstIndex(where: { $0.id == id }) { f(&m.d.chat[k]) } }
            do {
                let a = try m.auftrag(fr, klein: modell.klein, foto: foto?.text ?? "", hatFoto: m.d.chat[i - 1].foto, sieht: modell.sieht && foto?.bild != nil, vor: vor)
                var roh = ""
                for try await teil in modell.antworte(a, bild: modell.sieht ? foto?.bild : nil) { roh = teil; laufend = teil }
                let b: Bereinigt = try m.kern.frage("bereinige", roh, a.grundlage, modell.sieht && foto?.bild != nil, m.luftdruck)
                setze { $0.ki = b.text.isEmpty ? "Die Erklärung enthielt nur Angaben ohne Beleg und ist deshalb ausgeblendet." : b.text; $0.weg = b.weg.isEmpty ? nil : b.weg; $0.gerechnet = b.fakten.isEmpty ? nil : b.fakten; $0.modell = modell.name }
            } catch is CancellationError {} catch { setze { $0.ki = error.localizedDescription } }
            laufend = ""
            erklaert = nil
            laeuft = false
        }
    }
    func anhalten() { lauf?.cancel() }
}
