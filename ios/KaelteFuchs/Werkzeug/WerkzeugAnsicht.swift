import SwiftUI

/// Alles, was nicht auf die Startseite gehört: Rechnen, Nachschlagen, Lernen
struct WerkzeugAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    var body: some View {
        @Bindable var modell = modell
        List {
            Section {
                Picker("Bereich", selection: $modell.d.einst.werkzeug) { Text("Rechnen").tag(0); Text("Nachschlagen").tag(1); Text("Lernen").tag(2) }
                    .pickerStyle(.segmented).listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            }
            switch modell.d.einst.werkzeug {
            case 0: rechnen
            case 1: nachschlagen
            default: lernen
            }
        }
        .navigationTitle(["Rechnen", "Nachschlagen", "Lernen"][min(2, max(0, modell.d.einst.werkzeug))])
    }

    private let rechnerZeichen = ["kreis": "arrow.triangle.2.circlepath", "optimierung": "leaf", "luft": "wind", "wasser": "drop", "rohr": "arrow.left.and.right", "fuellung": "scalemass", "drucktest": "gauge.with.dots.needle.67percent", "vakuum": "circle.dotted", "fgas": "checkmark.shield", "verlust": "arrow.down.right", "raum": "square.dashed", "fuehler": "thermometer.variable", "geber": "waveform", "motor": "bolt", "wicklung": "point.3.connected.trianglepath.dotted", "kondensator": "equal", "kanal": "rectangle.portrait.and.arrow.right", "tau": "humidity"]

    @ViewBuilder private var rechnen: some View {
        if !modell.d.proben.isEmpty {
            Section("Läuft gerade") { ForEach(modell.d.proben) { p in NavigationLink(value: Ziel.probe(p.id)) { ProbeZeile(p: p) } } }
        }
        let fav = modell.d.einst.favoriten.compactMap { f in modell.rechner.first { $0.id == f } }
        if !fav.isEmpty { Section("Favoriten") { ForEach(fav) { zeile($0) } } }
        Section {
            NavigationLink(value: Ziel.ph(modell.m.n)) { Reihe(titel: "log-p-h-Diagramm", unter: "Zustände ablesen, Kreislauf ansehen", zeichen: "chart.xyaxis.line") }.accessibilityIdentifier("ph")
            NavigationLink(value: Ziel.magnet) { Reihe(titel: "Magnetfeldtester", unter: "Spulen von Magnetventilen und Motoren prüfen", zeichen: "dot.radiowaves.left.and.right") }.accessibilityIdentifier("magnet")
            NavigationLink(value: Ziel.einheiten) { Reihe(titel: "Einheiten umrechnen", unter: "Druck, Leistung, Volumenstrom, Leckrate", zeichen: "arrow.left.arrow.right") }.accessibilityIdentifier("einheiten")
        }
        ForEach(gruppen, id: \.self) { g in Section(g) { ForEach(modell.rechner.filter { $0.gruppe == g && !modell.d.einst.favoriten.contains($0.id) }) { zeile($0) } } }
    }
    private var gruppen: [String] {
        var o: [String] = []
        for r in modell.rechner where !o.contains(r.gruppe) && !modell.d.einst.favoriten.contains(r.id) { o.append(r.gruppe) }
        return o
    }
    private func zeile(_ r: RechnerDef) -> some View { NavigationLink(value: Ziel.rechner(r.id)) { Reihe(titel: r.name, unter: r.kurz, zeichen: rechnerZeichen[r.id] ?? "function") }.accessibilityIdentifier("rechner-\(r.id)") }

    @ViewBuilder private var nachschlagen: some View {
        Section {
            NavigationLink(value: Ziel.mittelliste) { Reihe(titel: "Kältemittel", unter: "\(modell.mittel.count) Stoffe mit Drucktabelle, GWP und Prüfpflicht", zeichen: "testtube.2") }.accessibilityIdentifier("mittelliste")
            NavigationLink(value: Ziel.bauteile) { Reihe(titel: "Bauteile", unter: "Schaubild antippen: Funktion, Fehler, Prüfung", zeichen: "puzzlepiece.extension") }.accessibilityIdentifier("bauteile")
            NavigationLink(value: Ziel.themen) { Reihe(titel: "Einfach erklärt", unter: "\(modell.wissen.themen.count) Themen für Azubi, Geselle und Meister", zeichen: "text.book.closed") }.accessibilityIdentifier("themen")
        }
        Section {
            NavigationLink(value: Ziel.kenn) { Reihe(titel: "Kennbuchstaben im Schaltplan", unter: "K1, Q1, F1, B1 nach neuer und alter Norm", zeichen: "bolt.horizontal") }
            NavigationLink(value: Ziel.formeln) { Reihe(titel: "Formelsammlung", unter: "Mit Sprung in den passenden Rechner", zeichen: "x.squareroot") }
            NavigationLink(value: Ziel.vorschriften) { Reihe(titel: "Vorschriften", unter: "F-Gase, ChemKlimaschutzV 2026, Sachkunde", zeichen: "building.columns") }.accessibilityIdentifier("vorschriften")
            NavigationLink(value: Ziel.daten) { Reihe(titel: "Woher die Daten kommen", unter: "Quellen, Genauigkeit, Herstellerabgleich", zeichen: "checkmark.seal") }
        }
    }

    @ViewBuilder private var lernen: some View {
        let l = modell.d.lernen
        Section {
            NavigationLink(value: Ziel.quizwahl) { Reihe(titel: "Prüfungsfragen", unter: l.fragenN == 0 ? "\(modell.wissen.quiz.count) Fragen in drei Stufen" : "\(l.fragenOk) von \(l.fragenN) richtig beantwortet", zeichen: "checkmark.circle") }.accessibilityIdentifier("quizwahl")
            NavigationLink(value: Ziel.trainer) { Reihe(titel: "Rechentrainer", unter: l.rechnenN == 0 ? "Aufgaben mit Lösungsweg, immer neue Zahlen" : "\(l.rechnenOk) von \(l.rechnenN) richtig gerechnet", zeichen: "number") }.accessibilityIdentifier("trainer")
            NavigationLink(value: Ziel.simulator) { Reihe(titel: "Störungssimulator", unter: l.faelleN == 0 ? "Messen, eingrenzen, festlegen" : "\(l.faelleOk) von \(l.faelleN) Fällen gelöst", zeichen: "play.circle") }.accessibilityIdentifier("simulator")
        }
        Section {
            NavigationLink(value: Ziel.themen) { Reihe(titel: "Einfach erklärt", unter: "\(modell.wissen.themen.count) Themen in drei Stufen", zeichen: "text.book.closed") }
            NavigationLink(value: Ziel.bauteile) { Reihe(titel: "Der Kältekreislauf", unter: "Schaubild zum Antippen", zeichen: "arrow.triangle.2.circlepath") }
        }
    }
}

struct RechnerAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Melder.self) private var melder
    @Environment(Navigation.self) private var nav
    @State private var folge: ZifferFolge?
    @State private var mittel: String?
    @State private var probe = false

    private var werte: [String: JSONWert] { modell.d.rechner[id] ?? [:] }

    var body: some View {
        if let r = modell.rechner.first(where: { $0.id == id }) {
            let sichtbar: [String] = (try? modell.kern.frage("sichtbar", id, werte)) ?? r.felder.map(\.id)
            let e: RechnerErgebnis = (try? modell.kern.frage("rechne", id, werte)) ?? RechnerErgebnis(fehler: "Mit diesen Werten ist kein Ergebnis möglich.", zeilen: [], hinweis: nil)
            Seite(titel: r.name) {
                Karte { if let f = e.fehler { Label(f, systemImage: "exclamationmark.circle").foregroundStyle(Farbe.warnung) } else { ErgebnisListe(zeilen: e.zeilen) } }.accessibilityIdentifier("ergebnis")
                Ueberschrift("Eingaben")
                Karte {
                    let f = r.felder.filter { sichtbar.contains($0.id) }
                    ForEach(Array(f.enumerated()), id: \.element.id) { i, x in
                        if i > 0 { Divider() }
                        feld(x, f)
                    }
                }
                if let h = e.hinweis, !h.isEmpty { Text(h).font(.subheadline).foregroundStyle(Farbe.leise) }
                if ["fgas", "raum", "fuellung"].contains(id), let g = modell.mittel(textWert("n", r)).gefahr, let t = modell.wissen.gefahr[g] { Gefahr(text: t) }
                if id == "drucktest" || id == "vakuum" { Button { probe = true } label: { Label("Haltezeit mit Erinnerung starten", systemImage: "timer") }.buttonStyle(.haupt).accessibilityIdentifier("probe-start") }
                HStack(spacing: 10) {
                    Button { nav.geh(.notiz(notiere(r, e, sichtbar))) } label: { Label("Notieren", systemImage: "note.text.badge.plus") }.buttonStyle(.neben).disabled(e.fehler != nil)
                    Button { modell.d.rechner[id] = nil } label: { Label("Zurücksetzen", systemImage: "arrow.counterclockwise") }.buttonStyle(.neben)
                }
                Text("Formel: \(r.formel)" + (r.quelle.isEmpty ? "" : "\nQuelle: \(r.quelle)")).font(.footnote).foregroundStyle(Farbe.leise)
            }
            .toolbar { ToolbarItem(placement: .topBarTrailing) { favorit } }
            .ziffern($folge)
            .sheet(item: Binding { mittel.map(MittelFeld.init) } set: { mittel = $0?.id }) { f in MittelWahl(gewaehlt: textWert(f.id, r)) { setze(f.id, .text($0)) } }
            .sheet(isPresented: $probe) { ProbeStart(art: id == "vakuum" ? "vakuum" : "druck") }
        }
    }
    private struct MittelFeld: Identifiable { let id: String }

    private var favorit: some View {
        let ist = modell.d.einst.favoriten.contains(id)
        return Button(ist ? "Favorit entfernen" : "Als Favorit", systemImage: ist ? "star.fill" : "star") { if ist { modell.d.einst.favoriten.removeAll { $0 == id } } else { modell.d.einst.favoriten.insert(id, at: 0) } }
    }
    private func setze(_ f: String, _ v: JSONWert) { modell.d.rechner[id, default: [:]][f] = v }
    private func zahlWert(_ f: RechnerDef.Feld) -> Double? { if case .zahl(let v)? = werte[f.id] { return v }; if case .nichts? = werte[f.id] { return nil }; return f.zahl }
    private func textWert(_ f: String, _ r: RechnerDef) -> String { if case .text(let v)? = werte[f] { return v }; return r.felder.first { $0.id == f }?.wahl ?? "" }

    @ViewBuilder private func feld(_ x: RechnerDef.Feld, _ alle: [RechnerDef.Feld]) -> some View {
        switch x.typ {
        case "zahl":
            Button {
                let z = alle.filter { $0.typ == "zahl" }
                folge = ZifferFolge(felder: z.map { f in ZifferFeld(id: f.id, titel: f.l, einheit: f.e, hinweis: f.leer ? "Kann leer bleiben" : "", wert: zahlWert(f), druck: f.e.hasPrefix("bar")) { v in if let v { setze(f.id, .zahl(v)) } else if f.leer { setze(f.id, .nichts) } } }, start: z.firstIndex { $0.id == x.id } ?? 0)
            } label: {
                HStack {
                    Text(x.l).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading)
                    Spacer()
                    if let v = zahlWert(x) { Text("\(Text(zahlKnapp(v)).font(.ziffer(19)))\(Text(" " + x.e).font(.subheadline))").foregroundStyle(Farbe.akzent) } else { Text(x.leer ? "optional" : "eintragen").font(.subheadline).foregroundStyle(Farbe.leise) }
                }
                .frame(minHeight: 44).contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityIdentifier("feld-\(x.id)")
        case "mittel":
            Button { mittel = x.id } label: { HStack { Text(x.l).foregroundStyle(Farbe.tinte); Spacer(); Text(textWert(x.id, modell.rechner.first { $0.id == id }!)).font(.ziffer(19)).foregroundStyle(Farbe.akzent) }.frame(minHeight: 44).contentShape(.rect) }.buttonStyle(.plain)
        default:
            let w = Binding<String> { textWert(x.id, modell.rechner.first { $0.id == id }!) } set: { setze(x.id, .text($0)) }
            if x.optionen.count <= 3 {
                VStack(alignment: .leading, spacing: 8) { Text(x.l); Auswahl(optionen: x.optionen.map { ($0.w, $0.t) }, gewaehlt: w.wrappedValue) { w.wrappedValue = $0 } }.padding(.vertical, 4)
            } else {
                HStack { Text(x.l); Spacer(); Picker(x.l, selection: w) { ForEach(x.optionen, id: \.w) { Text($0.t).tag($0.w) } }.labelsHidden() }.frame(minHeight: 44)
            }
        }
    }
    private func notiere(_ r: RechnerDef, _ e: RechnerErgebnis, _ sichtbar: [String]) -> String {
        let ein = r.felder.filter { sichtbar.contains($0.id) }.compactMap { f -> String? in
            switch f.typ {
            case "zahl": return zahlWert(f).map { "\(f.l): \(zahlKnapp($0)) \(f.e)" }
            case "mittel": return "\(f.l): \(textWert(f.id, r))"
            default: return "\(f.l): \(f.optionen.first { $0.w == textWert(f.id, r) }?.t ?? "")"
            }
        }
        let n = Notiz(titel: r.name, text: ein.joined(separator: "\n") + "\n\n" + e.zeilen.map { "\($0.l): \($0.t) \($0.e)".trimmingCharacters(in: .whitespaces) }.joined(separator: "\n"))
        modell.d.notizen.insert(n, at: 0)
        melder.zeige("Als Notiz unter „Anlagen“ gespeichert")
        return n.id
    }
}

struct EinheitenAnsicht: View {
    @Environment(Modell.self) private var modell
    @State private var gruppe = "Druck"
    @State private var einheit = "bar"
    @State private var wert = 1.0
    @State private var folge: ZifferFolge?
    var body: some View {
        let g: [EinheitenGruppe] = (try? modell.kern.frage("einheiten")) ?? []
        let r: [Umrechnung] = (try? modell.kern.frage("umrechnen", gruppe, wert, einheit)) ?? []
        Seite(titel: "Einheiten umrechnen") {
            Auswahl(optionen: g.map { ($0.g, $0.g) }, gewaehlt: gruppe) { x in gruppe = x; einheit = g.first { $0.g == x }?.e.first ?? "" }
            Button { folge = ZifferFolge(felder: [ZifferFeld(id: "u", titel: gruppe, einheit: einheit, wert: wert) { wert = $0 ?? 0 }]) } label: {
                HStack(alignment: .firstTextBaseline) { Text(zahlKnapp(wert)).font(.ziffer(40, .largeTitle)).lineLimit(1).minimumScaleFactor(0.4); Text(einheit).font(.title3).foregroundStyle(Farbe.leise); Spacer(); Image(systemName: "pencil").foregroundStyle(Farbe.akzent) }.foregroundStyle(Farbe.tinte).frame(minHeight: 60).contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityIdentifier("einheit-wert")
            Karte {
                ForEach(Array(r.filter { $0.e != einheit }.enumerated()), id: \.element.id) { i, x in
                    if i > 0 { Divider() }
                    Button { wert = x.v; einheit = x.e } label: { HStack { Text(x.e).foregroundStyle(Farbe.tinte); Spacer(); Text(x.t).font(.ziffer(19)).foregroundStyle(Farbe.tinte) }.frame(minHeight: 42).contentShape(.rect) }.buttonStyle(.plain)
                }
            }
            Text(gruppe == "Druck" ? "Tippe auf ein Ergebnis, um von dort weiterzurechnen. Überdruck und Absolutdruck unterscheiden sich zusätzlich um den Luftdruck, etwa 1,013 bar." : "Tippe auf ein Ergebnis, um von dort weiterzurechnen.").font(.footnote).foregroundStyle(Farbe.leise)
        }
        .ziffern($folge)
    }
}
