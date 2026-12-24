import SwiftUI

let expansionsOrgane: [(String, String)] = [("tev", "Thermostatisch"), ("eev", "Elektronisch"), ("kap", "Kapillarrohr")]

/// Auswertung in drei Teilen: Diagnose zuerst, Zahlen und Diagramm dahinter
struct AuswertungAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @State private var teil = 0
    @State private var folge: ZifferFolge?
    @State private var art = false
    @State private var anlagenWahl = false

    var body: some View {
        let a = modell.auswertung()
        Seite(titel: "Auswertung") {
            kopf
            if a.fehlt != nil { fehlende } else if let f = a.fehler { Gefahr(text: f); druckKnopf } else {
                Picker("Ansicht", selection: $teil) { Text("Diagnose").tag(0); Text("Werte").tag(1); Text("Kreislauf").tag(2) }.pickerStyle(.segmented)
                switch teil {
                case 0: diagnose(a)
                case 1: werte(a)
                default: kreislauf(a)
                }
            }
            if a.fehlt != nil || a.fehler != nil { messListe }
        }
        .ziffern($folge)
        .sheet(isPresented: $art) { AnlagenArt() }
        .sheet(isPresented: $anlagenWahl) { AnlagenWahl { id in modell.speichereMessung(in: id); melder.zeige("Messung gespeichert") } }
    }

    private var kopf: some View {
        Button { art = true } label: {
            HStack {
                Reihe(titel: "\(modell.m.n), \(modell.profil(modell.m.profil).name)", unter: "Expansionsorgan \(expansionsOrgane.first { $0.0 == modell.m.ventil }?.1.lowercased() ?? "")")
                Spacer()
                Text("Ändern").font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.akzent)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityIdentifier("anlagenart")
    }

    // MARK: Diagnose
    private var fehlende: some View {
        Karte {
            Text("Erst die Drücke").font(.abschnitt).foregroundStyle(Farbe.tinte)
            Text("Monteurhilfe anschließen, die Anlage 10 bis 15 Minuten laufen lassen, dann beide Drücke eintragen. Danach sagt dir der Fuchs, welche Messung als nächste am meisten bringt.").foregroundStyle(Farbe.leise)
            druckKnopf
        }
    }
    private var druckKnopf: some View { Button("Drücke eintragen") { messe(["p0u", "pcu", "tS", "tF"]) }.buttonStyle(.haupt).accessibilityIdentifier("druecke") }

    @ViewBuilder private func diagnose(_ a: Auswertung) -> some View {
        ForEach(a.warnungen ?? [], id: \.self) { Gefahr(text: $0) }
        if let n = a.naechste { naechste(n) }
        if let b = modell.m.befund {
            Karte {
                Label("Gesichert", systemImage: "checkmark.seal.fill").font(.abschnitt).foregroundStyle(Farbe.gut)
                Text("\(b), durch Test bestätigt.")
            }
        }
        Ueberschrift("Vermutung")
        Text("Deine Werte im Vergleich mit typischen Fehlermustern. Ein Befund ist es erst, wenn ein Test ihn bestätigt.").font(.subheadline).foregroundStyle(Farbe.leise)
        ForEach(Array((a.rang ?? []).prefix(3).enumerated()), id: \.element.id) { i, v in VerdachtKarte(v: v, offen: i == 0 && (a.anzahl ?? 0) >= 3) }
        Button(speicherText) { speichern() }.buttonStyle(.haupt).padding(.top, 6).accessibilityIdentifier("speichern")
        Button("Mit dem Fuchs besprechen") { nav.fragFuchs("Was sagen meine Messwerte, und was soll ich als Nächstes tun?") }.buttonStyle(.neben)
    }
    private var speicherText: String { modell.anlage(modell.m.anlage).map { "An „\($0.name)“ speichern" } ?? "An einer Anlage speichern" }
    private func speichern() {
        if let id = modell.m.anlage, modell.anlage(id) != nil { modell.speichereMessung(in: id); melder.zeige("Messung gespeichert") } else { anlagenWahl = true }
    }

    private func naechste(_ n: Auswertung.Naechste) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Als Nächstes messen").font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.eis)
            Text(n.name).font(.titel).foregroundStyle(.white)
            Text(n.wie + ".").foregroundStyle(.white.opacity(0.9))
            if !n.felder.isEmpty {
                Button("Wert eintragen") { messe(n.felder) }.buttonStyle(.haupt).accessibilityIdentifier("naechster-wert")
            } else {
                Umbruch {
                    ForEach(n.optionen, id: \.self) { o in
                        Button(o) { modell.setzeText(n.id, o) }.font(.headline).padding(.horizontal, 18).frame(minHeight: 48)
                            .overlay(Capsule().strokeBorder(.white, lineWidth: 1.5)).foregroundStyle(.white).buttonStyle(.plain)
                    }
                }
                if n.id == "still" { Button("Sollwert für den Test ausrechnen") { nav.geh(.stillstand) }.font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.eis) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(18)
        .background(Farbe.nacht, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.12)))
    }

    // MARK: Werte
    @ViewBuilder private func werte(_ a: Auswertung) -> some View {
        Ueberschrift("Berechnet")
        Karte {
            ForEach(Array((a.merkmale ?? []).filter { $0.wert != nil }.enumerated()), id: \.element.id) { i, x in
                if i > 0 { Divider() }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(x.name).font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("\(zahl(x.wert)) K").font(.ziffer(19)).foregroundStyle(x.stufe == 0 ? Farbe.gut : Farbe.warnung)
                    }
                    if let lo = x.lo, let hi = x.hi, let w = x.wert { BereichsBalken(lo: lo, hi: hi, wert: w) }
                }
                .accessibilityElement(children: .combine)
            }
        }
        Button("Richtwerte anpassen") { nav.geh(.vorgaben(modell.m.profil)) }.font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.akzent)
        messListe
    }
    @ViewBuilder private var messListe: some View {
        Ueberschrift("Gemessen")
        Karte {
            let felder = modell.felder(modell.m.profil)
            ForEach(Array(felder.enumerated()), id: \.element.id) { i, f in
                if i > 0 { Divider() }
                Button { messe([f.id]) } label: {
                    HStack {
                        Text(f.name).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading)
                        Spacer()
                        if let v = modell.m[keyPath: Messung.zahlPfad(f.id)] { Text("\(Text(zahl(v, f.d)).font(.ziffer(19)))\(Text(" " + f.e).font(.subheadline))").foregroundStyle(Farbe.tinte) } else { Text("eintragen").font(.subheadline).foregroundStyle(Farbe.akzent) }
                    }
                    .frame(minHeight: 44).contentShape(.rect)
                }
                .buttonStyle(.plain).accessibilityIdentifier("feld-\(f.id)")
            }
        }
        Ueberschrift("Beobachtet")
        Karte {
            ForEach(Array(modell.beobachtungen.enumerated()), id: \.element.id) { i, b in
                if i > 0 { Divider() }
                VStack(alignment: .leading, spacing: 8) {
                    Text(b.name).font(.subheadline.weight(.semibold))
                    Auswahl(optionen: b.optionen.map { ($0, $0) }, gewaehlt: modell.m[keyPath: Messung.textPfad(b.id)]) { modell.setzeText(b.id, modell.m[keyPath: Messung.textPfad(b.id)] == $0 ? nil : $0) }
                    if b.id == "still" { Button("Fremdgastest rechnen") { nav.geh(.stillstand) }.font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.akzent) }
                }
            }
        }
    }

    // MARK: Kreislauf
    @ViewBuilder private func kreislauf(_ a: Auswertung) -> some View {
        if let k = a.kreis {
            Button { nav.geh(.ph(modell.m.n)) } label: {
                PhBild(n: modell.m.n, kreis: k, ebenen: [.temperatur]).frame(height: 300).padding(8).background(Farbe.karte, in: .rect(cornerRadius: 18))
            }
            .buttonStyle(.plain).accessibilityLabel("log-p-h-Diagramm öffnen")
            Text("Tippe auf das Diagramm, um Werte abzulesen.").font(.footnote).foregroundStyle(Farbe.leise)
            Karte { ErgebnisListe(zeilen: k.zeilen ?? []) }
            if let h = k.hinweise, !h.isEmpty { Text(h.joined(separator: ". ") + ".").font(.footnote).foregroundStyle(Farbe.leise) }
            if let s = a.sparen {
                Karte {
                    Text("Sparpotenzial").font(.abschnitt).foregroundStyle(Farbe.tinte)
                    Text("1 K niedrigere Verflüssigung spart rechnerisch \(zahl(s.tc)) % Strom, 1 K höhere Verdampfung \(zahl(s.t0)) %.")
                    Button("Genauer rechnen") { nav.geh(.rechner("optimierung")) }.font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.akzent)
                }
            }
        }
    }

    private func messe(_ ids: [String]) {
        let felder = modell.felder(modell.m.profil)
        let l = ids.compactMap { i in felder.first { $0.id == i } }.map { modell.zifferFeld($0) }
        if !l.isEmpty { folge = ZifferFolge(felder: l) }
    }
}

struct VerdachtKarte: View {
    let v: Auswertung.Verdacht
    @State var offen: Bool
    @Environment(Modell.self) private var modell
    @Environment(Melder.self) private var melder
    var body: some View {
        Karte {
            Button { withAnimation(.snappy) { offen.toggle() } } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Text(v.name).font(.headline).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading); Spacer(); Image(systemName: "chevron.down").font(.footnote.weight(.bold)).foregroundStyle(Farbe.leise).rotationEffect(.degrees(offen ? 180 : 0)) }
                    GeometryReader { g in
                        ZStack(alignment: .leading) { Capsule().fill(Farbe.flaeche); Capsule().fill(Farbe.tinte).frame(width: max(8, g.size.width * v.p)) }
                    }
                    .frame(height: 8).accessibilityHidden(true)
                    Text(v.wort).font(.subheadline).foregroundStyle(Farbe.leise)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint(offen ? "Zuklappen" : "Aufklappen")
            if offen {
                ForEach(v.dafuer, id: \.self) { AufzaehlungsPunkt(text: $0, zeichen: "plus", farbe: Farbe.gut) }
                ForEach(v.dagegen, id: \.self) { AufzaehlungsPunkt(text: $0, zeichen: "minus", farbe: Farbe.warnung) }
                Text(v.warum).padding(.top, 4)
                Text("So bestätigst du es").font(.headline).padding(.top, 4)
                Text(v.best)
                Text("Dann").font(.headline).padding(.top, 4)
                Text(v.tun)
                if modell.m.befund != v.name, v.id != "ok" {
                    Button("Test hat es bestätigt") { modell.m.befund = v.name; melder.zeige("Als gesicherter Befund markiert") }.buttonStyle(.neben).padding(.top, 6)
                }
            }
        }
    }
}

struct BereichsBalken: View {
    let lo, hi, wert: Double
    var body: some View {
        let sp = max(hi - lo, 1), a = lo - sp, b = hi + sp
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { g in
                let x = { (v: Double) -> CGFloat in g.size.width * CGFloat(min(1, max(0, (v - a) / (b - a)))) }
                ZStack(alignment: .leading) {
                    Capsule().fill(Farbe.flaeche).frame(height: 8)
                    Rectangle().fill(Farbe.gut.opacity(0.55)).frame(width: x(hi) - x(lo), height: 8).offset(x: x(lo))
                    Capsule().fill(Farbe.tinte).frame(width: 5, height: 20).offset(x: min(g.size.width - 5, max(0, x(wert) - 2.5)))
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 20)
            Text("Richtwert \(zahlKnapp(lo)) bis \(zahlKnapp(hi)) K").font(.footnote).foregroundStyle(Farbe.leise)
        }
    }
}

struct AnlagenArt: View {
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zu
    @State private var mittel = false
    var body: some View {
        @Bindable var modell = modell
        NavigationStack {
            Form {
                Section { Button { mittel = true } label: { LabeledContent("Kältemittel") { Text(modell.m.n).font(.ziffer(18)).foregroundStyle(Farbe.akzent) } }.foregroundStyle(Farbe.tinte) }
                Section("Anlagenart") {
                    Picker("Anlagenart", selection: $modell.anlagenart) { ForEach(modell.profile) { Text($0.name).tag($0.id) } }.pickerStyle(.inline).labelsHidden()
                }
                Section("Expansionsorgan") { Picker("Expansionsorgan", selection: $modell.m.ventil) { ForEach(expansionsOrgane, id: \.0) { Text($0.1).tag($0.0) } }.pickerStyle(.segmented).labelsHidden() }
            }
            .navigationTitle("Welche Anlage?").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { zu() } } }
            .sheet(isPresented: $mittel) { MittelWahl(gewaehlt: modell.m.n) { modell.waehleMittel($0) } }
        }
    }
}

/// Richtwerte des Herstellers eintragen
struct VorgabenAnsicht: View {
    let profil: String
    @Environment(Modell.self) private var modell
    @State private var folge: ZifferFolge?
    private let namen: [(String, String)] = [("sh", "Überhitzung"), ("sc", "Unterkühlung"), ("dtE", "Temperaturdifferenz Verdampfer"), ("dtC", "Temperaturdifferenz Verflüssiger"), ("dAe", "Abkühlung am Verdampfer"), ("dAc", "Erwärmung am Verflüssiger")]
    var body: some View {
        let p = modell.profil(profil)
        Seite(titel: "Richtwerte") {
            Text(p.name).font(.titel).foregroundStyle(Farbe.tinte)
            Text("Vorgegeben sind Praxisrichtwerte, keine Norm. Trage hier die Werte aus Datenblatt oder Auslegung ein. Differenzen gelten bei Luft gegen den Eintritt, bei Wasser gegen den Austritt.").foregroundStyle(Farbe.leise)
            Karte {
                ForEach(Array(namen.enumerated()), id: \.element.0) { i, n in
                    if i > 0 { Divider() }
                    let w = modell.vorgabe(profil)?[n.0] ?? p.bereiche[n.0] ?? [0, 0]
                    Button { bearbeite(n.0, n.1, w) } label: {
                        HStack { Text(n.1).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading); Spacer(); Text("\(zahlKnapp(w[0])) bis \(zahlKnapp(w[1])) K").font(.ziffer(17)).foregroundStyle(modell.vorgabe(profil)?[n.0] == nil ? Farbe.tinte : Farbe.akzent) }.frame(minHeight: 44).contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
            if modell.vorgabe(profil) != nil { Button("Auf Praxisrichtwerte zurücksetzen") { modell.d.einst.vorgaben[profil] = nil }.buttonStyle(.neben) }
        }
        .ziffern($folge)
    }
    private func bearbeite(_ id: String, _ name: String, _ w: [Double]) {
        var neu = w
        folge = ZifferFolge(felder: [
            ZifferFeld(id: id + "0", titel: name + ", von", einheit: "K", wert: w[0], min: 0, max: 60) { v in if let v { neu[0] = v } },
            ZifferFeld(id: id + "1", titel: name + ", bis", einheit: "K", wert: w[1], min: 0, max: 80) { v in
                if let v { neu[1] = v }
                if neu[0] < neu[1] { modell.d.einst.vorgaben[profil, default: [:]][id] = neu }
            }])
    }
}

/// Fremdgastest im Stillstand
struct StillstandAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zurueck
    @State private var p: Double?
    @State private var t: Double?
    @State private var folge: ZifferFolge?
    @State private var mittel = false
    var body: some View {
        Seite(titel: "Fremdgastest") {
            Text("Ist Luft oder Stickstoff im Kreislauf?").font(.titel).foregroundStyle(Farbe.tinte)
            ForEach(Array(["Verdichter abschalten. Verflüssigerlüfter oder Pumpe weiterlaufen lassen.", "Warten, bis der Verflüssiger so warm ist wie die Luft oder das Wasser.", "Hochdruck und diese Temperatur ablesen."].enumerated()), id: \.offset) { i, s in AufzaehlungsPunkt(text: s, zeichen: "\(i + 1).circle.fill") }
            Karte {
                Button { mittel = true } label: { zeile("Kältemittel", modell.m.n) }
                Divider()
                Button { oeffne(0) } label: { zeile("Druck im Stillstand", p.map { "\(zahl($0, 2)) bar" }) }.accessibilityIdentifier("still-p")
                Divider()
                Button { oeffne(1) } label: { zeile("Temperatur", t.map { "\(zahl($0)) °C" }) }.accessibilityIdentifier("still-t")
            }
            .buttonStyle(.plain)
            if let p, let t, let r: Stillstand = try? modell.kern.frage("stillstand", modell.m.n, p, t, modell.luftdruck) {
                if let f = r.fehler { Gefahr(text: f) } else {
                    Karte {
                        ErgebnisListe(zeilen: [Zeile(l: "Sättigungsdruck", t: zahl(r.soll, 2), e: "bar", haupt: true), Zeile(l: "Abweichung", t: ((r.d ?? 0) > 0 ? "+" : "") + zahl(r.d, 2), e: "bar"),
                                               Zeile(l: "Bewertung", t: ["fremdgas": "Druck zu hoch: Fremdgas wahrscheinlich", "ok": "Druck passt: kein Hinweis auf Fremdgas", "leer": "Druck zu niedrig: keine Flüssigkeit mehr da oder anderes Kältemittel"][r.urteil ?? ""] ?? "", e: "", s: r.urteil == "ok" ? "ok" : "warn")])
                    }
                    Text("Toleranz: 2 K Unsicherheit bei der Temperatur. Der Test gilt nur, solange noch Flüssigkeit im Verflüssiger oder Sammler steht.").font(.footnote).foregroundStyle(Farbe.leise)
                    if r.urteil != "leer" { Button("In die Auswertung übernehmen") { modell.setzeText("still", r.urteil == "fremdgas" ? "Druck zu hoch" : "Druck passt"); zurueck() }.buttonStyle(.haupt) }
                }
            }
        }
        .ziffern($folge)
        .sheet(isPresented: $mittel) { MittelWahl(gewaehlt: modell.m.n) { modell.waehleMittel($0) } }
    }
    private func zeile(_ a: String, _ b: String?) -> some View { HStack { Text(a).foregroundStyle(Farbe.tinte); Spacer(); Text(b ?? "eintragen").font(b == nil ? .subheadline : .ziffer(19)).foregroundStyle(b == nil ? Farbe.akzent : Farbe.tinte) }.frame(minHeight: 44).contentShape(.rect) }
    private func oeffne(_ i: Int) {
        folge = ZifferFolge(felder: [ZifferFeld(id: "sp", titel: "Druck im Stillstand", einheit: "bar", hinweis: "Überdruck an der Druckseite", wert: p, min: -1, max: 120, druck: true) { p = $0 }, ZifferFeld(id: "st", titel: "Temperatur am Verflüssiger", einheit: "°C", wert: t, min: -40, max: 80) { t = $0 }], start: i)
    }
}
