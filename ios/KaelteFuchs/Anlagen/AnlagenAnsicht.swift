import SwiftUI

struct AnlagenAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @State private var neu = false
    var body: some View {
        List {
            if modell.d.anlagen.isEmpty {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Noch keine Anlage").font(.abschnitt).foregroundStyle(Farbe.tinte)
                        Text("Leg eine an, dann sammelst du hier Messungen, Fotos, Checklisten und Fristen. Daraus wird mit einem Tipp der Arbeitsbericht.").foregroundStyle(Farbe.leise)
                        Button("Anlage anlegen") { neu = true }.buttonStyle(.haupt).accessibilityIdentifier("anlage-neu")
                    }
                    .padding(.vertical, 8)
                }
            } else {
                Section { ForEach(sortiert, id: \.0.id) { a, f in NavigationLink(value: Ziel.anlage(a.id)) { AnlagenZeile(a: a, f: f) }.accessibilityIdentifier("anlage-\(a.name)") } }
            }
            if !modell.d.listen.isEmpty {
                Section("Offene Checklisten") { ForEach(modell.d.listen) { l in NavigationLink(value: Ziel.liste(l.id)) { Reihe(titel: modell.wissen.listen.first { $0.id == l.liste }?.name ?? "Checkliste", unter: [modell.anlage(l.anlage)?.name, "\(l.punkte.filter(\.ok).count) von \(l.punkte.count) erledigt"].compactMap(\.self).joined(separator: ", ")) } } }
            }
            Section { NavigationLink(value: Ziel.listenwahl(nil)) { Reihe(titel: "Checkliste starten", unter: "Wartung, Inbetriebnahme, Dichtheit, A2L und A3", zeichen: "checklist") }.accessibilityIdentifier("checklisten") }
            Section {
                ForEach(modell.d.notizen) { n in NavigationLink(value: Ziel.notiz(n.id)) { Reihe(titel: n.titel.isEmpty ? "Notiz" : n.titel, unter: n.text.replacingOccurrences(of: "\n", with: ", ").prefix(80).description) } }
                    .onDelete { modell.d.notizen.remove(atOffsets: $0) }
                Button { let n = Notiz(); modell.d.notizen.insert(n, at: 0); nav.geh(.notiz(n.id)) } label: { Label("Neue Notiz", systemImage: "square.and.pencil").frame(minHeight: 44) }
            } header: { Text("Notizen") }
        }
        .navigationTitle("Anlagen")
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Anlage anlegen", systemImage: "plus") { neu = true }.accessibilityIdentifier("plus") } }
        .sheet(isPresented: $neu) { AnlageFormular(a: Anlage(n: modell.m.n, profil: modell.m.profil, ventil: modell.m.ventil)) { nav.geh(.anlage($0.id)) } }
    }
    /// Überfällige zuerst, dann nach Frist, dann nach Name
    private var sortiert: [(Anlage, Frist?)] {
        modell.d.anlagen.map { ($0, modell.frist($0)) }.sorted { a, b in
            let x = a.1?.tage ?? 1e9, y = b.1?.tage ?? 1e9
            return x == y ? a.0.name.localizedCompare(b.0.name) == .orderedAscending : x < y
        }
    }
}

struct AnlagenZeile: View {
    let a: Anlage
    let f: Frist?
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(a.name).font(.headline).foregroundStyle(Farbe.tinte)
            let w = [a.kunde, a.ort].filter { !$0.isEmpty }.joined(separator: ", ")
            if !w.isEmpty { Text(w).font(.subheadline).foregroundStyle(Farbe.leise) }
            if let f, f.monate > 0 { FristText(f: f) }
        }
        .padding(.vertical, 4)
    }
}

struct FristText: View {
    let f: Frist
    var body: some View {
        let (t, z, c): (String, String, Color) = f.naechste.isEmpty ? ("Kontrollpflichtig, letztes Datum fehlt", "questionmark.circle", Farbe.warnung)
            : f.ueberfaellig ? ("Dichtheitskontrolle überfällig seit \(Modell.datum(f.naechste))", "exclamationmark.triangle.fill", Farbe.warnung)
            : (f.tage ?? 99) <= 30 ? ("Dichtheitskontrolle bis \(Modell.datum(f.naechste))", "clock", Farbe.akzent) : ("Kontrolle bis \(Modell.datum(f.naechste))", "checkmark.shield", Farbe.gut)
        Label(t, systemImage: z).font(.subheadline.weight(.medium)).foregroundStyle(c)
    }
}

/// Anlage auswählen oder schnell anlegen
struct AnlagenWahl: View {
    let fertig: (String) -> Void
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zu
    @State private var name = ""
    var body: some View {
        NavigationStack {
            List {
                if !modell.d.anlagen.isEmpty { Section("Deine Anlagen") { ForEach(modell.d.anlagen.sorted { $0.geaendert > $1.geaendert }) { a in Button { fertig(a.id); zu() } label: { Reihe(titel: a.name, unter: [a.kunde, a.ort].filter { !$0.isEmpty }.joined(separator: ", ")).frame(maxWidth: .infinity, alignment: .leading).contentShape(.rect) }.buttonStyle(.plain) } } }
                Section("Neue Anlage") {
                    TextField("Bezeichnung, etwa Kühlraum Metzgerei", text: $name).accessibilityIdentifier("anlagenname")
                    Button("Anlegen und speichern") {
                        let a = Anlage(name: name.trimmingCharacters(in: .whitespaces), n: modell.m.n, profil: modell.m.profil, ventil: modell.m.ventil)
                        modell.sichere(a); fertig(a.id); zu()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty).accessibilityIdentifier("anlegen")
                }
            }
            .navigationTitle("Zu welcher Anlage?").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } } }
        }
    }
}

struct AnlageFormular: View {
    @State var a: Anlage
    var fertig: (Anlage) -> Void = { _ in }
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zu
    @State private var mittel = false
    @State private var folge: ZifferFolge?
    @State private var foto = false
    var body: some View {
        NavigationStack {
            Form {
                Section { Button { foto = true } label: { Label("Typenschild fotografieren", systemImage: "camera").frame(minHeight: 44) } } footer: { Text("Der Text wird auf dem Gerät gelesen. Prüfe die Felder danach.") }
                Section("Anlage") {
                    TextField("Bezeichnung, etwa Kühlraum 1", text: $a.name).accessibilityIdentifier("f-name")
                    TextField("Kunde", text: $a.kunde).accessibilityIdentifier("f-kunde")
                    TextField("Standort", text: $a.ort)
                }
                Section("Kältemittel") {
                    Button { mittel = true } label: { LabeledContent("Kältemittel") { Text(a.n).font(.ziffer(18)).foregroundStyle(Farbe.akzent) } }.foregroundStyle(Farbe.tinte).accessibilityIdentifier("f-mittel")
                    Button { folge = ZifferFolge(felder: [ZifferFeld(id: "kg", titel: "Füllmenge", einheit: "kg", hinweis: "Vom Typenschild, bei Splitgeräten mit Zusatzfüllung", wert: a.kg, min: 0, max: 20000) { a.kg = $0 }]) } label: { LabeledContent("Füllmenge") { Text(a.kg.map { "\(zahlKnapp($0)) kg" } ?? "eintragen").font(a.kg == nil ? .body : .ziffer(18)).foregroundStyle(Farbe.akzent) } }.foregroundStyle(Farbe.tinte).accessibilityIdentifier("f-kg")
                }
                Section("Technik") {
                    Picker("Anlagenart", selection: Binding { a.profil } set: { a.ventil = modell.ventilZu(a.profil, $0, a.ventil); a.profil = $0 }) { ForEach(modell.profile) { Text($0.name).tag($0.id) } }
                    Picker("Expansionsorgan", selection: $a.ventil) { ForEach(expansionsOrgane, id: \.0) { Text($0.1).tag($0.0) } }
                    TextField("Hersteller", text: $a.hersteller)
                    TextField("Modell", text: $a.modell)
                    TextField("Seriennummer", text: $a.serie)
                    TextField("Baujahr", text: $a.baujahr).keyboardType(.numberPad)
                }
                Section {
                    Picker("Bauart", selection: $a.bau) { Text("Lösbare Verbindungen").tag("offen"); Text("Hermetisch, gekennzeichnet").tag("herm"); Text("Hermetisch, im Wohngebäude").tag("hermW") }
                    Toggle("Leckage-Erkennungssystem", isOn: Binding { a.les == "ja" } set: { a.les = $0 ? "ja" : "nein" })
                    Picker("Errichtet", selection: $a.alter) { Text("nach dem 30.06.2008").tag("neu"); Text("30.06.2005 bis 30.06.2008").tag("mittel"); Text("bis 30.06.2005").tag("alt") }
                    Toggle("Letzte Kontrolle bekannt", isOn: Binding { a.kontrolle != nil } set: { a.kontrolle = $0 ? modell.heute : nil })
                    if let k = a.kontrolle { DatePicker("Letzte Dichtheitskontrolle", selection: Binding { Modell.tagFormat.date(from: k) ?? Date() } set: { a.kontrolle = Modell.tagFormat.string(from: $0) }, in: ...Date(), displayedComponents: .date) }
                } header: { Text("Prüffristen") } footer: { Text("Daraus berechnet die App Intervall und nächste Dichtheitskontrolle nach Verordnung (EU) 2024/573.") }
                Section("Notiz") { TextField("Zugang, Ansprechpartner, Besonderheiten", text: $a.notiz, axis: .vertical).lineLimit(3...8) }
            }
            .navigationTitle(modell.anlage(a.id) == nil ? "Neue Anlage" : "Anlage bearbeiten").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } }
                ToolbarItem(placement: .confirmationAction) { Button("Sichern") { modell.sichere(a); zu(); fertig(a) }.disabled(a.name.trimmingCharacters(in: .whitespaces).isEmpty).accessibilityIdentifier("sichern") }
            }
            .sheet(isPresented: $mittel) { MittelWahl(gewaehlt: a.n) { n in if n != a.n { let z = modell.anlageZu(n, a.profil, a.ventil); a.n = n; a.profil = z.profil; a.ventil = z.ventil } } }
            .sheet(isPresented: $foto) { NavigationStack { FotoAnsicht { uebernimm($0) } } }
            .ziffern($folge)
        }
    }
    private func uebernimm(_ t: Typenschild) {
        if let x = t.hersteller { a.hersteller = x }
        if let x = t.modell { a.modell = x }
        if let x = t.serie { a.serie = x }
        if let x = t.baujahr { a.baujahr = x }
        if let x = t.n { a.n = x }
        if let x = t.kg { a.kg = x }
        if let x = t.psHD { a.psHD = x }
        if let x = t.psND { a.psND = x }
        let mehr = [t.psHD.map { "Zulässiger Druck HD: \(zahlKnapp($0)) bar" }, t.psND.map { "Zulässiger Druck ND: \(zahlKnapp($0)) bar" }, t.spannung.map { "Spannung: \($0)" }, t.strom.map { "Nennstrom: \(zahlKnapp($0)) A" }].compactMap(\.self).filter { !a.notiz.contains($0) }
        if !mehr.isEmpty { a.notiz = ([a.notiz] + mehr).filter { !$0.isEmpty }.joined(separator: "\n") }
        if a.name.isEmpty { a.name = [t.hersteller, t.modell].compactMap(\.self).joined(separator: " ") }
        foto = false
    }
}

struct AnlageAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @Environment(\.dismiss) private var zurueck
    @State private var bearbeiten = false
    @State private var loeschen = false
    @State private var notiz = false
    @State private var dicht = false
    @State private var foto = false
    @State private var liste = false
    @State private var qr = false
    @State private var folge: ZifferFolge?

    var body: some View {
        if let a = modell.anlage(id) {
            let f = modell.frist(a), e = modell.eintraege(id)
            Seite(titel: a.name) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(a.name).font(.titel).foregroundStyle(Farbe.tinte)
                    let w = [a.kunde, a.ort].filter { !$0.isEmpty }.joined(separator: ", ")
                    if !w.isEmpty { Text(w).foregroundStyle(Farbe.leise) }
                }
                if let f, f.monate > 0 { FristText(f: f) }
                if let f, let v = f.verlust, !f.verlustOk { Gefahr(text: "Kältemittelverlust \(zahl(v)) % in 12 Monaten, zulässig \(zahl(f.grenze, 0)) %. Leck suchen und Betreiber informieren (§ 2 ChemKlimaschutzV).") }
                Button("Hier messen") { modell.neueMessung(a); nav.zu(.messen) }.buttonStyle(.haupt).accessibilityIdentifier("hier-messen")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                    aktion("Notiz", "note.text") { notiz = true }
                    aktion("Foto", "camera") { foto = true }
                    aktion("Checkliste", "checklist") { liste = true }
                    aktion("Nachgefüllt", "arrow.down.to.line") { nachgefuellt(a) }
                    aktion("Kontrolliert", "checkmark.shield") { dicht = true }
                    aktion("Bericht", "doc.text") { nav.geh(.bericht(id)) }
                }
                Karte { ErgebnisListe(zeilen: zeilen(a, f)); if a.kg == nil { Button("Füllmenge eintragen, dann rechnet die App die Prüffristen") { bearbeiten = true }.font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.akzent).multilineTextAlignment(.leading).frame(minHeight: 44) } }
                if !a.notiz.isEmpty { Karte { Text(a.notiz) } }
                Ueberschrift("Verlauf")
                if e.isEmpty { Text("Noch keine Einträge.").foregroundStyle(Farbe.leise) } else {
                    Karte { ForEach(Array(e.enumerated()), id: \.element.id) { i, x in
                        if i > 0 { Divider() }
                        NavigationLink(value: Ziel.eintrag(x.id)) { HStack { Reihe(titel: titel(x), unter: "\(Modell.datum(x.datum))\(kurz(x).isEmpty ? "" : ": " + kurz(x))", zeichen: Eintrag.zeichen[x.art]); Spacer(); Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Farbe.leise) }.contentShape(.rect) }.buttonStyle(.plain)
                    } }
                }
            }
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Menu("Mehr", systemImage: "ellipsis") { Button("Bearbeiten", systemImage: "pencil") { bearbeiten = true }; Button("QR-Code für die Anlage", systemImage: "qrcode") { qr = true }; Button("Löschen", systemImage: "trash", role: .destructive) { loeschen = true } }.accessibilityIdentifier("mehr") } }
            .sheet(isPresented: $bearbeiten) { AnlageFormular(a: a) }
            .sheet(isPresented: $qr) { QrBlatt(a: a) }
            .sheet(isPresented: $notiz) { TextBlatt(titel: "Notiz") { modell.lege(Eintrag(anlage: id, art: "notiz", datum: modell.heute, text: $0)) } }
            .sheet(isPresented: $foto) { FotoBlatt { b, t in modell.lege(Eintrag(anlage: id, art: "foto", datum: modell.heute, text: t.isEmpty ? nil : t, bilder: b)) } }
            .confirmationDialog("Dichtheitskontrolle heute", isPresented: $dicht, titleVisibility: .visible) {
                Button("Kein Leck gefunden") { modell.lege(Eintrag(anlage: id, art: "dicht", datum: modell.heute, text: "Kein Leck festgestellt.")); melder.zeige("Kontrolle eingetragen") }
                Button("Leck gefunden") { modell.lege(Eintrag(anlage: id, art: "dicht", datum: modell.heute, text: "Leck gefunden. Reparatur unverzüglich, erneute Kontrolle frühestens nach 24 Betriebsstunden.")); melder.zeige("Leck eingetragen") }
            }
            .confirmationDialog("Welche Checkliste?", isPresented: $liste, titleVisibility: .visible) { ForEach(modell.wissen.listen) { l in Button(l.name) { nav.geh(.liste(modell.starteListe(l, anlage: id))) } } }
            .confirmationDialog("„\(a.name)“ mit allen Einträgen löschen?", isPresented: $loeschen, titleVisibility: .visible) { Button("Endgültig löschen", role: .destructive) { zurueck(); modell.loesche(a) } } message: { Text("Das lässt sich nicht rückgängig machen.") }
            .ziffern($folge)
        } else { ContentUnavailableView("Diese Anlage gibt es nicht mehr", systemImage: "building.2") }
    }

    private func aktion(_ t: String, _ z: String, _ f: @escaping () -> Void) -> some View {
        Button(action: f) { VStack(spacing: 6) { Image(systemName: z).font(.title3); Text(t).font(.footnote.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8) }.foregroundStyle(Farbe.tinte).frame(maxWidth: .infinity, minHeight: 68).background(Farbe.karte, in: .rect(cornerRadius: 16)).contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("aktion-\(t)")
    }
    private func nachgefuellt(_ a: Anlage) {
        folge = ZifferFolge(felder: [ZifferFeld(id: "nach", titel: "\(a.n) nachgefüllt", einheit: "kg", hinweis: "Vorher Leck suchen und reparieren", min: 0.001, max: 5000) { v in
            guard let v else { return }
            modell.lege(Eintrag(anlage: id, art: "nach", datum: modell.heute, kg: v))
            melder.zeige("\(zahlKnapp(v)) kg eingetragen")
        }])
    }
    private func titel(_ x: Eintrag) -> String { x.art == "liste" ? modell.wissen.listen.first { $0.id == x.liste }?.name ?? "Checkliste" : x.art == "nach" ? "\(zahlKnapp(x.kg)) kg nachgefüllt" : Eintrag.namen[x.art] ?? "Eintrag" }
    private func kurz(_ x: Eintrag) -> String {
        if let m = x.messung {
            if let b = m.befund { return "Befund \(b)" }
            if let v = x.vermutung?.first { return "Vermutung \(v)" }
            return "Saugdruck \(zahl(m.p0u, 2)) bar, Hochdruck \(zahl(m.pcu, 2)) bar"
        }
        return String((x.text ?? "").replacingOccurrences(of: "\n", with: " ").prefix(90))
    }
    private func zeilen(_ a: Anlage, _ f: Frist?) -> [Zeile] {
        var o = [Zeile(l: "Kältemittel", t: a.n + (a.kg.map { ", \(zahlKnapp($0)) kg" } ?? ""), e: "", haupt: true)]
        if let t = f?.tco2 { o.append(Zeile(l: "CO₂-Äquivalent", t: zahl(t, 2), e: "t")) }
        o.append(Zeile(l: "Dichtheitskontrolle", t: f?.pflicht ?? "–", e: ""))
        if let v = f?.verlust { o.append(Zeile(l: "Verlust in 12 Monaten", t: "\(zahl(v)) %" + (f?.grenze.map { ", zulässig \(zahl($0, 0)) %" } ?? ""), e: "", s: f?.verlustOk == false ? "warn" : "ok")) }
        if f?.les == true { o.append(Zeile(l: "Leckage-Erkennungssystem", t: "Pflicht", e: "", s: a.les == "ja" ? "ok" : "warn")) }
        if let v = f?.verbot, !v.isEmpty { o.append(Zeile(l: "Nachfüllen", t: v, e: "", s: v.contains("verboten seit") ? "warn" : nil)) }
        let g = [a.hersteller, a.modell].filter { !$0.isEmpty }.joined(separator: " ")
        if !g.isEmpty { o.append(Zeile(l: "Gerät", t: g, e: "")) }
        if !a.serie.isEmpty { o.append(Zeile(l: "Seriennummer", t: a.serie, e: "")) }
        if !a.baujahr.isEmpty { o.append(Zeile(l: "Baujahr", t: a.baujahr, e: "")) }
        return o
    }
}

extension Modell {
    func starteListe(_ l: Wissen.Liste, anlage: String?) -> String {
        if let o = d.listen.first(where: { $0.liste == l.id && $0.anlage == anlage }) { return o.id }
        let n = OffeneListe(liste: l.id, anlage: anlage, punkte: Array(repeating: Punkt(), count: l.p.count))
        d.listen.append(n)
        return n.id
    }
}

struct TextBlatt: View {
    let titel: String
    @State var text = ""
    let fertig: (String) -> Void
    @Environment(\.dismiss) private var zu
    var body: some View {
        NavigationStack {
            Form { Section { TextField("Schreiben oder diktieren", text: $text, axis: .vertical).lineLimit(5...14).accessibilityIdentifier("textfeld"); DiktatKnopf(text: $text) } }
                .navigationTitle(titel).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } }; ToolbarItem(placement: .confirmationAction) { Button("Sichern") { fertig(text.trimmingCharacters(in: .whitespacesAndNewlines)); zu() }.disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) } }
        }
        .presentationDetents([.medium, .large])
    }
}

struct EintragAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(\.dismiss) private var zurueck
    @State private var loeschen = false
    var body: some View {
        if let x = modell.d.eintraege.first(where: { $0.id == id }) {
            Seite(titel: Eintrag.namen[x.art] ?? "Eintrag") {
                Text(Modell.datum(x.datum)).font(.subheadline).foregroundStyle(Farbe.leise)
                if let m = x.messung {
                    let w: [[String]] = (try? modell.kern.frage("messwerte", m, modell.luftdruck)) ?? []
                    Text("\(m.n), \(modell.profil(m.profil).name)").font(.titel).foregroundStyle(Farbe.tinte)
                    if let b = m.befund { Label("\(b), durch Test bestätigt", systemImage: "checkmark.seal.fill").foregroundStyle(Farbe.gut).font(.headline) } else if let v = x.vermutung, !v.isEmpty { Text("Vermutung: \(v.joined(separator: " oder "))").font(.headline) }
                    Karte { ErgebnisListe(zeilen: w.map { Zeile(l: $0[0], t: $0[1], e: "") }) }
                    Button("Messung wieder öffnen") { modell.m = m; nav.zu(.messen, .auswertung) }.buttonStyle(.neben)
                }
                if let l = x.liste, let li = modell.wissen.listen.first(where: { $0.id == l }) {
                    Text(li.name).font(.titel).foregroundStyle(Farbe.tinte)
                    Karte { ForEach(Array(li.p.enumerated()), id: \.offset) { i, p in
                        let pu = x.punkte?.indices.contains(i) == true ? x.punkte![i] : Punkt()
                        HStack(alignment: .firstTextBaseline) { AufzaehlungsPunkt(text: p.t, zeichen: pu.ok ? "checkmark" : "minus", farbe: pu.ok ? Farbe.gut : Farbe.leise); if let v = pu.v { Text("\(zahlKnapp(v)) \(p.e ?? "")").font(.ziffer(15)) } }
                    } }
                }
                if let k = x.kg { Text("\(zahlKnapp(k)) kg").font(.ziffer(34, .largeTitle)).foregroundStyle(Farbe.tinte) }
                if let t = x.text, !t.isEmpty { Text(t) }
                ForEach(x.bilder ?? [], id: \.self) { b in if let u = UIImage(contentsOfFile: Ablage.bild(b).path) { Image(uiImage: u).resizable().scaledToFit().clipShape(.rect(cornerRadius: 14)).accessibilityLabel("Foto") } }
                Button("Eintrag löschen", role: .destructive) { loeschen = true }.frame(maxWidth: .infinity, minHeight: 44)
            }
            .confirmationDialog("Eintrag löschen?", isPresented: $loeschen, titleVisibility: .visible) { Button("Löschen", role: .destructive) { zurueck(); modell.loesche(x) } }
        }
    }
}

struct NotizAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zurueck
    // Zugriff immer über die Kennung: Die Felder lesen beim Löschen noch einmal, ein fester Platz in der Liste wäre dann leer und die App stürzte ab.
    private var notiz: Notiz? { modell.d.notizen.first { $0.id == id } }
    private func aendere(_ f: (inout Notiz) -> Void) { if let i = modell.d.notizen.firstIndex(where: { $0.id == id }) { f(&modell.d.notizen[i]) } }
    var body: some View {
        if let o = notiz {
            let titel = Binding { notiz?.titel ?? "" } set: { t in aendere { $0.titel = t } }
            let text = Binding { notiz?.text ?? "" } set: { t in aendere { $0.text = t } }
            Form {
                TextField("Titel", text: titel).font(.headline)
                Section { TextField("Text", text: text, axis: .vertical).lineLimit(8...40); DiktatKnopf(text: text) }
                Section { ShareLink(item: "\(o.titel)\n\n\(o.text)") { Label("Teilen", systemImage: "square.and.arrow.up") }; Button("Notiz löschen", systemImage: "trash", role: .destructive) { zurueck(); modell.d.notizen.removeAll { $0.id == id } } }
            }
            .navigationTitle("Notiz").navigationBarTitleDisplayMode(.inline)
            .onDisappear { modell.d.notizen.removeAll { $0.id == id && $0.titel.isEmpty && $0.text.isEmpty } }
        }
    }
}

// MARK: Checklisten
struct ListenStart: View {
    let id: String?
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    var body: some View {
        List {
            Section { ForEach(modell.wissen.listen.filter { id == nil || $0.id == id }) { l in Button { nav.geh(.liste(modell.starteListe(l, anlage: nil))) } label: { HStack { Reihe(titel: l.name, unter: "\(l.p.count) Punkte"); Spacer(); Image(systemName: "chevron.right").foregroundStyle(Farbe.leise) }.contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("liste-\(l.id)") } } footer: { Text("Am Ende ordnest du die Liste einer Anlage zu. Messwerte landen automatisch im Arbeitsbericht.") }
            if let id, let l = modell.wissen.listen.first(where: { $0.id == id }) { Section("Punkte") { ForEach(l.p, id: \.self) { Text($0.t) } } }
        }
        .navigationTitle("Checklisten")
    }
}

struct ListeAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @Environment(\.dismiss) private var zurueck
    @State private var folge: ZifferFolge?
    @State private var wahl = false
    // Zugriff immer über die Kennung: Beim Abschließen verschwindet die Liste, während die Zeilen noch einmal gezeichnet werden.
    private var offene: OffeneListe? { modell.d.listen.first { $0.id == id } }
    private func aendere(_ f: (inout OffeneListe) -> Void) { if let i = modell.d.listen.firstIndex(where: { $0.id == id }) { f(&modell.d.listen[i]) } }
    var body: some View {
        if let o = offene, let l = modell.wissen.listen.first(where: { $0.id == o.liste }) {
            let n = o.punkte.filter(\.ok).count
            let bemerkung = Binding { offene?.bemerkung ?? "" } set: { t in aendere { $0.bemerkung = t } }
            List {
                Section {
                    if l.id == "brennbar", let t = modell.wissen.gefahr["brennbar"] { Gefahr(text: t).listRowInsets(EdgeInsets()).listRowBackground(Color.clear) }
                    VStack(alignment: .leading, spacing: 8) { Text("\(n) von \(l.p.count) erledigt").font(.headline); ProgressView(value: Double(n), total: Double(l.p.count)).tint(Farbe.gut); if let a = modell.anlage(o.anlage) { Text(a.name).font(.subheadline).foregroundStyle(Farbe.leise) } }
                }
                Section { ForEach(Array(l.p.enumerated()), id: \.offset) { j, p in punkt(j, p) } }
                Section("Bemerkung") { TextField("Was ist aufgefallen?", text: bemerkung, axis: .vertical).lineLimit(2...8); DiktatKnopf(text: bemerkung) }
                Section {
                    Button("Abschließen") { if let a = o.anlage, modell.anlage(a) != nil { fertig(a) } else { wahl = true } }.buttonStyle(.haupt).disabled(n == 0).listRowInsets(EdgeInsets()).listRowBackground(Color.clear).accessibilityIdentifier("abschliessen")
                    Button("Verwerfen", role: .destructive) { zurueck(); modell.d.listen.removeAll { $0.id == id } }.frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(l.name).navigationBarTitleDisplayMode(.inline)
            .ziffern($folge)
            .sheet(isPresented: $wahl) { AnlagenWahl { fertig($0) } }
        }
    }
    private func punkt(_ j: Int, _ p: Wissen.Punkt) -> some View {
        let alle = offene?.punkte ?? [], w = alle.indices.contains(j) ? alle[j] : Punkt()
        return HStack(spacing: 12) {
            Button { aendere { if $0.punkte.indices.contains(j) { $0.punkte[j].ok.toggle() } } } label: {
                HStack(spacing: 14) { Image(systemName: w.ok ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(w.ok ? Farbe.gut : Farbe.leise); Text(p.t).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading); Spacer(minLength: 0) }.frame(minHeight: 48).contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityAddTraits(w.ok ? .isSelected : []).accessibilityIdentifier("punkt-\(j)")
            if let e = p.e {
                Button { folge = ZifferFolge(felder: [ZifferFeld(id: "w\(j)", titel: p.t, einheit: e, wert: w.v) { v in aendere { if $0.punkte.indices.contains(j) { $0.punkte[j].v = v; if v != nil { $0.punkte[j].ok = true } } } }]) } label: { Text(w.v.map { "\(zahlKnapp($0)) \(e)" } ?? e).font(w.v == nil ? .subheadline : .ziffer(16)).padding(.horizontal, 12).frame(minWidth: 64, minHeight: 44).overlay(Capsule().strokeBorder(Farbe.akzent.opacity(0.6))) }.buttonStyle(.plain).foregroundStyle(Farbe.akzent)
            }
        }
    }
    private func fertig(_ a: String) {
        guard let o = modell.d.listen.first(where: { $0.id == id }) else { return }
        modell.lege(Eintrag(anlage: a, art: "liste", datum: modell.heute, text: o.bemerkung.isEmpty ? nil : o.bemerkung, liste: o.liste, punkte: o.punkte))
        nav.zu(.anlagen, .anlage(a))
        modell.d.listen.removeAll { $0.id == id }
        melder.zeige("Bei der Anlage gespeichert")
    }
}
