import SwiftUI

// MARK: Kältemittel
struct MittelListe: View {
    @Environment(Modell.self) private var modell
    @State private var filter = "alle"
    @State private var suche = ""
    private var liste: [Mittel] { modell.mittel.filter { (filter == "alle" || (filter == "g" ? $0.gwp < 150 && $0.oz.isEmpty : $0.sk == filter)) && $0.passt(suche) } }
    var body: some View {
        List {
            Section { Auswahl(optionen: [("alle", "Alle"), ("A1", "A1"), ("A2L", "A2L"), ("A3", "A3"), ("g", "GWP unter 150")], gewaehlt: filter) { filter = $0 }.listRowInsets(EdgeInsets()).listRowBackground(Color.clear) }
            gruppe("Häufig", liste.filter { !$0.selten })
            gruppe("Selten und alt", liste.filter(\.selten))
            if liste.isEmpty { Text("Kein passendes Kältemittel in der Datenbank.").foregroundStyle(Farbe.leise) }
        }
        .searchable(text: $suche, placement: .navigationBarDrawer(displayMode: .always), prompt: "Nummer, Name oder Handelsname")
        .autocorrectionDisabled()
        .navigationTitle("Kältemittel")
    }
    @ViewBuilder private func gruppe(_ titel: String, _ l: [Mittel]) -> some View {
        if !l.isEmpty { Section(titel) { ForEach(l) { m in
            NavigationLink(value: Ziel.mittel(m.n)) { HStack { Reihe(titel: m.name.isEmpty ? m.n : "\(m.n), \(m.name)", unter: m.kurzinfo); Spacer(); if let z = m.warnZeichen { Image(systemName: z).foregroundStyle(Farbe.akzent) } } }
        } } }
    }
}

struct MittelAnsicht: View {
    let n: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    var body: some View {
        let m = modell.mittel(n)
        let t: [DruckZeile] = (try? modell.kern.frage("tabelle", n, modell.luftdruck)) ?? []
        Seite(titel: n) {
            Text(m.name.isEmpty ? n : "\(n), \(m.name)").font(.titel).foregroundStyle(Farbe.tinte)
            if let g = m.gefahr, let x = modell.wissen.gefahr[g] { Gefahr(text: x) }
            if !m.oz.isEmpty { Gefahr(text: m.oz) }
            Karte { ErgebnisListe(zeilen: zeilen(m)) }
            if !m.hinweis.isEmpty { Text(m.hinweis).font(.subheadline).foregroundStyle(Farbe.leise) }
            if !m.ersatz.isEmpty { Text(m.ersatz).font(.subheadline).foregroundStyle(Farbe.leise) }
            if m.gleit > 0.4 { Text("Gemisch mit Gleit: Überhitzung mit dem Taupunkt, Unterkühlung mit dem Siedepunkt rechnen. Nur flüssig füllen.").font(.subheadline).foregroundStyle(Farbe.leise) }
            Button("Damit messen") { modell.waehleMittel(n); nav.zu(.messen) }.buttonStyle(.haupt)
            HStack(spacing: 10) {
                Button("Diagramm") { nav.geh(.ph(n)) }.buttonStyle(.neben)
                Button("Prüfpflicht") { modell.d.rechner["fgas", default: [:]]["n"] = .text(n); nav.geh(.rechner("fgas")) }.buttonStyle(.neben)
            }
            Ueberschrift("Drucktabelle")
            Text("Überdruck in bar bei \(zahl(modell.luftdruck * 1000, 0)) mbar Luftdruck.").font(.footnote).foregroundStyle(Farbe.leise)
            Karte {
                let gleit = m.gleit > 0.3
                Grid(alignment: .trailing, horizontalSpacing: 18, verticalSpacing: 8) {
                    GridRow { Text("°C"); Text(gleit ? "Siede" : "bar").gridColumnAlignment(.trailing); if gleit { Text("Tau") } }.font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.leise)
                    Divider()
                    ForEach(t) { z in GridRow { Text(zahl(z.t, 0)).foregroundStyle(Farbe.leise); Text(zahl(gleit ? z.siede : z.tau, 2)); if gleit { Text(zahl(z.tau, 2)) } }.font(.ziffer(17)) }
                }
                .frame(maxWidth: .infinity)
            }
            Text(quelle(m)).font(.footnote).foregroundStyle(Farbe.leise)
        }
    }
    private func zeilen(_ m: Mittel) -> [Zeile] {
        var o = [Zeile(l: "Sicherheitsgruppe", t: m.sk, e: "", haupt: true), Zeile(l: "GWP", t: zahl(m.gwp, m.gwp > 0 && m.gwp < 10 ? 2 : 0), e: "", haupt: true)]
        o.append(Zeile(l: "Zusammensetzung", t: m.zus.map { "\($0.s) \(zahlKnapp($0.a)) %" }.joined(separator: ", "), e: ""))
        if let s = m.siede { o.append(Zeile(l: "Siedepunkt bei 1013 mbar", t: zahl(s), e: "°C")) }
        if m.gleit > 0.3 { o.append(Zeile(l: "Temperaturgleit", t: zahl(m.gleit), e: "K")) }
        if let a = m.Tc, let b = m.pc { o.append(Zeile(l: "Kritischer Punkt", t: "\(zahl(a)) °C, \(zahl(b)) bar", e: "")) }
        if let pg = m.pg { o.append(Zeile(l: "Praktischer Grenzwert", t: zahl(pg * 1000, pg < 0.01 ? 2 : 0), e: "g/m³")) }
        o.append(Zeile(l: "Übliche Öle", t: m.oel, e: ""))
        if m.hfc > 0 { o.append(Zeile(l: "Kontrollpflicht ab (5 t CO₂-Äq.)", t: zahl(5000 / m.hfc, 2), e: "kg")) }
        if m.hfo > 0 { o.append(Zeile(l: "Kontrollpflicht ab (1 kg HFO)", t: zahl(1 / m.hfo, 2), e: "kg")) }
        return o
    }
    private func quelle(_ m: Mittel) -> String {
        var s = "Stoffdaten: CoolProp 8.2. "
        if let b = m.bitzer, let x = m.siede, let y = m.tau { s += "Siede- und Taupunkt bei 1013 mbar weichen höchstens \(zahl(max(0.1, abs(x - b[0]), abs(y - b[1])))) K von der BITZER-Liste A-540 ab. " }
        if let h = m.honeywell { s += "Gegen die Honeywell-Drucktabelle: Siedepunkt bis \(zahl(h[0])) K, Taupunkt bis \(zahl(h[1])) K Unterschied. " }
        s += m.oz.isEmpty ? "GWP nach Verordnung (EU) 2024/573. " : "GWP nach IPCC AR4. "
        return s + "Zusammensetzung und Sicherheitsgruppe nach ASHRAE 34. " + (m.pg == nil ? "Für den praktischen Grenzwert fehlt ein Beleg, deshalb steht hier keiner. " : "Grenzwert: BITZER A-540. ") + "Öle sind die übliche Zuordnung, maßgeblich ist der Verdichterhersteller."
    }
}

// MARK: Schaubild
/// Kältekreislauf mit antippbaren Bauteilen oder Messpunkten. Alle Maße im Raster 400 × 506.
struct Schaubild: View {
    struct Messpunkt: Identifiable { let id, name, text: String; let x, y: CGFloat; let offen: Bool }
    var punkte: [Messpunkt] = []
    let tippe: (String) -> Void
    private struct Teil: Identifiable { let id, name: String; let f: CGRect; let text: CGPoint; let anker: UnitPoint }
    private let teile = [
        Teil(id: "verfluessiger", name: "Verflüssiger", f: CGRect(x: 110, y: 52, width: 180, height: 56), text: CGPoint(x: 200, y: 38), anker: .center),
        Teil(id: "verdampfer", name: "Verdampfer", f: CGRect(x: 110, y: 392, width: 180, height: 56), text: CGPoint(x: 200, y: 464), anker: .center),
        Teil(id: "verdichter", name: "Verdichter", f: CGRect(x: 311, y: 221, width: 58, height: 58), text: CGPoint(x: 302, y: 250), anker: .trailing),
        Teil(id: "sammler", name: "Sammler", f: CGRect(x: 45, y: 116, width: 30, height: 48), text: CGPoint(x: 86, y: 140), anker: .leading),
        Teil(id: "trockner", name: "Filtertrockner", f: CGRect(x: 45, y: 182, width: 30, height: 34), text: CGPoint(x: 86, y: 199), anker: .leading),
        Teil(id: "schauglas", name: "Schauglas", f: CGRect(x: 45, y: 230, width: 30, height: 30), text: CGPoint(x: 86, y: 245), anker: .leading),
        Teil(id: "magnetventil", name: "Magnetventil", f: CGRect(x: 47, y: 277, width: 42, height: 26), text: CGPoint(x: 98, y: 290), anker: .leading),
        Teil(id: "tev", name: "Expansionsventil", f: CGRect(x: 47, y: 337, width: 42, height: 26), text: CGPoint(x: 96, y: 338), anker: .leading)]

    var body: some View {
        GeometryReader { g in
            let k = g.size.width / 400
            ZStack(alignment: .topLeading) {
                Canvas { c, _ in c.scaleBy(x: k, y: k); zeichne(&c) }.accessibilityHidden(true)
                if punkte.isEmpty {
                    ForEach(teile) { t in
                        let breite = t.anker == .center ? t.f.width : 170.0
                        Button { tippe(t.id) } label: { Color.clear.contentShape(.rect) }.buttonStyle(.borderless)
                            .frame(width: breite * k, height: max(44, t.f.height * k))
                            .position(x: (t.anker == .center ? t.f.midX : t.anker == .leading ? 40 + breite / 2 : t.f.maxX - breite / 2) * k, y: t.f.midY * k)
                            .accessibilityLabel(t.name).accessibilityIdentifier("teil-\(t.id)")
                    }
                } else {
                    ForEach(punkte) { p in
                        Button { tippe(p.id) } label: {
                            Text(p.text).font(.custom("B612-Bold", fixedSize: 12.5 * k)).lineLimit(1).minimumScaleFactor(0.6).padding(.horizontal, 4)
                                .frame(width: 92 * k, height: max(34, 34 * k))
                                .foregroundStyle(p.offen ? AnyShapeStyle(Color(uiColor: .systemBackground)) : AnyShapeStyle(Farbe.tinte))
                                .background(p.offen ? Farbe.tinte : Color(uiColor: .systemBackground), in: .rect(cornerRadius: 9))
                                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Farbe.tinte, style: StrokeStyle(lineWidth: 1.6, dash: p.offen ? [] : [4, 3])))
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain).position(x: p.x * k, y: p.y * k)
                        .accessibilityLabel(p.offen ? "\(p.name): \(p.text)" : "\(p.name) messen").accessibilityIdentifier("punkt-\(p.id)")
                    }
                }
            }
        }
        .aspectRatio(400.0 / 506.0, contentMode: .fit)
        .frame(maxWidth: 470)
        .frame(maxWidth: .infinity)
    }

    private func zeichne(_ c: inout GraphicsContext) {
        let rohr = StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round), tinte = GraphicsContext.Shading.color(Farbe.tinte), grund = GraphicsContext.Shading.color(Color(uiColor: .systemBackground))
        func weg(_ p: [(CGFloat, CGFloat)]) -> Path { var w = Path(); w.addLines(p.map { CGPoint(x: $0.0, y: $0.1) }); return w }
        func kasten(_ p: Path) { c.fill(p, with: grund); c.stroke(p, with: tinte, lineWidth: 2.4) }
        c.stroke(weg([(340, 222), (340, 80), (290, 80)]), with: .color(Farbe.druck), style: rohr)
        c.stroke(weg([(110, 80), (60, 80), (60, 338)]), with: .color(Farbe.druck), style: rohr)
        c.stroke(weg([(60, 362), (60, 420), (110, 420)]), with: .color(Farbe.saug), style: rohr)
        c.stroke(weg([(290, 420), (340, 420), (340, 278)]), with: .color(Farbe.saug), style: rohr)
        c.stroke(weg([(88, 350), (306, 350), (306, 414)]), with: .color(.secondary), lineWidth: 1.6)
        c.fill(Path(roundedRect: CGRect(x: 300, y: 410, width: 12, height: 20), cornerRadius: 3), with: tinte)
        for (y, f) in [(CGFloat(80), Farbe.druck), (420, Farbe.saug)] {
            kasten(Path(roundedRect: CGRect(x: 110, y: y - 28, width: 180, height: 56), cornerRadius: 5))
            var z: [(CGFloat, CGFloat)] = [(122, y)]
            for i in 0..<12 { z.append((128.5 + CGFloat(i) * 13, y + (i % 2 == 0 ? -15 : 15))) }
            z.append((278, y))
            c.stroke(weg(z), with: .color(f), style: StrokeStyle(lineWidth: 4, lineJoin: .round))
        }
        kasten(Path(ellipseIn: CGRect(x: 311, y: 221, width: 58, height: 58)))
        c.fill(weg([(325, 263), (340, 227), (355, 263)]), with: tinte)
        kasten(Path(roundedRect: CGRect(x: 45, y: 116, width: 30, height: 48), cornerRadius: 15))
        var fl = Path(); fl.move(to: CGPoint(x: 46.5, y: 142)); fl.addLine(to: CGPoint(x: 73.5, y: 142)); fl.addLine(to: CGPoint(x: 73.5, y: 149)); fl.addArc(center: CGPoint(x: 60, y: 149), radius: 13.5, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false); fl.closeSubpath()
        c.fill(fl, with: .color(Farbe.druck))
        kasten(Path(roundedRect: CGRect(x: 45, y: 182, width: 30, height: 34), cornerRadius: 3)); c.stroke(weg([(47, 214), (73, 184)]), with: tinte, lineWidth: 2.5)
        kasten(Path(ellipseIn: CGRect(x: 45, y: 230, width: 30, height: 30))); c.fill(Path(ellipseIn: CGRect(x: 54, y: 239, width: 12, height: 12)), with: .color(Farbe.gut))
        for y in [CGFloat(277), 337] { var v = weg([(47, y), (73, y), (47, y + 26), (73, y + 26)]); v.closeSubpath(); kasten(v) }
        kasten(Path(CGRect(x: 74, y: 282, width: 15, height: 16)))
        c.stroke(weg([(74, 350), (88, 350)]), with: tinte, lineWidth: 3); c.stroke(weg([(88, 339), (88, 361)]), with: tinte, lineWidth: 3)
        for t in teile where punkte.isEmpty || t.anker == .center { c.draw(Text(t.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(Farbe.tinte), at: t.text, anchor: t.anker) }
    }
}

struct BauteileAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    var body: some View {
        List {
            Section { Schaubild { nav.geh(.bauteil($0)) }.padding(.vertical, 8) } footer: { Text("Rot ist die Druckseite, Blau die Saugseite. Tippe auf ein Bauteil.") }
            Section("Alle Bauteile") { ForEach(modell.wissen.bauteile.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }) { b in NavigationLink(value: Ziel.bauteil(b.id)) { Reihe(titel: b.name, unter: b.ort) } } }
        }
        .navigationTitle("Bauteile")
    }
}

struct BauteilAnsicht: View {
    let id: String
    /// Bauteile mit Spule oder Motor
    private let mitSpule: Set = ["magnetventil", "vierwege", "verdichter"]
    @Environment(Modell.self) private var modell
    var body: some View {
        if let b = modell.wissen.bauteile.first(where: { $0.id == id }) {
            Seite(titel: b.name) {
                Text(b.name).font(.titel).foregroundStyle(Farbe.tinte)
                Text(b.ort).font(.subheadline).foregroundStyle(Farbe.leise)
                Text(b.fkt).lineSpacing(2)
                Karte { Label("Typische Fehler", systemImage: "exclamationmark.triangle").font(.headline).foregroundStyle(Farbe.tinte); ForEach(b.fehler, id: \.self) { AufzaehlungsPunkt(text: $0) } }
                Karte { Label("So prüfst du", systemImage: "checklist.checked").font(.headline).foregroundStyle(Farbe.tinte); ForEach(b.pruefen, id: \.self) { AufzaehlungsPunkt(text: $0) } }
                if mitSpule.contains(b.id) { NavigationLink(value: Ziel.magnet) { Label("Magnetfeld prüfen", systemImage: "dot.radiowaves.left.and.right") }.buttonStyle(.neben) }
                let wort = String(b.name.lowercased().split(separator: " ").first?.prefix(12) ?? "")
                let p = modell.wissen.pfade.filter { p in p.k.values.contains { k in [k.u, k.w, k.p, k.t].compactMap { $0?.lowercased() }.contains { $0.contains(wort) } } }.prefix(3)
                if !p.isEmpty {
                    Ueberschrift("Passende Störungssuche")
                    Karte { ForEach(Array(p.enumerated()), id: \.element.id) { i, x in if i > 0 { Divider() }; NavigationLink(value: Ziel.pfad(x.id)) { HStack { Reihe(titel: x.titel, unter: x.kurz); Spacer(); Image(systemName: "chevron.right").foregroundStyle(Farbe.leise) } }.buttonStyle(.plain) } }
                }
            }
        }
    }
}

// MARK: Erklärt
struct ThemenAnsicht: View {
    @Environment(Modell.self) private var modell
    var body: some View {
        List { ForEach(modell.wissen.themen) { t in NavigationLink(value: Ziel.thema(t.id)) { Reihe(titel: t.titel) } } }.navigationTitle("Einfach erklärt")
    }
}

struct ThemaAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @State private var stufe = 0
    private let sprung = ["logph": ("Diagramm öffnen", Ziel.ph("")), "cop": ("Was bringt 1 K?", .rechner("optimierung")), "vakuum": ("Vakuum auswerten", .rechner("vakuum")), "schaltplan": ("Kennbuchstaben nachschlagen", .kenn), "luft": ("Taupunkt berechnen", .rechner("tau")), "kreislauf": ("Schaubild ansehen", .bauteile), "fuellen": ("Inhalt der Flüssigkeitsleitung", .rechner("fuellung")), "waermepumpe": ("Leistung aus der Spreizung", .rechner("wasser"))]
    var body: some View {
        if let t = modell.wissen.themen.first(where: { $0.id == id }) {
            let s = stufe == 0 ? modell.stufe : stufe
            Seite(titel: "Erklärt") {
                Text(t.titel).font(.titel).foregroundStyle(Farbe.tinte)
                Picker("Stufe", selection: Binding { s } set: { stufe = $0 }) { Text("Azubi").tag(1); Text("Geselle").tag(2); Text("Meister").tag(3) }.pickerStyle(.segmented)
                Text(t.s[s - 1]).font(.title3).lineSpacing(5)
                if let (n, z) = sprung[id] { Button(n) { nav.geh(z) }.buttonStyle(.haupt).padding(.top, 8) }
                Verwandt(text: t.titel, ohne: "thema:\(t.id)")
            }
        }
    }
}

struct FormelnAnsicht: View {
    @Environment(Modell.self) private var modell
    var body: some View {
        List { ForEach(modell.wissen.formeln, id: \.self) { f in NavigationLink(value: Ziel.rechner(f.r)) { VStack(alignment: .leading, spacing: 4) { Text(f.n).font(.headline).foregroundStyle(Farbe.tinte); Text(f.f).font(.body); Text(f.h).font(.subheadline).foregroundStyle(Farbe.leise) }.padding(.vertical, 4) } } }
            .navigationTitle("Formelsammlung")
    }
}

struct KennAnsicht: View {
    @Environment(Modell.self) private var modell
    var body: some View {
        List {
            Section { Text("Prüfe im Schriftfeld des Plans, welche Norm gilt. Ein F2 kann nach alter Norm ein Druckschalter sein, nach neuer ist es eine Sicherung.").font(.subheadline).foregroundStyle(Farbe.leise) }
            ForEach(modell.wissen.kenn, id: \.self) { k in
                HStack(alignment: .firstTextBaseline, spacing: 16) {
                    Text(k.k).font(.ziffer(24, .title3)).foregroundStyle(Farbe.akzent).frame(width: 30, alignment: .leading)
                    VStack(alignment: .leading, spacing: 4) { Text(k.neu); Text("Alt: \(k.alt)").font(.subheadline).foregroundStyle(Farbe.leise) }
                }
                .padding(.vertical, 2).accessibilityElement(children: .combine)
            }
            Section { NavigationLink(value: Ziel.typenschild) { Reihe(titel: "Schaltplan fotografieren", unter: "Bezeichnungen automatisch zuordnen", zeichen: "camera") } } footer: { Text("Neu: DIN EN 81346-2. Alt: DIN 40719-2.") }
        }
        .navigationTitle("Kennbuchstaben")
    }
}

// MARK: Vorschriften und Daten
struct VorschriftenAnsicht: View {
    @Environment(Modell.self) private var modell
    var body: some View {
        List {
            Section { ForEach(modell.wissen.recht) { r in NavigationLink(value: Ziel.recht(r.id)) { Reihe(titel: r.titel, unter: r.stand) } } } footer: { Text("Kurz zusammengefasst, keine Rechtsberatung. Verbindlich ist immer der Originaltext.") }
        }
        .navigationTitle("Vorschriften")
    }
}
struct RechtAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    var body: some View {
        if let r = modell.wissen.recht.first(where: { $0.id == id }) {
            Seite(titel: "Vorschrift") {
                Text(r.titel).font(.titel).foregroundStyle(Farbe.tinte)
                Text("Stand: \(r.stand)").font(.subheadline).foregroundStyle(Farbe.leise)
                Karte { ForEach(r.p, id: \.self) { AufzaehlungsPunkt(text: $0) } }
                if id == "fgas" || id == "verbote" { Button("F-Gase-Check öffnen") { nav.geh(.rechner("fgas")) }.buttonStyle(.haupt) }
                if id == "chemklima" { Button("Verlust berechnen") { nav.geh(.rechner("verlust")) }.buttonStyle(.haupt) }
                if let u = URL(string: r.url) { Link(destination: u) { Label("Originaltext öffnen", systemImage: "safari") }.font(.headline).frame(minHeight: 44) }
            }
        }
    }
}
struct DatenAnsicht: View {
    @Environment(Modell.self) private var modell
    var body: some View {
        let l = modell.mittel.filter { $0.bitzer != nil }
        Seite(titel: "Woher die Daten kommen") {
            Text("Drücke, Temperaturen, Enthalpien und Dichten stammen aus Referenz-Zustandsgleichungen der Bibliothek CoolProp (Version 8.2, MIT-Lizenz). Für Gemische mit R1234yf und R1234ze(E) nutzt sie die Modelle von Bell (NIST, 2022 bis 2025). Die App enthält daraus vorberechnete Tabellen und rechnet ohne Netz.")
            Text(modell.wissen.test)
            Ueberschrift("Abgleich mit BITZER A-540")
            Text("Siede- und Taupunkt bei 1013 mbar in °C, jeweils App und Hersteller.").font(.footnote).foregroundStyle(Farbe.leise)
            Karte {
                Grid(alignment: .trailing, horizontalSpacing: 10, verticalSpacing: 7) {
                    GridRow { Text("").gridColumnAlignment(.leading); Text("Siede"); Text("BITZER"); Text("Tau"); Text("BITZER") }.font(.caption.weight(.semibold)).foregroundStyle(Farbe.leise)
                    ForEach(l) { m in GridRow { Text(m.n); Text(zahl(m.siede)); Text(zahl(m.bitzer?[0])).foregroundStyle(Farbe.leise); Text(zahl(m.tau)); Text(zahl(m.bitzer?[1])).foregroundStyle(Farbe.leise) }.font(.footnote.weight(.medium)).monospacedDigit() }
                }
                .frame(maxWidth: .infinity)
            }
            Text("Alte Gemische wie R401A, R402A, R408A und R409A sind zusätzlich mit der Drucktabelle von Arkema abgeglichen: höchstens 0,3 K Unterschied. Zusammensetzungen nach ASHRAE 34.").font(.subheadline).foregroundStyle(Farbe.leise)
            Text("Bei R454A und R454C liegt der Taupunkt 0,6 bis 1,1 K über der Honeywell-Tabelle, weil ein neueres Gemischmodell verwendet wird. Die Überhitzung fällt dadurch um denselben Betrag kleiner aus.").font(.subheadline).foregroundStyle(Farbe.leise)
            VStack(alignment: .leading, spacing: 6) {
                Link("CoolProp", destination: URL(string: "https://github.com/CoolProp/CoolProp")!)
                Link("Bell 2023, Gemischmodelle", destination: URL(string: "https://doi.org/10.1063/5.0135368")!)
                Link("BITZER A-540", destination: URL(string: "https://bitzer.de/shared_media/html/a-540/en-GB/369747979369749515.html")!)
            }
            .font(.subheadline)
        }
    }
}

/// Was zu einem Befund oder Thema sonst noch in der App steht
struct Verwandt: View {
    let text: String
    var ohne = ""
    @Environment(Modell.self) private var modell
    var body: some View {
        let t = modell.verwandt(text).filter { $0.id != ohne }
        if !t.isEmpty {
            Ueberschrift("Passt dazu")
            Karte { ForEach(Array(t.enumerated()), id: \.element.id) { i, x in if i > 0 { Divider() }; NavigationLink(value: Navigation.ziel(x.ziel, mittel: modell.m.n)) { HStack { Reihe(titel: x.titel, unter: x.typ); Spacer(); Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary) }.contentShape(.rect) }.buttonStyle(.plain) } }
        }
    }
}
