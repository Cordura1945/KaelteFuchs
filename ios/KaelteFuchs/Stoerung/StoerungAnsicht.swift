import SwiftUI

struct StoerungAnsicht: View {
    @Environment(Modell.self) private var modell
    private let zeichen = ["hd": "arrow.up.to.line", "nd": "arrow.down.to.line", "start": "power", "eis": "snowflake", "leistung": "thermometer.medium", "takt": "repeat", "regler": "slider.horizontal.3", "schutz": "bolt.trianglebadge.exclamationmark", "heissgas": "flame", "wpeis": "fan", "wasser": "drop", "laut": "speaker.wave.2"]
    var body: some View {
        List {
            Section {
                NavigationLink(value: Ziel.auswertung) { Reihe(titel: "Mit Messwerten eingrenzen", unter: "Sagt dir nach jedem Wert, was du als Nächstes misst", zeichen: "gauge.with.dots.needle.33percent") }.accessibilityIdentifier("eingrenzen")
                NavigationLink(value: Ziel.codes("")) { Reihe(titel: "Fehlercode nachschlagen", unter: "Aus Originalunterlagen und deine eigenen", zeichen: "number.square") }.accessibilityIdentifier("codes")
            }
            Section("Was fällt auf?") {
                ForEach(modell.wissen.pfade) { p in NavigationLink(value: Ziel.pfad(p.id)) { Reihe(titel: p.titel, unter: p.kurz, zeichen: zeichen[p.id]) }.accessibilityIdentifier("pfad-\(p.id)") }
            }
            Section { NavigationLink(value: Ziel.stillstand) { Reihe(titel: "Fremdgastest", unter: "Ist Luft oder Stickstoff im Kreislauf?", zeichen: "aqi.medium") } }
            Section { NavigationLink(value: Ziel.notfall("")) { Reihe(titel: "Notfall und Erste Hilfe", unter: "Stromunfall, Kältemittelaustritt, Brand", zeichen: "cross.case.fill") }.accessibilityIdentifier("notfall") }
        }
        .navigationTitle("Was ist los?")
    }
}

/// Notruf mit einem Tipp. Farbe und Größe sind Absicht: Im Ernstfall liest niemand mehr.
struct Notruf: View {
    var body: some View {
        if let u = URL(string: "tel:112") {
            Link(destination: u) { Label("112 anrufen", systemImage: "phone.fill").font(.title2.weight(.bold)).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 64).background(Farbe.druck, in: .rect(cornerRadius: 16)) }
                .accessibilityIdentifier("notruf")
        }
    }
}

/// Erst Menschen, dann die Anlage
struct NotfallAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    var body: some View {
        Seite(titel: "Notfall") {
            Notruf()
            if let n = modell.wissen.notfall.first(where: { $0.id == id }) {
                Text(n.titel).font(.titel).foregroundStyle(Farbe.tinte)
                Karte { ForEach(Array(n.p.enumerated()), id: \.offset) { i, t in AufzaehlungsPunkt(text: t, zeichen: "\(i + 1).circle.fill") } }
            } else {
                Text("Was ist passiert?").font(.titel).foregroundStyle(Farbe.tinte)
                Karte {
                    ForEach(Array(modell.wissen.notfall.enumerated()), id: \.element.id) { i, n in
                        if i > 0 { Divider() }
                        NavigationLink(value: Ziel.notfall(n.id)) { HStack { Reihe(titel: n.titel, unter: n.kurz); Spacer(); Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Farbe.leise) }.frame(minHeight: 52).contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("notfall-\(n.id)")
                    }
                }
            }
            Text(modell.wissen.notfalltext).font(.footnote).foregroundStyle(Farbe.leise)
        }
    }
}

/// Geführte Störungssuche: eine Frage pro Bildschirm, große Antworten
struct PfadAnsicht: View {
    let id: String
    @State private var weg: [String]
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @State private var anlagenWahl = false
    init(id: String, start: String = "a") { self.id = id; _weg = State(initialValue: [start]) }

    var body: some View {
        if let p = modell.wissen.pfade.first(where: { $0.id == id }), let k = p.k[weg.last ?? "a"] {
            let spur = zip(weg, weg.dropFirst()).compactMap { von, nach in p.k[von]?.o.first { $0.z == nach }?.t }
            Seite(titel: p.titel) {
                if weg.count == 1 { ForEach(p.g, id: \.self) { if let t = modell.wissen.gefahr[$0] { Gefahr(text: t) } } }
                if !spur.isEmpty { Text("Bisher: " + spur.joined(separator: ", ")).font(.subheadline).foregroundStyle(Farbe.leise) }
                if let u = k.u { ergebnis(p, k, u, spur) } else { frage(k) }
                if weg.count > 1 { Button { withAnimation { _ = weg.removeLast() } } label: { Label("Schritt zurück", systemImage: "arrow.uturn.backward") }.buttonStyle(.neben).padding(.top, 4) }
            }
            .id(weg.count)
            .sheet(isPresented: $anlagenWahl) {
                AnlagenWahl { a in
                    modell.lege(Eintrag(anlage: a, art: "notiz", datum: modell.heute, text: "\(p.titel): Verdacht auf \(k.u ?? "").\nWeg: \(spur.joined(separator: ", "))"))
                    melder.zeige("Notiert")
                }
            }
        } else { ContentUnavailableView("Diesen Eintrag gibt es nicht", systemImage: "questionmark.circle") }
    }

    @ViewBuilder private func frage(_ k: Wissen.Knoten) -> some View {
        Text(k.f ?? "").font(.titel).foregroundStyle(Farbe.tinte)
        if let h = k.h { Text(h).foregroundStyle(Farbe.leise) }
        ForEach(k.o, id: \.self) { a in
            Button { waehle(a.z) } label: {
                HStack { Text(a.t).font(.headline).multilineTextAlignment(.leading); Spacer(); Image(systemName: a.z.hasPrefix("@") ? "arrow.triangle.branch" : "chevron.right").foregroundStyle(Farbe.leise) }
                    .foregroundStyle(Farbe.tinte).padding(.horizontal, 18).padding(.vertical, 12).frame(maxWidth: .infinity, minHeight: 64)
                    .background(Farbe.karte, in: .rect(cornerRadius: 16)).contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityIdentifier("antwort-\(a.z)")
        }
    }
    @ViewBuilder private func ergebnis(_ p: Wissen.Pfad, _ k: Wissen.Knoten, _ u: String, _ spur: [String]) -> some View {
        Text(u).font(.titel).foregroundStyle(Farbe.tinte)
        Text(k.w ?? "")
        if let g = k.g, let t = modell.wissen.gefahr[g] { Gefahr(text: t) }
        Karte { Label("So bestätigst du es", systemImage: "checklist.checked").font(.headline).foregroundStyle(Farbe.tinte); Text(k.p ?? "") }
        Karte { Label("Das ist zu tun", systemImage: "wrench.adjustable").font(.headline).foregroundStyle(Farbe.tinte); Text(k.t ?? "") }
        Button("An einer Anlage notieren") { anlagenWahl = true }.buttonStyle(.haupt)
        Verwandt(text: u)
    }
    private func waehle(_ z: String) {
        if z.hasPrefix("@") { nav.geh(.pfad(String(z.dropFirst()))) } else if z == "#messen" { nav.geh(.auswertung) } else { withAnimation(.snappy) { weg.append(z) } }
    }
}

// MARK: Fehlercodes
struct CodesAnsicht: View {
    @State private var offen: Set<String>
    @State private var suche = ""
    @State private var neu = false
    @Environment(Navigation.self) private var nav
    @Environment(Modell.self) private var modell
    private let parameter = "Parameter: "
    init(offen: String) { _offen = State(initialValue: offen.isEmpty ? [] : [offen]) }

    var body: some View {
        List {
            if suche.isEmpty {
                Section { Text("Ein Code gilt nur für die genannte Baureihe. Steht ein anderer Markenname auf dem Regler, such auf dem Typenschild nach der Baureihe. Codes, die hier fehlen, trägst du selbst ein. Tipp auf einen Code, dann siehst du, was als Nächstes zu prüfen ist.").font(.subheadline).foregroundStyle(Farbe.leise) }
                eigene(modell.d.codes)
                Section("Aus Originalunterlagen") { ForEach(modell.wissen.codes) { h in
                    DisclosureGroup(isExpanded: Binding { offen.contains(h.id) } set: { if $0 { offen.insert(h.id) } else { offen.remove(h.id) } }) {
                        ForEach(h.c.filter { !$0.t.hasPrefix(parameter) }, id: \.self) { zeile($0) }
                        let p = h.c.filter { $0.t.hasPrefix(parameter) }
                        if !p.isEmpty { Text("Parameter").font(.headline).foregroundStyle(Farbe.tinte).accessibilityAddTraits(.isHeader); ForEach(p, id: \.self) { zeile($0, kurz: true) } }
                        if let u = URL(string: h.url) { Link(destination: u) { Label("Quelle: \(h.quelle)", systemImage: "doc.text").font(.footnote) } }
                    } label: { Reihe(titel: h.hersteller, unter: h.modell) }
                } }
            } else {
                let q = suche.lowercased().replacingOccurrences(of: " ", with: "")
                let worte = suche.lowercased().split(separator: " ").map(String.init)
                let t = modell.wissen.codes.flatMap { h in h.c.filter { c in worte.allSatisfy { w in c.s.contains { $0.hasPrefix(w) } || "\(h.hersteller) \(h.modell)".lowercased().contains(w) || (w.count > 3 && c.t.lowercased().contains(w)) } }.map { (h, $0) } }
                eigene(modell.d.codes.filter { ($0.code + $0.hersteller + $0.modell).lowercased().replacingOccurrences(of: " ", with: "").contains(q) })
                Section("Aus Originalunterlagen") {
                    ForEach(Array(t.enumerated()), id: \.offset) { _, x in VStack(alignment: .leading, spacing: 4) { zeile(x.1); Text("\(x.0.hersteller) \(x.0.modell)").font(.footnote).foregroundStyle(Farbe.leise) } }
                    if t.isEmpty { Text("Kein Treffer in den hinterlegten Unterlagen. Rate nicht nach ähnlichen Geräten, der gleiche Code kann dort etwas anderes heißen.").font(.subheadline).foregroundStyle(Farbe.leise) }
                }
            }
            Section("Nicht dabei?") {
                Button { neu = true } label: { Label("Code selbst eintragen", systemImage: "plus") }.accessibilityIdentifier("code-neu")
                if let u = webSuche { Link(destination: u) { Label("Im Web nach dem Handbuch suchen", systemImage: "safari") } }
            }
        }
        .searchable(text: $suche, placement: .navigationBarDrawer(displayMode: .always), prompt: "Code oder Hersteller")
        .navigationTitle("Fehlercodes").navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $neu) { CodeFormular(vorlage: EigenerCode(code: suche.count <= 5 ? suche.uppercased() : "")) }
    }
    private var webSuche: URL? {
        var c = URLComponents(string: "https://duckduckgo.com/")
        c?.queryItems = [URLQueryItem(name: "q", value: "\(suche) Fehlercode Installationshandbuch Original pdf".trimmingCharacters(in: .whitespaces))]
        return c?.url
    }
    /// Ein Tipp auf den Code zeigt, was als Nächstes zu prüfen ist
    @ViewBuilder private func zeile(_ c: Wissen.Code, kurz: Bool = false) -> some View {
        let inhalt = HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(c.c).font(.ziffer(18)).foregroundStyle(Farbe.akzent).frame(minWidth: 64, alignment: .leading)
            Text(kurz ? c.t.replacingOccurrences(of: parameter, with: "") : c.t).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
        }
        if let f = c.f {
            Button { nav.fragFuchs(f) } label: { HStack { inhalt; Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Farbe.leise).accessibilityHidden(true) }.frame(minHeight: 44).contentShape(.rect) }.buttonStyle(.plain).accessibilityHint("Zeigt den nächsten Schritt").accessibilityIdentifier("code-\(c.c)")
        } else { inhalt.frame(minHeight: 44).accessibilityElement(children: .combine) }
    }
    @ViewBuilder private func eigene(_ l: [EigenerCode]) -> some View {
        if !l.isEmpty { Section("Deine Codes") { ForEach(l) { c in NavigationLink(value: Ziel.eigenerCode(c.id)) { Reihe(titel: "\(c.code), \(c.hersteller) \(c.modell)", unter: c.text) } } } }
    }
}

struct EigenerCodeAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zurueck
    @State private var bearbeiten = false
    var body: some View {
        if let c = modell.d.codes.first(where: { $0.id == id }) {
            Seite(titel: "Dein Code") {
                Text(c.code).font(.ziffer(40, .largeTitle)).foregroundStyle(Farbe.tinte)
                Text("\(c.hersteller) \(c.modell)").font(.headline).foregroundStyle(Farbe.leise)
                Karte { Text(c.text) }
                if !c.quelle.isEmpty { Text("Quelle: \(c.quelle)").font(.subheadline).foregroundStyle(Farbe.leise) }
                Button("Bearbeiten") { bearbeiten = true }.buttonStyle(.neben)
                Button("Löschen", role: .destructive) { modell.d.codes.removeAll { $0.id == id }; zurueck() }.frame(maxWidth: .infinity, minHeight: 44)
            }
            .sheet(isPresented: $bearbeiten) { CodeFormular(vorlage: c) }
        }
    }
}

struct CodeFormular: View {
    @State var vorlage: EigenerCode
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zu
    var body: some View {
        NavigationStack {
            Form {
                TextField("Hersteller", text: $vorlage.hersteller)
                TextField("Modell oder Regler", text: $vorlage.modell)
                TextField("Fehlercode", text: $vorlage.code).textInputAutocapitalization(.characters).autocorrectionDisabled().accessibilityIdentifier("code-feld")
                Section { TextField("Bedeutung laut Handbuch", text: $vorlage.text, axis: .vertical).lineLimit(3...8) }
                Section { TextField("Quelle, etwa Handbuch Seite 42", text: $vorlage.quelle) } footer: { Text("Mit Quelle weißt du auch in einem Jahr noch, wie verlässlich der Eintrag ist.") }
            }
            .navigationTitle("Fehlercode").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        if let i = modell.d.codes.firstIndex(where: { $0.id == vorlage.id }) { modell.d.codes[i] = vorlage } else { modell.d.codes.append(vorlage) }
                        zu()
                    }
                    .disabled(vorlage.code.trimmingCharacters(in: .whitespaces).isEmpty || vorlage.text.trimmingCharacters(in: .whitespaces).isEmpty || vorlage.hersteller.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
