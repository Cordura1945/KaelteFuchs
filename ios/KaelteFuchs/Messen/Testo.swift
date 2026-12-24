import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Ergebnis des Rechenkerns aus einem Export von testo Smart
nonisolated struct TestoMessung: Codable, Identifiable, Sendable {
    struct Weitere: Codable, Hashable, Sendable { let l, t: String }
    var id: String { geraet ?? fehler ?? "testo" }
    let geraet, n, mittelName, fehler: String?
    let werte: [String: Double]?
    let weitere: [Weitere]?
    let warnungen: [String]?
    let zeit: Double?
}

/// Holt Messwerte aus testo Smart. Offene Schnittstelle von Testo: Die App misst, der Nutzer exportiert als JSON, danach öffnet testo Smart wieder KälteFuchs.
enum Testo {
    static let schema = "testoapp+de.kaeltefuchs.app"
    private static let start = URL(string: "testosmartprobes://start?bundleid=de.kaeltefuchs.app&userinfo=messen")!

    static var vorhanden: Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-testo") { return true }
        #endif
        return UIApplication.shared.canOpenURL(start)
    }
    static func oeffne(_ geklappt: @escaping @MainActor (Bool) -> Void) { UIApplication.shared.open(start, options: [:]) { ja in Task { @MainActor in geklappt(ja) } } }

    /// Antwort von testo Smart, nil bei anderen Links
    static func lies(_ url: URL, _ m: Modell) -> TestoMessung? {
        guard url.scheme?.lowercased() == schema else { return nil }
        let j = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "json" }?.value ?? ""
        let b: String = (try? m.kern.frage("testoLink", j)) ?? j
        let text = Data(base64Encoded: b, options: .ignoreUnknownCharacters).map { String(decoding: $0, as: UTF8.self) } ?? ""
        return messung(text, m)
    }
    /// Exportierte JSON-Datei, falls testo Smart nicht von selbst zurückspringt
    static func liesDatei(_ url: URL, _ m: Modell) -> TestoMessung {
        let offen = url.startAccessingSecurityScopedResource()
        defer { if offen { url.stopAccessingSecurityScopedResource() } }
        return messung((try? Data(contentsOf: url)).map { String(decoding: $0, as: UTF8.self) } ?? "", m)
    }
    private static func messung(_ text: String, _ m: Modell) -> TestoMessung {
        (try? m.kern.frage("testo", text, m.luftdruck)) ?? TestoMessung(geraet: nil, n: nil, mittelName: nil, fehler: "Die Daten von testo Smart sind nicht lesbar.", werte: nil, weitere: nil, warnungen: nil, zeit: nil)
    }
}

/// Zeigt, was testo geliefert hat, bevor es übernommen wird
struct TestoBlatt: View {
    let messung: TestoMessung
    @Environment(Modell.self) private var modell
    @Environment(Melder.self) private var melder
    @Environment(\.dismiss) private var zu

    private var zeilen: [(id: String, l: String, w: String, v: Double)] {
        modell.felder(modell.m.profil).compactMap { f in messung.werte?[f.id].map { (f.id, f.name, "\(zahl($0, f.d)) \(f.e)", $0) } }
    }
    var body: some View {
        NavigationStack {
            Seite(titel: messung.geraet ?? "testo") {
                if let f = messung.fehler {
                    Text("Keine Messwerte übernommen").font(.titel).foregroundStyle(Farbe.tinte)
                    Text(f)
                    TestoSchritte()
                } else {
                    Karte {
                        if let n = messung.n { HStack { Text("Kältemittel").foregroundStyle(Farbe.leise); Spacer(); Text(n).font(.ziffer(20)).foregroundStyle(Farbe.tinte) }.frame(minHeight: 40); Divider() }
                        ForEach(Array(zeilen.enumerated()), id: \.element.0) { i, z in
                            if i > 0 { Divider() }
                            HStack { Text(z.l).foregroundStyle(Farbe.leise); Spacer(); Text(z.w).font(.ziffer(20)).foregroundStyle(Farbe.tinte) }.frame(minHeight: 40).accessibilityElement(children: .combine)
                        }
                    }
                    ForEach(messung.warnungen ?? [], id: \.self) { Gefahr(text: $0) }
                    Button("Übernehmen") { uebernimm() }.buttonStyle(.haupt).accessibilityIdentifier("testo-uebernehmen")
                    if let w = messung.weitere, !w.isEmpty {
                        Ueberschrift("Außerdem gemessen")
                        Karte { ForEach(w, id: \.self) { x in HStack { Text(x.l).foregroundStyle(Farbe.leise); Spacer(); Text(x.t).foregroundStyle(Farbe.tinte) } } }
                    }
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Schließen") { zu() } } }
        }
    }
    private func uebernimm() {
        if let n = messung.n { modell.waehleMittel(n) }
        for z in zeilen { modell.setze(z.id, z.v) }
        if let t = messung.zeit { modell.m.zeit = Date(timeIntervalSince1970: t / 1000) }
        modell.d.einst.testoKlappt = true
        melder.zeige("\(zeilen.count) Messwerte von testo übernommen")
        zu()
    }
}

struct TestoSchritte: View {
    var body: some View {
        Karte {
            Text("So geht es").font(.headline).foregroundStyle(Farbe.tinte)
            ForEach(Array(["In testo Smart das Programm für Kälteanlagen öffnen und messen.", "Messung speichern, dann exportieren und als Format JSON wählen.", "testo Smart öffnet KälteFuchs von selbst und bringt die Werte mit."].enumerated()), id: \.offset) { i, t in AufzaehlungsPunkt(text: t, zeichen: "\(i + 1).circle.fill") }
        }
    }
}

struct TestoInhalt: View {
    @State private var fehlt = false
    @State private var waehlt = false
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(\.dismiss) private var zu
    var body: some View {
        Text("Drücke, Rohrtemperaturen und Kältemittel kommen direkt aus testo Smart. Das geht mit digitalen Monteurhilfen wie testo 550s, 557s und 570s und mit den Smart Probes.").foregroundStyle(Farbe.leise)
        TestoSchritte()
        Button("testo Smart öffnen") { Testo.oeffne { fehlt = !$0 } }.buttonStyle(.haupt)
        if fehlt { Text("testo Smart ließ sich nicht öffnen. Ist die App installiert?").foregroundStyle(Farbe.warnung) }
        Button("Exportierte Datei öffnen") { waehlt = true }.buttonStyle(.neben).accessibilityIdentifier("testo-datei")
            .fileImporter(isPresented: $waehlt, allowedContentTypes: [.json]) { r in
                guard let u = try? r.get() else { return }
                let t = Testo.liesDatei(u, modell)
                nav.zu(.messen); zu()
                Task { try? await Task.sleep(for: .seconds(0.7)); nav.testo = t }
            }
        Text("Springt testo Smart nicht von selbst zurück, sichere den Export als Datei und öffne sie hier.").font(.footnote).foregroundStyle(Farbe.leise)
    }
}

/// Erklärung vor dem ersten Mal. Danach öffnet der Knopf testo Smart direkt.
struct TestoStart: View {
    @Environment(\.dismiss) private var zu
    var body: some View {
        NavigationStack {
            Seite(titel: "Messwerte von testo") { TestoInhalt() }
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } } }
        }
        .presentationDetents([.medium, .large])
    }
}
