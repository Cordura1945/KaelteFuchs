import SwiftUI

/// Ein Feld für alles: sofort Treffer aus dem Nachschlagewerk, auf Wunsch eine Antwort vom Fuchs
struct FuchsAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @State private var suche = ""
    private let ideen = ["Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.", "Warum vereist mein Verdampfer nur auf einer Seite?", "Welche Temperatur hat R32 bei 8 bar?", "Muss eine Anlage mit 5 kg R454C geprüft werden?"]
    var body: some View {
        List {
            if suche.trimmingCharacters(in: .whitespaces).isEmpty {
                Section {
                    Text("Tipp ein Stichwort, einen Fehlercode oder eine ganze Frage. Treffer kommen sofort und ohne Netz.").foregroundStyle(Farbe.leise)
                    if !modell.d.chat.isEmpty { Button { nav.geh(.chat) } label: { Reihe(titel: "Gespräch fortsetzen", unter: modell.d.chat.last { $0.rolle == "nutzer" }?.text ?? "", zeichen: "bubble.left.and.bubble.right") }.buttonStyle(.plain).accessibilityIdentifier("gespraech") }
                    NavigationLink(value: Ziel.typenschild) { Reihe(titel: "Foto auswerten", unter: "Typenschild, Reglermeldung oder Schaltplan", zeichen: "camera") }.accessibilityIdentifier("foto")
                }
                Section("Zum Beispiel") { ForEach(ideen, id: \.self) { i in Button { nav.fragFuchs(i) } label: { Text(i).foregroundStyle(Farbe.tinte).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(.rect) }.buttonStyle(.plain) } }
            } else {
                let t = modell.suche(suche)
                Section { Button { frage() } label: { Label { Text("Den Fuchs fragen: „\(suche)“").font(.headline).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading) } icon: { Image("Fuchs").renderingMode(.template).resizable().scaledToFit().frame(width: 28, height: 28).foregroundStyle(Farbe.akzent) }.frame(minHeight: 44) }.accessibilityIdentifier("fuchs-fragen") }
                Section(t.isEmpty ? "" : "Im Nachschlagewerk") {
                    ForEach(t) { x in Button { nav.geh(Navigation.ziel(x.ziel, mittel: modell.m.n)) } label: { Reihe(titel: x.titel, unter: "\(x.typ)\(x.text.isEmpty ? "" : ": " + x.text.prefix(80))").frame(maxWidth: .infinity, alignment: .leading).contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("treffer-\(x.id)") }
                    if t.isEmpty { Text("Kein Treffer. Versuch ein kürzeres Stichwort.").foregroundStyle(Farbe.leise) }
                }
            }
        }
        .navigationTitle("Suchen und fragen")
        .searchable(text: $suche, placement: .navigationBarDrawer(displayMode: .always), prompt: "Suchen oder fragen")
        .onSubmit(of: .search) { frage() }
        .autocorrectionDisabled()
    }
    private func frage() { let f = suche; suche = ""; nav.fragFuchs(f) }
}

struct ChatAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @State private var gespraech = Gespraech.gemeinsam
    @State private var vorleser = Vorleser.gemeinsam
    @State private var mikrofon = Diktiergeraet()
    /// Endet das Sprechen, geht die Frage von selbst ab
    @State private var pause: Task<Void, Never>?
    @State private var text = ""
    @State private var fotoWahl = false
    @State private var sichern: Nachricht?
    @FocusState private var fokus: Bool

    var body: some View {
        ScrollViewReader { roller in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    Text(Gespraech.status(modell.d.einst)).font(.footnote).foregroundStyle(Farbe.leise).frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(modell.d.chat) { n in blase(n).id(n.id) }
                    if gespraech.laeuft, gespraech.erklaert == nil { HStack(spacing: 10) { ProgressView(); Text("Der Fuchs sucht den passenden Eintrag").font(.subheadline).foregroundStyle(Farbe.leise) }.accessibilityIdentifier("laeuft") }
                    Color.clear.frame(height: 1).id("ende")
                }
                .padding(16).frame(maxWidth: 720).frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: modell.d.chat.count) { zurFrage(roller) }
            .onAppear { zurFrage(roller); if let f = nav.frage { nav.frage = nil; gespraech.frage(f, modell) } }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom) { eingabe }
        .navigationTitle("Der Fuchs").navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Menu("Mehr", systemImage: "ellipsis") { Toggle("Messwerte mitgeben", isOn: Bindable(modell).d.einst.messwerteMitgeben); Button("Neues Gespräch", systemImage: "square.and.pencil") { gespraech.anhalten(); modell.d.chat = [] }; Button("KI-Einstellungen", systemImage: "gearshape") { nav.geh(.einstellungen) } } } }
        .sheet(isPresented: $fotoWahl) { NavigationStack { Seite(titel: "Foto zur Frage") { Text("Der Text auf dem Foto wird auf dem Gerät gelesen: Typenschild, Reglermeldung oder Schaltplan.").foregroundStyle(Farbe.leise); BildQuelle { u in fotoWahl = false; modell.anhang = u; Task { modell.anhangText = await Texterkennung.lies(u) } } }.toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { fotoWahl = false } } } }.presentationDetents([.medium]) }
        .onChange(of: mikrofon.text) { _, t in if mikrofon.laeuft { text = t; warteAufPause() } }
        .onDisappear { pause?.cancel(); mikrofon.stopp(); vorleser.stopp() }
        .sheet(item: $sichern) { n in AnlagenWahl { a in modell.lege(Eintrag(anlage: a, art: "notiz", datum: modell.heute, text: n.text)); melder.zeige("An der Anlage gespeichert") } }
    }

    /// Die letzte Frage steht oben, darunter beginnt die Antwort
    private func zurFrage(_ r: ScrollViewProxy) {
        guard let id = modell.d.chat.last(where: { $0.rolle == "nutzer" })?.id else { return }
        Task { try? await Task.sleep(for: .milliseconds(80)); withAnimation { r.scrollTo(id, anchor: .top) } }
    }

    @ViewBuilder private func blase(_ n: Nachricht) -> some View {
        switch n.rolle {
        case "nutzer":
            VStack(alignment: .trailing, spacing: 6) { Text(n.text); if n.foto { Label("mit Foto", systemImage: "photo").font(.footnote) } }
                .foregroundStyle(.white).padding(.horizontal, 16).padding(.vertical, 12).background(Farbe.nacht, in: .rect(cornerRadius: 20)).overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.14))).frame(maxWidth: .infinity, alignment: .trailing).padding(.leading, 40)
        case "hinweis": Label(n.text, systemImage: "exclamationmark.circle").font(.subheadline).foregroundStyle(Farbe.warnung)
        default:
            VStack(alignment: .leading, spacing: 12) {
                if n.art == "notfall" { Notruf() }
                AntwortText(text: n.text).accessibilityIdentifier("antwort")
                if let f = n.fragen { VStack(spacing: 8) { ForEach(f, id: \.self) { x in Button { if x.id.isEmpty { nav.geh(Navigation.ziel(x.ziel, mittel: modell.m.n)) } else { gespraech.nimm(x, modell) } } label: { HStack { VStack(alignment: .leading, spacing: 2) { Text(x.t).font(.headline); if !x.unter.isEmpty { Text(x.unter).font(.footnote).foregroundStyle(Farbe.leise) } }.multilineTextAlignment(.leading); Spacer(); Image(systemName: "chevron.right").foregroundStyle(Farbe.leise) }.foregroundStyle(Farbe.tinte).padding(.horizontal, 16).padding(.vertical, 10).frame(maxWidth: .infinity, minHeight: 52).background(Farbe.karte, in: .rect(cornerRadius: 14)).contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("folge-\(x.ziel.id)-\(x.ziel.knoten ?? "")") } } }
                if let w = n.uebernehmen { Button("Werte in „Messen“ übernehmen", systemImage: "gauge.with.dots.needle.33percent") { uebernimm(w) }.buttonStyle(.neben).accessibilityIdentifier("uebernehmen") }
                ForEach(n.gefahr ?? [], id: \.self) { if let t = modell.wissen.gefahr[$0] { Gefahr(text: t) } }
                if !n.belege.isEmpty { Umbruch(abstand: 8) { ForEach(n.belege) { b in Button { nav.geh(Navigation.ziel(b.ziel, mittel: modell.m.n)) } label: { HStack(spacing: 6) { Text("\(b.nr)").font(.ziffer(13)).foregroundStyle(Farbe.akzent); Text(b.titel).font(.subheadline.weight(.medium)).lineLimit(1) }.padding(.horizontal, 12).frame(minHeight: 40).background(Farbe.karte, in: .capsule).contentShape(.capsule) }.buttonStyle(.plain).foregroundStyle(Farbe.tinte) } } }
                erklaerung(n)
                HStack(spacing: 18) { if !["nichts", "auswahl", "notfall"].contains(n.art ?? "") { Label("Geprüfte Daten", systemImage: "checkmark.seal").font(.caption).foregroundStyle(Farbe.leise) }; Spacer(); Button(vorleser.spricht == n.id ? "Stopp" : "Vorlesen", systemImage: vorleser.spricht == n.id ? "stop.fill" : "speaker.wave.2") { if vorleser.spricht == n.id { vorleser.stopp() } else { vorleser.lies(n, modell) } }.font(.caption.weight(.semibold)).frame(minHeight: 44).accessibilityIdentifier("vorlesen"); Button("An Anlage", systemImage: "tray.and.arrow.down") { sichern = n }.font(.caption.weight(.semibold)).frame(minHeight: 44) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// KI-Text steht immer getrennt von der geprüften Antwort
    @ViewBuilder private func erklaerung(_ n: Nachricht) -> some View {
        let entsteht = gespraech.erklaert == n.id
        if n.ki != nil || entsteht {
            Karte {
                Label(entsteht ? "Die KI erklärt" : "Erklärung der KI", systemImage: "sparkles").font(.headline).foregroundStyle(Farbe.tinte)
                if entsteht { if !gespraech.laufend.isEmpty { AntwortText(text: gespraech.laufend) }; ProgressView().accessibilityIdentifier("laeuft") } else {
                    AntwortText(text: n.ki ?? "").accessibilityIdentifier("ki-text")
                    if let g = n.gerechnet { Label(g.joined(separator: "\n"), systemImage: "checkmark.seal").font(.subheadline.weight(.medium)).foregroundStyle(Farbe.tinte) }
                    if let w = n.weg { Text("Ausgeblendet, weil ohne Beleg: \(w.joined(separator: ", "))").font(.footnote.weight(.medium)).foregroundStyle(Farbe.warnung) }
                    Text(n.art == "foto" ? "\(n.modell). Kann Fehler enthalten. Vergleich Abgelesenes mit dem Original." : n.art == "nichts" ? "\(n.modell). Kann Fehler enthalten, geprüfte Einträge gab es dazu nicht." : "\(n.modell). Kann Fehler enthalten, es gilt die geprüfte Antwort darüber.").font(.footnote).foregroundStyle(Farbe.leise)
                }
            }
        } else if modell.d.einst.erklaeren, let ki = Gespraech.modell(modell.d.einst), Gespraech.darf(n.art ?? "", ki) {
            Button(n.art == "nichts" || n.art == "auswahl" ? "Die KI fragen" : "Von der KI erklären lassen", systemImage: "sparkles") { gespraech.erklaere(n.id, modell) }.buttonStyle(.neben).disabled(gespraech.laeuft).accessibilityIdentifier("erklaeren")
        }
    }
    private func uebernimm(_ w: Messung) {
        var x = w
        x.zeit = Date()
        modell.m = x
        nav.zu(.messen, .auswertung)
    }

    private func runder(_ zeichen: String, _ name: String, _ tun: @escaping () -> Void) -> some View {
        Button(action: tun) { Image(systemName: zeichen).font(.headline).frame(width: 44, height: 44).background(Farbe.fuchs, in: .circle).foregroundStyle(Farbe.nacht) }.accessibilityLabel(name)
    }
    private func sende(gesprochen: Bool) { let t = text; text = ""; fokus = false; vorleser.stopp(); gespraech.frage(t, modell, gesprochen: gesprochen) }
    private func gesprochen() {
        pause?.cancel()
        mikrofon.stopp()
        if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { sende(gesprochen: true) }
    }
    private func warteAufPause() {
        pause?.cancel()
        pause = Task { try? await Task.sleep(for: .seconds(1.8)); if !Task.isCancelled, mikrofon.laeuft { gesprochen() } }
    }

    private var eingabe: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let u = modell.anhang { HStack { Image(uiImage: u).resizable().scaledToFill().frame(width: 52, height: 52).clipShape(.rect(cornerRadius: 10)); Text("Foto wird mitgegeben").font(.subheadline); Spacer(); Button("Entfernen", systemImage: "xmark.circle.fill") { modell.anhang = nil; modell.anhangText = "" }.labelStyle(.iconOnly).foregroundStyle(Farbe.leise) } }
            HStack(alignment: .bottom, spacing: 10) {
                Button { fotoWahl = true } label: { Image(systemName: "camera.fill").font(.title3).frame(width: 44, height: 44) }.accessibilityLabel("Foto anhängen")
                TextField("Frage stellen", text: $text, axis: .vertical).lineLimit(1...5).padding(.horizontal, 14).padding(.vertical, 11).background(Color(uiColor: .secondarySystemBackground), in: .rect(cornerRadius: 22)).focused($fokus).accessibilityIdentifier("frage")
                let leer = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && modell.anhang == nil
                if gespraech.laeuft { runder("stop.fill", "Anhalten") { gespraech.anhalten() }.accessibilityIdentifier("senden") }
                else if mikrofon.laeuft { runder("stop.fill", "Aufnahme beenden") { gesprochen() }.accessibilityIdentifier("mikrofon") }
                else if leer { runder("mic.fill", "Frage ansagen") { fokus = false; vorleser.stopp(); mikrofon.text = ""; mikrofon.umschalten() }.accessibilityIdentifier("mikrofon") }
                else { runder("arrow.up", "Senden") { sende(gesprochen: false) }.accessibilityIdentifier("senden") }
            }
            if mikrofon.laeuft { Label("Ich höre zu. Nach einer kurzen Pause antworte ich.", systemImage: "waveform").font(.footnote).foregroundStyle(Farbe.leise) }
            if let f = mikrofon.fehler { Text(f).font(.footnote).foregroundStyle(Farbe.warnung) }
            Text("Sicherheitsrelevantes immer mit der Originalunterlage abgleichen.").font(.caption2).foregroundStyle(Farbe.leise).frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 14).padding(.vertical, 10).background(.bar)
    }
}

/// Einfache Auszeichnung: Überschriften, Listen, fett
struct AntwortText: View {
    let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(text.split(separator: "\n", omittingEmptySubsequences: true).enumerated()), id: \.offset) { _, z in zeile(z.trimmingCharacters(in: .whitespaces)) }
        }
        .textSelection(.enabled)
    }
    @ViewBuilder private func zeile(_ z: String) -> some View {
        if z.hasPrefix("#") { Text(z.drop { $0 == "#" || $0 == " " }).font(.headline).foregroundStyle(Farbe.tinte).padding(.top, 4) } else if z.hasPrefix("- ") || z.hasPrefix("* ") || z.hasPrefix("• ") {
            HStack(alignment: .firstTextBaseline, spacing: 10) { Image(systemName: "circle.fill").font(.system(size: 6)).foregroundStyle(Farbe.akzent); Text(fett(String(z.dropFirst(2)))) }
        } else if !z.isEmpty, !z.allSatisfy({ $0 == "-" }) { Text(fett(z)) }
    }
    private func fett(_ s: String) -> AttributedString { (try? AttributedString(markdown: s, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(s) }
}
