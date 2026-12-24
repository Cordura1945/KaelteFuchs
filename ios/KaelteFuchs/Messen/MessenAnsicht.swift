import SwiftUI

/// Startseite: die digitale Monteurhilfe. Mehr steht hier absichtlich nicht.
struct MessenAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @State private var folge: ZifferFolge?
    @State private var mittelWahl = false
    @State private var diktat = false
    @State private var testoStart = false
    @State private var testoDa = false
    @State private var erklaert: ErklaerThema?

    var body: some View {
        @Bindable var nav = nav
        let info = modell.instrument()
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                haelfte(.saug, info?.nd)
                haelfte(.druck, info?.hd)
            }
            .overlay { Rectangle().fill(Farbe.nacht).frame(width: 3) }
            fuss
        }
        .background(Farbe.nacht.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { mittelKnopf }
            ToolbarItemGroup(placement: .topBarTrailing) {
                if !modell.m.leer { Button("Neu messen", systemImage: "arrow.counterclockwise") { withAnimation { modell.neueMessung() } }.accessibilityIdentifier("neu") }
                Button("Einstellungen", systemImage: "gearshape") { nav.geh(.einstellungen) }.accessibilityIdentifier("einstellungen")
            }
        }
        .toolbarColorScheme(nav.pfade[.messen, default: []].isEmpty ? .dark : nil, for: .navigationBar, .tabBar)
        .toolbarBackground(Farbe.nacht, for: .navigationBar)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        .ziffern($folge)
        .sheet(isPresented: $mittelWahl) { MittelWahl(gewaehlt: modell.m.n, mitAnlagenart: true) { modell.waehleMittel($0) } }
        .sheet(isPresented: $diktat) { DiktatMesswerte() }
        .sheet(isPresented: $testoStart) { TestoStart() }
        .sheet(item: $nav.testo) { TestoBlatt(messung: $0) }
        .onChange(of: nav.testo?.id) { _, x in if x != nil { testoStart = false; diktat = false } }
        .onAppear { testoDa = Testo.vorhanden }
        .sheet(item: $erklaert) { ErklaerBlatt(thema: $0) }
    }

    private var mittelKnopf: some View {
        let x = modell.mittel(modell.m.n)
        return Button { mittelWahl = true } label: {
            HStack(spacing: 9) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 6) {
                        Text(x.n).font(.ziffer(18, .headline))
                        if let z = x.warnZeichen { Image(systemName: z).foregroundStyle(Farbe.gefahr).font(.footnote) }
                    }
                    // Nach der Anlagenart richtet sich, was „hoch“ und „niedrig“ heißt
                    Text(modell.profil(modell.m.profil).kurz).font(.caption2)
                }
                Image(systemName: "chevron.down").font(.footnote.weight(.bold))
            }
            .fixedSize()
        }
        .accessibilityLabel("Kältemittel \(x.n), Sicherheitsgruppe \(x.sk), \(modell.profil(modell.m.profil).kurz). Ändern")
        .accessibilityIdentifier("mittel")
    }

    private func haelfte(_ seite: ManometerHaelfte.Seite, _ info: Instrument.Seite?) -> some View {
        let saug = seite == .saug
        return ManometerHaelfte(
            seite: seite, mittel: modell.mittel(modell.m.n), druck: saug ? modell.m.p0u : modell.m.pcu, luftdruck: modell.luftdruck,
            info: info, temperatur: saug ? modell.m.tS : modell.m.tF, azubi: modell.stufe == 1,
            tippeDruck: { oeffne(saug ? "p0u" : "pcu") }, tippeTemperatur: { oeffne(saug ? "tS" : "tF") },
            tippeErgebnis: { erklaert = saug ? .ueberhitzung : .unterkuehlung },
            ziehe: { modell.setze(saug ? "p0u" : "pcu", $0) })
    }

    private var fuss: some View {
        HStack(spacing: 12) {
            Button { diktat = true } label: { Image(systemName: "mic.fill").font(.title2).foregroundStyle(.white).frame(width: 56, height: 56).background(.white.opacity(0.14), in: .circle) }
                .accessibilityLabel("Messwerte diktieren").accessibilityIdentifier("diktat")
            // Nur wer testo Smart installiert hat, sieht diesen Knopf
            if testoDa {
                Button { if modell.d.einst.testoKlappt { Testo.oeffne { if !$0 { testoStart = true } } } else { testoStart = true } } label: { Image(systemName: "antenna.radiowaves.left.and.right").font(.title2).foregroundStyle(.white).frame(width: 56, height: 56).background(.white.opacity(0.14), in: .circle) }
                    .accessibilityLabel("Messwerte von testo übernehmen").accessibilityIdentifier("testo")
            }
            Button { nav.geh(.auswertung) } label: { Label { Text("Auswerten") } icon: { Image("Fuchs").renderingMode(.template).resizable().scaledToFit().frame(width: 28, height: 28) } }
                .buttonStyle(.haupt).accessibilityIdentifier("auswerten")
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }

    /// Felder in der Reihenfolge, in der man misst
    private func oeffne(_ id: String) {
        let reihenfolge = ["p0u", "pcu", "tS", "tF"]
        let felder = modell.felder(modell.m.profil)
        let liste = reihenfolge.compactMap { r in felder.first { $0.id == r } }.map { modell.zifferFeld($0) }
        folge = ZifferFolge(felder: liste, start: reihenfolge.firstIndex(of: id) ?? 0)
    }
}

extension Modell {
    func zifferFeld(_ f: MessFeld) -> ZifferFeld {
        ZifferFeld(id: f.id, titel: f.name, einheit: f.e, hinweis: f.hinweis, wert: m[keyPath: Messung.zahlPfad(f.id)], min: f.min, max: f.max, druck: f.e == "bar") { [weak self] v in self?.setze(f.id, v) }
    }
}

extension Mittel {
    var warnZeichen: String? {
        switch gefahr {
        case "brennbar": "flame.fill"
        case "nh3", "giftig": "exclamationmark.triangle.fill"
        case "co2": "gauge.with.dots.needle.100percent"
        default: nil
        }
    }
}

/// Eine Seite der Monteurhilfe: ziehen oder tippen
struct ManometerHaelfte: View {
    enum Seite { case saug, druck }
    let seite: Seite
    let mittel: Mittel
    let druck: Double?
    let luftdruck: Double
    let info: Instrument.Seite?
    let temperatur: Double?
    let azubi: Bool
    let tippeDruck, tippeTemperatur, tippeErgebnis: () -> Void
    let ziehe: (Double) -> Void
    @State private var anfang: Double?

    private var saug: Bool { seite == .saug }
    private let punkteJeKelvin: CGFloat = 9

    /// Ohne Messwert steht die Skala auf einem typischen Wert, die Anzeige bleibt blass.
    private var ruhe: Double { min(saug ? -10 : 40, mittel.Tmax - 3) }
    private var t: Double { info?.t ?? ruhe }
    private var pAnzeige: Double {
        if let druck { return druck }
        let s = Kern.gemeinsam.druck(mittel.n, bei: ruhe)
        return ((saug ? s.tau : s.siede) ?? 1) - luftdruck
    }

    var body: some View {
        GeometryReader { geo in
            let eng = geo.size.height < 470
            let zeiger = eng ? 92.0 : 118.0
            ZStack(alignment: .topLeading) {
                (saug ? Farbe.saug : Farbe.druck)
                Skala(t: t, blass: druck == nil, links: saug, zeiger: zeiger, jeKelvin: punkteJeKelvin).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    anzeige(eng).padding(.leading, saug ? 58 : 16).padding(.trailing, saug ? 8 : 58).frame(height: geo.size.height - (eng ? 128 : 150), alignment: .top)
                    ergebnis(eng).frame(height: eng ? 128 : 150)
                }
                .padding(.top, 0)
            }
        }
        .contentShape(.rect)
        .gesture(zug)
        .sensoryFeedback(.selection, trigger: druck == nil ? 0 : Int(t.rounded()))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(saug ? "Saugseite" : "Druckseite")
    }

    private var zug: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { v in
                let a = anfang ?? t
                anfang = a
                schiebe(auf: a + Double(v.translation.height / punkteJeKelvin))
            }
            .onEnded { _ in anfang = nil }
    }
    private func schiebe(auf ziel: Double) {
        let z = min(mittel.Tmax - 0.2, max(mittel.Tmin + 0.5, ziel))
        let s = Kern.gemeinsam.druck(mittel.n, bei: z)
        if let p = saug ? s.tau : s.siede { ziehe(((p - luftdruck) * 100).rounded() / 100) }
    }

    private func anzeige(_ eng: Bool) -> some View {
        VStack(alignment: .leading, spacing: eng ? 2 : 4) {
            Text(saug ? "Saugseite" : "Druckseite").font(.headline).padding(.top, eng ? 10 : 16)
            Button(action: tippeDruck) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(zahl(pAnzeige, pAnzeige >= 100 ? 1 : 2)).font(.ziffer(eng ? 36 : 42, .largeTitle)).contentTransition(.numericText()).opacity(druck == nil ? 0.5 : 1)
                    Text("bar Überdruck").font(.caption.weight(.semibold)).opacity(0.9)
                }
                .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading).contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(saug ? "Saugdruck" : "Hochdruck").accessibilityValue(druck == nil ? "nicht gemessen" : "\(zahl(druck, 2)) bar Überdruck").accessibilityHint("Tippen zum Eingeben")
            .accessibilityAdjustableAction { schiebe(auf: t + ($0 == .increment ? 1 : -1)) }
            .accessibilityIdentifier(saug ? "p0u" : "pcu")
            temperaturZeilen(eng)
            Spacer(minLength: 4)
            Button(action: tippeTemperatur) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(saug ? "Sauggas" : info?.zustand == "überkritisch" ? "Gaskühler aus" : "Flüssigkeit").font(.footnote.weight(.semibold))
                    if let temperatur { Text("\(zahl(temperatur)) °C").font(.ziffer(20, .title3)) } else { Label("messen", systemImage: "plus").font(.headline) }
                }
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading).padding(.horizontal, 10)
                .background(.white.opacity(temperatur == nil ? 0.0 : 0.09), in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.65), lineWidth: 1.2)).contentShape(.rect)
            }
            .buttonStyle(.plain).padding(.bottom, eng ? 8 : 14)
            .accessibilityLabel(saug ? "Sauggastemperatur" : "Flüssigkeitstemperatur").accessibilityValue(temperatur == nil ? "nicht gemessen" : "\(zahl(temperatur)) Grad Celsius")
            .accessibilityIdentifier(saug ? "tS" : "tF")
        }
        .foregroundStyle(.white)
        .lineLimit(1).minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    @ViewBuilder private func temperaturZeilen(_ eng: Bool) -> some View {
        switch info?.zustand {
        case "überkritisch"?: Text("Überkritisch: keine Verflüssigung").font(.footnote.weight(.semibold)).lineLimit(2)
        case "außerhalb"?: Text("Außerhalb der Tabelle").font(.footnote.weight(.semibold)).lineLimit(2)
        default:
            Text("\(zahl(t)) °C").font(.ziffer(eng ? 22 : 25, .title2)).contentTransition(.numericText()).opacity(druck == nil ? 0.5 : 1)
            let art = mittel.gleit > 0.4 ? (saug ? "Taupunkt" : "Siedepunkt") : (saug ? "Verdampfung" : "Verflüssigung")
            Text(art).font(.caption.weight(.semibold)).opacity(0.9)
        }
    }

    private func ergebnis(_ eng: Bool) -> some View {
        Button(action: tippeErgebnis) {
            VStack(alignment: .leading, spacing: 2) {
                Text(saug ? "Überhitzung" : "Unterkühlung").font(.subheadline.weight(.semibold))
                Text(info?.wert.map { "\(zahl($0)) K" } ?? "–").font(.ziffer(eng ? 28 : 34, .title)).contentTransition(.numericText())
                Text(urteil).font(.footnote.weight(.semibold)).lineLimit(3).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .minimumScaleFactor(0.7)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.leading, saug ? 16 : 16).padding(.trailing, 8).padding(.top, eng ? 10 : 14)
            .background(saug ? Farbe.saugTief : Farbe.druckTief)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityHint("Tippen für die Erklärung")
        .accessibilityIdentifier(saug ? "ueberhitzung" : "unterkuehlung")
    }

    private var urteil: String {
        guard let i = info, let stufe = i.stufe, let lo = i.lo, let hi = i.hi else {
            if info?.zustand == "überkritisch" { return "gibt es hier nicht" }
            return azubi ? (saug ? "Rohr messen: Abstand zum Taupunkt" : "Rohr messen: Abstand zum Siedepunkt") : ""
        }
        let bereich = "\(zahlKnapp(lo)) bis \(zahlKnapp(hi)) K"
        switch stufe {
        case -2: return "Nicht möglich, Messung prüfen"
        case -1: return "↓ niedrig, üblich \(bereich)"
        case 1: return "↑ hoch, üblich \(bereich)"
        default: return "✓ passt, üblich \(bereich)"
        }
    }
}

/// Mitlaufende Temperaturskala mit festem Zeiger
struct Skala: View {
    let t: Double
    let blass: Bool
    let links: Bool
    let zeiger: CGFloat
    let jeKelvin: CGFloat
    var body: some View {
        Canvas { c, g in
            let oben = Int((t + Double(zeiger / jeKelvin)).rounded(.up)), unten = Int((t - Double((g.height - zeiger) / jeKelvin)).rounded(.down))
            for k in unten...oben {
                let y = zeiger - CGFloat(Double(k) - t) * jeKelvin
                let lang: CGFloat = k % 10 == 0 ? 20 : k % 5 == 0 ? 14 : 7
                var linie = c
                linie.opacity = (k % 5 == 0 ? 0.95 : 0.55) * (blass ? 0.5 : 1)
                linie.fill(Path(CGRect(x: links ? 0 : g.width - lang, y: y - 0.75, width: lang, height: 1.5)), with: .color(.white))
                if k % 5 == 0, abs(y - zeiger) > 10 {
                    let text = c.resolve(Text(verbatim: "\(k)".replacingOccurrences(of: "-", with: "−")).font(.custom("B612-Bold", fixedSize: 12)).foregroundStyle(.white.opacity(blass ? 0.5 : 0.95)))
                    c.draw(text, at: CGPoint(x: links ? 24 : g.width - 24, y: y), anchor: links ? .leading : .trailing)
                }
            }
            var p = Path()
            let innen: CGFloat = links ? 52 : g.width - 52, spitze: CGFloat = links ? 40 : g.width - 40
            p.move(to: CGPoint(x: innen, y: zeiger - 9)); p.addLine(to: CGPoint(x: spitze, y: zeiger)); p.addLine(to: CGPoint(x: innen, y: zeiger + 9)); p.closeSubpath()
            c.fill(p, with: .color(.white))
            c.fill(Path(CGRect(x: links ? 0 : g.width - 42, y: zeiger - 1.2, width: 42, height: 2.4)), with: .color(.white))
        }
    }
}

enum ErklaerThema: String, Identifiable { case ueberhitzung, unterkuehlung; var id: String { rawValue } }

/// Erklärung zur Zahl, passend zur eigenen Stufe
struct ErklaerBlatt: View {
    let thema: ErklaerThema
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(\.dismiss) private var zu
    var body: some View {
        let i = modell.instrument()
        let s = thema == .ueberhitzung ? i?.nd : i?.hd
        NavigationStack {
            Seite(titel: thema == .ueberhitzung ? "Überhitzung" : "Unterkühlung") {
                if let w = s?.wert, let t = s?.t {
                    Karte {
                        let mess = thema == .ueberhitzung ? modell.m.tS : modell.m.tF
                        Text("\(zahl(w)) K").font(.ziffer(34, .largeTitle)).foregroundStyle(Farbe.tinte)
                        Text(thema == .ueberhitzung ? "Sauggas \(zahl(mess)) °C minus Taupunkt \(zahl(t)) °C" : "Siedepunkt \(zahl(t)) °C minus Flüssigkeit \(zahl(mess)) °C").font(.subheadline).foregroundStyle(Farbe.leise)
                    }
                }
                if let th = modell.wissen.themen.first(where: { $0.id == thema.rawValue }) { Text(th.s[modell.stufe - 1]).font(.body).lineSpacing(3) }
                Ueberschrift("So misst du richtig")
                ForEach(thema == .ueberhitzung ? ["Fühler am Verdampferausgang auf blankes Rohr klemmen und dämmen.", "Saugdruck an derselben Stelle ablesen, sonst rechnest du den Druckabfall der Leitung mit.", "Warten, bis die Anlage 10 bis 15 Minuten gleichmäßig läuft."] : ["Fühler am Verflüssigerausgang auf blankes Rohr klemmen und dämmen.", "Bei Anlagen mit Sammler vor dem Sammler messen, dahinter ist sie fast null.", "Bei Gemischen zählt der Siedepunkt, nicht der Taupunkt."], id: \.self) { AufzaehlungsPunkt(text: $0) }
                Button("Richtwerte anpassen") { zu(); nav.geh(.vorgaben(modell.m.profil)) }.buttonStyle(.neben)
            }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { zu() } } }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Kältemittel wählen: zuletzt benutzte zuerst
struct MittelWahl: View {
    let gewaehlt: String
    /// Auf der Startseite lässt sich hier auch die Anlagenart ändern
    var mitAnlagenart = false
    let nimm: (String) -> Void
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zu
    @State private var suche = ""
    var body: some View {
        @Bindable var modell = modell
        NavigationStack {
            List {
                if mitAnlagenart, suche.isEmpty {
                    Section { Picker("Anlagenart", selection: $modell.anlagenart) { ForEach(modell.profile) { Text($0.kurz).tag($0.id) } }.accessibilityIdentifier("anlagenart") } footer: { Text("Danach richtet sich, welche Werte als üblich gelten.") }
                }
                if suche.isEmpty { Section("Zuletzt benutzt") { ForEach(modell.d.einst.zuletzt, id: \.self) { zeile(modell.mittel($0)) } } }
                if suche.isEmpty {
                    Section("Häufig") { ForEach(modell.mittel.filter { !$0.selten }) { zeile($0) } }
                    Section("Selten und alt") { ForEach(modell.mittel.filter(\.selten)) { zeile($0) } }
                } else { Section("Treffer") { ForEach(treffer) { zeile($0) } } }
                if treffer.isEmpty { Text("Kein passendes Kältemittel in der Datenbank.").foregroundStyle(Farbe.leise) }
            }
            .searchable(text: $suche, placement: .navigationBarDrawer(displayMode: .always), prompt: "454, Propan, MP39")
            .navigationTitle("Kältemittel").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Schließen") { zu() } } }
        }
    }
    private var treffer: [Mittel] {
        modell.mittel.filter { $0.passt(suche) }
    }
    private func zeile(_ x: Mittel) -> some View {
        Button { nimm(x.n); zu() } label: {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(x.name.isEmpty ? x.n : "\(x.n) \(x.name)").font(.ziffer(18, .headline)).foregroundStyle(Farbe.tinte)
                    Text(x.kurzinfo).font(.subheadline).foregroundStyle(Farbe.leise)
                }
                Spacer()
                if let z = x.warnZeichen { Image(systemName: z).foregroundStyle(Farbe.akzent) }
                if x.n == gewaehlt { Image(systemName: "checkmark").font(.headline).foregroundStyle(Farbe.akzent) }
            }
            .frame(minHeight: 48).contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityIdentifier("wahl-\(x.n)")
    }
}
