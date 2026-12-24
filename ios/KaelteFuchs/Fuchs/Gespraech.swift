import SwiftUI
import Observation

/// Führt das Gespräch: Fakten sammeln, Modell formulieren lassen, Antwort prüfen
@Observable final class Gespraech {
    static let gemeinsam = Gespraech()
    var laufend = ""
    var laeuft = false
    @ObservationIgnored private var lauf: Task<Void, Never>?

    /// Welches Modell antwortet? nil heißt: nur Nachschlagewerk
    static func modell(_ e: Einstellungen) -> (any Sprachmodell)? {
        switch e.ki {
        case "aus": nil
        case "dienst": dienst(e)
        default: AppleModell.zustand == .bereit ? AppleModell() : dienst(e)
        }
    }
    private static func dienst(_ e: Einstellungen) -> (any Sprachmodell)? {
        guard let u = URL(string: e.dienstURL), u.scheme == "https" || u.scheme == "http" && ["localhost", "127.0.0.1"].contains(u.host() ?? "") || u.scheme == "http" && (u.host() ?? "").hasSuffix(".local"), !e.dienstModell.isEmpty else { return nil }
        return DienstModell(basis: u, modell: e.dienstModell, schluessel: Schluesselbund.lies())
    }
    static func status(_ e: Einstellungen) -> String {
        if let m = modell(e) { return m is AppleModell ? AppleModell.warum(.bereit) : "Antwortet mit \(m.name)." }
        if e.ki == "aus" { return "KI ist ausgeschaltet. Antworten kommen aus dem Nachschlagewerk." }
        return AppleModell.warum(AppleModell.zustand) + " Bis dahin antwortet das Nachschlagewerk."
    }

    func frage(_ text: String, _ m: Modell) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !laeuft, !t.isEmpty || m.anhang != nil else { return }
        let bild = m.anhang?.verkleinertFuerText().cgImage, foto = m.anhangText, hat = m.anhang != nil
        let fr = t.isEmpty ? "Was erkennst du auf dem Foto, und was ist für mich wichtig?" : t
        m.d.chat.append(Nachricht(rolle: "nutzer", text: fr, foto: hat))
        m.anhang = nil
        m.anhangText = ""
        guard let modell = Self.modell(m.d.einst) else { ohne(fr, foto, m); return }
        laeuft = true
        laufend = ""
        lauf = Task {
            do {
                let a = try m.auftrag(fr, klein: modell.klein, foto: foto)
                var antwort = ""
                for try await teil in modell.antworte(a, bild: modell.sieht ? bild : nil) { antwort = teil; laufend = teil }
                let offen: [String] = (try? m.kern.frage("pruefe", antwort, a.grundlage)) ?? []
                let genannt: [Beleg] = (try? m.kern.frage("belege", antwort, a.quellen)) ?? []
                m.d.chat.append(Nachricht(rolle: "fuchs", text: antwort, belege: genannt.isEmpty ? Array(a.quellen.prefix(3)) : genannt, ungeprueft: offen, modell: modell.name))
            } catch is CancellationError {
                if !laufend.isEmpty { m.d.chat.append(Nachricht(rolle: "fuchs", text: laufend + "\n\n(angehalten)", modell: modell.name)) }
            } catch {
                m.d.chat.append(Nachricht(rolle: "hinweis", text: error.localizedDescription + " Hier ist, was das Nachschlagewerk dazu hat:"))
                ohne(fr, foto, m)
            }
            if m.d.chat.count > 60 { m.d.chat.removeFirst(m.d.chat.count - 60) }
            laufend = ""
            laeuft = false
        }
    }
    func anhalten() { lauf?.cancel() }
    private func ohne(_ f: String, _ foto: String, _ m: Modell) {
        let o = m.ohneKI(f, foto: foto)
        m.d.chat.append(Nachricht(rolle: "fuchs", text: o.text, belege: o.quellen, modell: "Nachschlagewerk"))
    }
}
