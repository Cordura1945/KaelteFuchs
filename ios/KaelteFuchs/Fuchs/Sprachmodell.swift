import Foundation
import CoreGraphics
import Security
import FoundationModels
import UIKit

nonisolated struct KiFehler: LocalizedError { let text: String; var errorDescription: String? { text } }

/// Ein Sprachmodell formuliert nur. Fakten und Zahlen kommen vorher aus dem Rechenkern, danach wird die Antwort geprüft.
nonisolated protocol Sprachmodell: Sendable {
    var name: String { get }
    /// Kleine Modelle bekommen weniger Text
    var klein: Bool { get }
    var sieht: Bool { get }
    /// Liefert den bisherigen Gesamttext, bis die Antwort fertig ist
    func antworte(_ a: Auftrag, bild: CGImage?) -> AsyncThrowingStream<String, any Error>
}

nonisolated extension Sprachmodell {
    /// Das Modell nennt nur Nummern passender Einträge. Dauert es zu lange, gilt das Ergebnis der Suche.
    func waehle(_ w: Wahlauftrag, frist: Duration) async -> String? {
        let a = Auftrag(system: w.system, prompt: w.prompt, grundlage: "", verlauf: [], quellen: [])
        return await withTaskGroup(of: String?.self) { g in
            g.addTask { var t = ""; do { for try await x in antworte(a, bild: nil) { t = x } } catch { return nil }; return t }
            g.addTask { try? await Task.sleep(for: frist); return nil }
            let erste = await g.next() ?? nil
            g.cancelAll()
            return erste
        }
    }
}

nonisolated extension Auftrag {
    var gespraech: String {
        verlauf.isEmpty ? prompt : "BISHERIGES GESPRÄCH\n" + verlauf.map { ($0.rolle == "nutzer" ? "Nutzer: " : "Fuchs: ") + $0.text }.joined(separator: "\n") + "\n\n" + prompt
    }
}

/// Apples Modell auf dem Gerät: kostenlos, ohne Netz, ohne Konto
nonisolated struct AppleModell: Sprachmodell {
    enum Zustand: Equatable { case bereit, geraet, aus, laedt, sprache }
    let name = "Apple Intelligence, auf dem Gerät"
    let klein = true
    // Bilder versteht Apples Modell ab iOS 27. SDK26 setzt der Testlauf mit Xcode 26, dort gibt es die Schnittstelle noch nicht.
    #if SDK26
    let sieht = false
    #else
    var sieht: Bool { if #available(iOS 27.0, *) { true } else { false } }
    #endif

    static var zustand: Zustand {
        switch SystemLanguageModel.default.availability {
        case .available: SystemLanguageModel.default.supportsLocale(Locale(identifier: "de_DE")) ? .bereit : .sprache
        case .unavailable(.appleIntelligenceNotEnabled): .aus
        case .unavailable(.modelNotReady): .laedt
        default: .geraet
        }
    }
    static func warum(_ z: Zustand) -> String {
        switch z {
        case .bereit: "Apple Intelligence hilft auf deinem Gerät, kostenlos und ohne Netz."
        case .aus: "Apple Intelligence ist ausgeschaltet. Einschalten kannst du es in den iOS-Einstellungen unter Apple Intelligence und Siri."
        case .laedt: "Apple Intelligence lädt noch das Modell. Versuch es später noch einmal."
        case .sprache: "Apple Intelligence unterstützt auf diesem Gerät noch kein Deutsch."
        case .geraet: "Dieses Gerät unterstützt Apple Intelligence nicht."
        }
    }

    func antworte(_ a: Auftrag, bild: CGImage?) -> AsyncThrowingStream<String, any Error> {
        AsyncThrowingStream { fort in
            let lauf = Task {
                do {
                    let sitzung = LanguageModelSession(instructions: a.system)
                    let o = GenerationOptions(temperature: 0.2, maximumResponseTokens: 900)
                    #if !SDK26
                    if #available(iOS 27.0, *), let bild {
                        let p = Prompt { a.gespraech; Attachment(bild) }
                        for try await t in sitzung.streamResponse(to: p, options: o) { fort.yield(t.content) }
                        fort.finish()
                        return
                    }
                    #endif
                    for try await t in sitzung.streamResponse(to: a.gespraech, options: o) { fort.yield(t.content) }
                    fort.finish()
                } catch is CancellationError { fort.finish(throwing: CancellationError()) } catch { fort.finish(throwing: KiFehler(text: "Das Modell auf dem Gerät konnte diese Frage nicht beantworten.")) }
            }
            fort.onTermination = { _ in lauf.cancel() }
        }
    }
}

/// Eigener Dienst mit OpenAI-kompatibler Schnittstelle, zum Beispiel ein freies Modell auf dem Firmenserver
nonisolated struct DienstModell: Sprachmodell {
    let basis: URL
    let modell: String
    let schluessel: String
    var name: String { "\(modell) über \(basis.host() ?? "eigenen Dienst")" }
    let klein = false
    let sieht: Bool

    /// Text oder Text mit Bild, so wie es die OpenAI-kompatible Schnittstelle erwartet
    private nonisolated struct Bild: Encodable { let url: String }
    private nonisolated struct Teil: Encodable { let type: String; var text: String?; var image_url: Bild? }
    private nonisolated enum Inhalt: Encodable {
        case text(String), teile([Teil])
        func encode(to e: any Encoder) throws { var c = e.singleValueContainer(); switch self { case .text(let t): try c.encode(t); case .teile(let t): try c.encode(t) } }
    }
    private nonisolated struct Nachricht: Encodable { let role: String; let content: Inhalt }
    /// Die Obergrenze stoppt Modelle, die sich in Wiederholungen verlieren. Manche starken Modelle lehnen beide Vorgaben ab oder kommen damit zu keiner Antwort, dann geht die Frage ohne sie noch einmal hinaus.
    private nonisolated struct Anfrage: Encodable { let model: String; let messages: [Nachricht]; let stream = true; var temperature: Double?; var max_tokens: Int? }
    /// Für die üblichen Modelle reichen rund 1500 Bildpunkte an der langen Seite
    private static func bildLink(_ b: CGImage) -> String? {
        let k = min(1, 1560 / CGFloat(max(b.width, b.height))), g = CGSize(width: CGFloat(b.width) * k, height: CGFloat(b.height) * k), f = UIGraphicsImageRendererFormat()
        f.scale = 1
        let j = UIGraphicsImageRenderer(size: g, format: f).jpegData(withCompressionQuality: 0.8) { _ in UIImage(cgImage: b).draw(in: CGRect(origin: .zero, size: g)) }
        return "data:image/jpeg;base64," + j.base64EncodedString()
    }
    /// Ein Textstück der Antwort. Modelle, die vorher nachdenken, schicken es in Teilen: Davon zählt nur, was als Text gekennzeichnet ist.
    nonisolated struct Stueck: Decodable {
        struct Wahl: Decodable { let delta: Delta? }
        struct Teil: Decodable { let type: String?; let text: String? }
        struct Delta: Decodable {
            let text: String?
            private enum Feld: CodingKey { case content }
            init(from d: any Decoder) throws {
                let c = try d.container(keyedBy: Feld.self)
                if let t = try? c.decode(String.self, forKey: .content) { text = t } else { text = (try? c.decode([Teil].self, forKey: .content))?.filter { $0.type == nil || $0.type == "text" }.compactMap(\.text).joined() }
            }
        }
        let choices: [Wahl]?
        static func lies(_ zeile: String) -> String? { (try? JSONDecoder().decode(Stueck.self, from: Data(zeile.utf8)))?.choices?.first?.delta?.text }
    }

    func antworte(_ a: Auftrag, bild: CGImage?) -> AsyncThrowingStream<String, any Error> {
        AsyncThrowingStream { fort in
            let lauf = Task {
                do {
                    var teile = [Teil(type: "text", text: a.gespraech)]
                    if sieht, let bild, let u = Self.bildLink(bild) { teile.append(Teil(type: "image_url", image_url: Bild(url: u))) }
                    let fragen = [Nachricht(role: "system", content: .text(a.system)), Nachricht(role: "user", content: teile.count > 1 ? .teile(teile) : .text(a.gespraech))]
                    var r = URLRequest(url: basis.appending(path: "chat/completions"), timeoutInterval: 180)
                    r.httpMethod = "POST"
                    r.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    if !schluessel.isEmpty { r.setValue("Bearer \(schluessel)", forHTTPHeaderField: "Authorization") }
                    var ohne = false, text = ""
                    while true {
                        r.httpBody = try JSONEncoder().encode(ohne ? Anfrage(model: modell, messages: fragen) : Anfrage(model: modell, messages: fragen, temperature: 0.2, max_tokens: 3000))
                        let (bytes, antwort) = try await URLSession.shared.bytes(for: r), code = (antwort as? HTTPURLResponse)?.statusCode ?? 0
                        if code == 400, !ohne { ohne = true; continue }
                        guard code == 200 else { throw KiFehler(text: [400: teile.count > 1 ? "Der Dienst hat die Frage abgelehnt. Vielleicht versteht das Modell keine Bilder." : "Der Dienst hat die Frage abgelehnt.", 401: "Der Dienst hat den Schlüssel abgelehnt.", 403: "Der Dienst hat den Schlüssel abgelehnt.", 404: "Adresse oder Modellname stimmt nicht.", 429: "Das Kontingent des Dienstes ist gerade erschöpft."][code] ?? "Der KI-Dienst meldet Fehler \(code).") }
                        for try await z in bytes.lines where z.hasPrefix("data:") {
                            let d = z.dropFirst(5).trimmingCharacters(in: .whitespaces)
                            if d == "[DONE]" { break }
                            if let c = Stueck.lies(d), !c.isEmpty { text += c; fort.yield(Self.ohneGedanken(text)) }
                        }
                        // Ein Modell, das lange nachdenkt, verbraucht die Obergrenze, bevor die Antwort beginnt
                        if Self.ohneGedanken(text).isEmpty, !ohne { ohne = true; text = ""; continue }
                        break
                    }
                    if Self.ohneGedanken(text).isEmpty { throw KiFehler(text: "Der KI-Dienst hat leer geantwortet.") }
                    fort.finish()
                } catch let e as KiFehler { fort.finish(throwing: e) } catch is CancellationError { fort.finish(throwing: CancellationError()) } catch { fort.finish(throwing: KiFehler(text: "Der KI-Dienst ist nicht erreichbar.")) }
            }
            fort.onTermination = { _ in lauf.cancel() }
        }
    }
    /// Manche freien Modelle schreiben ihre Überlegungen mit. Die gehören nicht in die Antwort.
    static func ohneGedanken(_ t: String) -> String {
        guard let a = t.range(of: "<think>") else { return t.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard let b = t.range(of: "</think>") else { return "" }
        return (t[..<a.lowerBound] + t[b.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Schlüssel des eigenen Dienstes liegt im Schlüsselbund, nicht in den App-Daten und nicht in Sicherungen
nonisolated enum Schluesselbund {
    private static let basis: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "de.kaeltefuchs.dienst", kSecAttrAccount as String: "schluessel"]
    static func lies() -> String {
        var q = basis, r: AnyObject?
        q[kSecReturnData as String] = true
        return SecItemCopyMatching(q as CFDictionary, &r) == errSecSuccess ? (r as? Data).map { String(decoding: $0, as: UTF8.self) } ?? "" : ""
    }
    static func schreibe(_ s: String) {
        SecItemDelete(basis as CFDictionary)
        guard !s.isEmpty else { return }
        var q = basis
        q[kSecValueData as String] = Data(s.utf8)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        SecItemAdd(q as CFDictionary, nil)
    }
}
