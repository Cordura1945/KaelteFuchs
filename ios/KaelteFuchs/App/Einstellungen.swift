import SwiftUI
import UniformTypeIdentifiers

struct EinstellungenAnsicht: View {
    @Environment(Modell.self) private var modell
    @Environment(Melder.self) private var melder
    @Environment(Navigation.self) private var nav
    @State private var folge: ZifferFolge?
    @State private var schluessel = ""
    @State private var einlesen = false
    @State private var loeschen = false
    @State private var fehler: String?

    var body: some View {
        @Bindable var modell = modell
        Form {
            Section {
                Picker("Du bist", selection: $modell.d.einst.rolle) { Text("Azubi").tag(1); Text("Geselle").tag(2); Text("Meister").tag(3) }.pickerStyle(.segmented).listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            } header: { Text("Erklärungen für") }
            Section {
                Picker("Anzeige", selection: $modell.d.einst.anzeige) { Text("Automatisch").tag("auto"); Text("Hell").tag("hell"); Text("Dunkel").tag("dunkel"); Text("Sonne").tag("sonne") }
            } footer: { Text("Sonne stellt die App hell und das Display auf volle Helligkeit.") }
            Section {
                Button { folge = ZifferFolge(felder: [ZifferFeld(id: "h", titel: "Höhe über Meeresspiegel", einheit: "m", wert: modell.d.einst.hoehe, min: -100, max: 4000) { modell.d.einst.hoehe = $0 ?? 0 }]) } label: { LabeledContent("Höhe des Einsatzorts") { Text("\(zahl(modell.d.einst.hoehe, 0)) m").font(.ziffer(17)).foregroundStyle(Farbe.akzent) } }.foregroundStyle(Farbe.tinte)
                Toggle("Drücke in psi eingeben", isOn: $modell.d.einst.psi)
            } header: { Text("Messen") } footer: { Text("Luftdruck \(zahl(modell.luftdruck * 1000, 0)) mbar. Er wirkt auf jede Umrechnung von Überdruck.") }
            Section {
                NavigationLink(value: Ziel.testo) { LabeledContent("testo Smart") { Text(Testo.vorhanden ? "bereit" : "nicht gefunden").foregroundStyle(Testo.vorhanden ? Farbe.gut : Farbe.leise) } }.accessibilityIdentifier("testo-einst")
            } header: { Text("Messgeräte") } footer: { Text(Testo.vorhanden ? "Auf der Startseite neben dem Mikrofon holst du die Werte deiner digitalen Monteurhilfe." : "Mit der App testo Smart übernimmt KälteFuchs die Werte deiner digitalen Monteurhilfe. Ist sie installiert, erscheint auf der Startseite ein Knopf neben dem Mikrofon. Exportierte Dateien öffnest du hier.") }
            Section("Arbeitsbericht") { TextField("Betrieb", text: $modell.d.einst.betrieb); TextField("Dein Name", text: $modell.d.einst.techniker) }
            ki
            Section {
                if let u = sicherung { ShareLink(item: u) { Label("Sicherung erstellen", systemImage: "square.and.arrow.up") } }
                Button("Sicherung einlesen", systemImage: "square.and.arrow.down") { einlesen = true }
                Button("Alle Daten löschen", systemImage: "trash", role: .destructive) { loeschen = true }
            } header: { Text("Deine Daten") } footer: { Text("Alles liegt nur auf diesem Gerät und in deiner normalen iPhone-Sicherung. Fotos sind in der Sicherungsdatei nicht enthalten.") }
            Section("Über KälteFuchs") {
                NavigationLink("Datenschutz", value: Ziel.datenschutz)
                NavigationLink("Woher die Daten kommen", value: Ziel.daten)
                NavigationLink("Lizenzen", value: Ziel.lizenzen)
                LabeledContent("Version", value: "\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "") (\(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""))")
            }
            Section {} footer: { Text("KälteFuchs unterstützt Fachkräfte. Die App ersetzt keine Sachkunde, keine Gefährdungsbeurteilung und keine Herstellerunterlagen.") }
        }
        .navigationTitle("Einstellungen").navigationBarTitleDisplayMode(.inline)
        .ziffern($folge)
        .onAppear { schluessel = Schluesselbund.lies() }
        .fileImporter(isPresented: $einlesen, allowedContentTypes: [.json]) { r in lies(r) }
        .confirmationDialog("Alle Anlagen, Messungen, Fotos und Einstellungen löschen?", isPresented: $loeschen, titleVisibility: .visible) { Button("Endgültig löschen", role: .destructive) { allesLoeschen() } } message: { Text("Das lässt sich nicht rückgängig machen.") }
        .alert("Einlesen nicht möglich", isPresented: Binding { fehler != nil } set: { if !$0 { fehler = nil } }) { Button("OK") {} } message: { Text(fehler ?? "") }
    }

    /// Adressen der OpenAI-kompatiblen Schnittstellen. Alle vier Modelle verstehen Bilder.
    private let anbieter = [("Mistral Large 4, Europa", "https://api.mistral.ai/v1", "mistral-large-4"), ("Claude Sonnet, Anthropic", "https://api.anthropic.com/v1", "claude-sonnet-5-6"), ("GPT Sol, OpenAI", "https://api.openai.com/v1", "gpt-6.2-sol"), ("Gemini Flash, Google", "https://generativelanguage.googleapis.com/v1beta/openai", "gemini-3.8-flash")]

    @ViewBuilder private var ki: some View {
        @Bindable var modell = modell
        Section {
            Picker("Der Fuchs antwortet mit", selection: $modell.d.einst.ki) { Text("Apple, auf dem Gerät").tag("auto"); Text("Eigener KI-Dienst").tag("dienst"); Text("Ohne KI").tag("aus") }.pickerStyle(.inline).labelsHidden()
            if modell.d.einst.ki == "dienst" {
                Menu("Anbieter einsetzen") { ForEach(anbieter, id: \.0) { a in Button(a.0) { modell.d.einst.dienstURL = a.1; modell.d.einst.dienstModell = a.2; modell.d.einst.dienstSieht = true; modell.d.einst.erklaeren = true; modell.d.einst.erklaerenImmer = true } } }
                TextField("Adresse, etwa https://…/v1", text: $modell.d.einst.dienstURL).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                TextField("Modellname", text: $modell.d.einst.dienstModell).textInputAutocapitalization(.never).autocorrectionDisabled()
                SecureField("Schlüssel, falls nötig", text: $schluessel).onChange(of: schluessel) { _, s in Schluesselbund.schreibe(s) }
                Toggle("Modell versteht Bilder", isOn: $modell.d.einst.dienstSieht)
            }
            if modell.d.einst.ki != "aus" { Toggle("Freie Erklärungen zulassen", isOn: $modell.d.einst.erklaeren) }
            if modell.d.einst.ki == "dienst", modell.d.einst.erklaeren { Toggle("Bei jeder Frage mitantworten", isOn: $modell.d.einst.erklaerenImmer) }
        } header: { Text("KI") } footer: { Text(Gespraech.status(modell.d.einst) + (modell.d.einst.ki == "dienst" ? " Fragen, Messwerte und Fotos gehen an diesen Dienst. Gib keine Kundendaten ein. Kosten und Datenschutz regelt der Anbieter." : "") + (modell.d.einst.erklaeren && modell.d.einst.ki != "aus" ? " Mit freien Erklärungen darf die KI eine Antwort in eigenen Worten erläutern. Kleine Modelle haben dabei im Test auch Falsches geschrieben. Sätze mit unbelegten Zahlen blendet die App aus, den Rest musst du selbst prüfen." : "") + (modell.d.einst.ki == "dienst" && modell.d.einst.erklaeren && modell.d.einst.erklaerenImmer ? " Antwortet die KI immer mit, rechnet der Anbieter jede Frage ab." : "")) }
    }

    private var sicherung: URL? {
        guard let d = try? Ablage.kodiere(modell.d) else { return nil }
        let u = URL.temporaryDirectory.appending(path: "KaelteFuchs Sicherung \(modell.heute).json")
        return (try? d.write(to: u, options: .atomic)) != nil ? u : nil
    }
    private func lies(_ r: Result<URL, any Error>) {
        do {
            let u = try r.get(), offen = u.startAccessingSecurityScopedResource()
            defer { if offen { u.stopAccessingSecurityScopedResource() } }
            modell.d = try Ablage.dekodiere(Data(contentsOf: u))
            melder.zeige("Sicherung eingelesen")
        } catch { fehler = (error as? KernFehler)?.text ?? "Die Datei ist beschädigt oder keine KälteFuchs-Sicherung." }
    }
    private func allesLoeschen() {
        for e in modell.d.eintraege { for b in e.bilder ?? [] { try? FileManager.default.removeItem(at: Ablage.bild(b)) } }
        for p in modell.d.proben { Erinnerung.loesche(p.id) }
        Schluesselbund.schreibe("")
        nav.pfade = [:]
        modell.d = Daten()
    }
}

struct DatenschutzAnsicht: View {
    var body: some View {
        Seite(titel: "Datenschutz") {
            Text("Deine Daten bleiben auf dem Gerät").font(.titel).foregroundStyle(Farbe.tinte)
            Karte {
                ForEach(["Rechnen, Diagnose, Nachschlagen, Lernen und Berichte laufen ohne Netz.", "Anlagen, Messungen, Fotos und Notizen liegen nur auf diesem iPhone. Es gibt kein Konto, keine Werbung und keine Nutzungsauswertung.", "Texte auf Fotos liest das iPhone selbst. Diktate werden auf dem Gerät erkannt, wenn dein iPhone das für Deutsch unterstützt. Sonst übernimmt Apple die Erkennung.", "Apple Intelligence antwortet auf dem Gerät.", "Nur wenn du einen eigenen KI-Dienst einträgst, gehen deine Fragen, Messwerte und Fotos an diesen Anbieter."], id: \.self) { AufzaehlungsPunkt(text: $0) }
            }
            Text("Kundendaten in Berichten: Du bist dafür verantwortlich, wem du ein PDF schickst.").font(.subheadline).foregroundStyle(Farbe.leise)
        }
    }
}

struct LizenzenAnsicht: View {
    var body: some View {
        Seite(titel: "Lizenzen") {
            Ueberschrift("CoolProp")
            Text("Stoffdaten berechnet mit CoolProp 8.2, Copyright © Ian H. Bell und CoolProp-Mitwirkende, MIT-Lizenz.").font(.subheadline)
            Text("Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the \"Software\"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.").font(.caption).foregroundStyle(Farbe.leise)
            Ueberschrift("Schrift B612")
            Text("Copyright 2012 The B612 Project Authors. SIL Open Font License 1.1.").font(.subheadline)
            if let u = Bundle.main.url(forResource: "B612-OFL", withExtension: "txt"), let t = try? String(contentsOf: u, encoding: .utf8) { Text(t).font(.caption).foregroundStyle(Farbe.leise) }
            Text("Marken und Produktnamen gehören ihren Inhabern. KälteFuchs ist mit keinem der genannten Hersteller verbunden.").font(.footnote).foregroundStyle(Farbe.leise)
        }
    }
}
