import SwiftUI
import Speech
import AVFoundation

/// Spracheingabe. Bevorzugt die Erkennung auf dem Gerät.
@Observable final class Diktiergeraet {
    var text = ""
    var laeuft = false
    var fehler: String?
    @ObservationIgnored private let audio = AVAudioEngine()
    @ObservationIgnored private var anfrage: SFSpeechAudioBufferRecognitionRequest?
    @ObservationIgnored private var aufgabe: SFSpeechRecognitionTask?

    static let fachwoerter = ["Überhitzung", "Unterkühlung", "Sauggas", "Saugdruck", "Hochdruck", "Niederdruck", "Heißgas", "Flüssigkeit", "Verflüssiger", "Verdampfer", "Expansionsventil", "Filtertrockner", "Schauglas", "Kältemittel", "R290", "R32", "R449A", "R448A", "R454C", "R455A", "R410A", "R134a", "R744", "Dichtheitskontrolle", "Kondensator", "Schütz", "Kurbelwannenheizung"]

    func umschalten() { if laeuft { stopp() } else { Task { await start() } } }

    func start() async {
        fehler = nil
        guard let erkenner = SFSpeechRecognizer(locale: Locale(identifier: "de-DE")), erkenner.isAvailable else { fehler = "Die Spracherkennung ist gerade nicht verfügbar. Du kannst tippen."; return }
        guard await Self.erlaubt() else { fehler = "Mikrofon und Spracherkennung sind nicht erlaubt. Das änderst du in den iOS-Einstellungen unter KälteFuchs."; return }
        do {
            let sitzung = AVAudioSession.sharedInstance()
            try sitzung.setCategory(.record, mode: .measurement, options: .duckOthers)
            try sitzung.setActive(true, options: .notifyOthersOnDeactivation)
            let r = SFSpeechAudioBufferRecognitionRequest()
            r.shouldReportPartialResults = true
            r.requiresOnDeviceRecognition = erkenner.supportsOnDeviceRecognition
            r.contextualStrings = Self.fachwoerter
            anfrage = r
            Self.verbinde(audio.inputNode, r)
            audio.prepare()
            try audio.start()
            laeuft = true
            let vorher = text.isEmpty ? "" : text + " "
            aufgabe = Self.erkenne(erkenner, r) { [weak self] t, ende in
                guard let self else { return }
                if let t { self.text = vorher + t }
                if ende, self.laeuft { self.stopp() }
            }
        } catch {
            fehler = "Das Mikrofon lässt sich nicht starten."
            stopp()
        }
    }
    func stopp() {
        if audio.isRunning { audio.stop(); audio.inputNode.removeTap(onBus: 0) }
        anfrage?.endAudio()
        aufgabe?.finish()
        anfrage = nil
        aufgabe = nil
        laeuft = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // Diese Rückrufe kommen auf fremden Warteschlangen an und dürfen deshalb nicht an die Oberfläche gebunden sein.
    private nonisolated static func erlaubt() async -> Bool {
        let sprache = await withCheckedContinuation { c in SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0 == .authorized) } }
        guard sprache else { return false }
        return await AVAudioApplication.requestRecordPermission()
    }
    private nonisolated static func verbinde(_ knoten: AVAudioInputNode, _ r: SFSpeechAudioBufferRecognitionRequest) {
        knoten.removeTap(onBus: 0)
        knoten.installTap(onBus: 0, bufferSize: 1024, format: knoten.outputFormat(forBus: 0)) { puffer, _ in r.append(puffer) }
    }
    private nonisolated static func erkenne(_ e: SFSpeechRecognizer, _ r: SFSpeechAudioBufferRecognitionRequest, _ fertig: @escaping @MainActor (String?, Bool) -> Void) -> SFSpeechRecognitionTask {
        e.recognitionTask(with: r) { ergebnis, fehler in
            let t = ergebnis?.bestTranscription.formattedString, ende = fehler != nil || ergebnis?.isFinal == true
            Task { @MainActor in fertig(t, ende) }
        }
    }
}

/// Messwerte ansagen: „R449A, Saugdruck 1,9, Hochdruck 17,6, Sauggas minus 3 Grad"
struct DiktatMesswerte: View {
    @Environment(Modell.self) private var modell
    @Environment(Melder.self) private var melder
    @Environment(\.dismiss) private var zu
    @State private var geraet = Diktiergeraet()

    private var erkannt: [(String, String, JSONWert)] {
        guard let r: [String: JSONWert] = try? modell.kern.frage("diktat", geraet.text) else { return [] }
        let felder = modell.felder(modell.m.profil)
        var o: [(String, String, JSONWert)] = []
        if case .text(let n)? = r["n"] { o.append(("n", "Kältemittel \(n)", .text(n))) }
        for f in felder { if case .zahl(let v)? = r[f.id] { o.append((f.id, "\(f.name) \(zahlKnapp(v)) \(f.e)", .zahl(v))) } }
        if case .text(let g)? = r["glas"] { o.append(("glas", "Schauglas \(g)", .text(g))) }
        return o
    }

    var body: some View {
        NavigationStack {
            Seite(titel: "Messwerte ansagen") {
                Text("Zum Beispiel: R449A, Saugdruck 1,9, Hochdruck 17,6, Sauggas minus 3 Grad, Flüssigkeit 36 Grad.").foregroundStyle(Farbe.leise)
                TextField("Sprechen oder tippen", text: $geraet.text, axis: .vertical).lineLimit(3...8).padding(14).background(Farbe.karte, in: .rect(cornerRadius: 14)).accessibilityIdentifier("diktattext")
                Button { geraet.umschalten() } label: { Label(geraet.laeuft ? "Aufnahme beenden" : "Aufnahme starten", systemImage: geraet.laeuft ? "stop.fill" : "mic.fill") }.buttonStyle(.neben)
                if let f = geraet.fehler { Text(f).font(.subheadline).foregroundStyle(Farbe.warnung) }
                let e = erkannt
                if !e.isEmpty {
                    Ueberschrift("Erkannt")
                    ForEach(e, id: \.0) { AufzaehlungsPunkt(text: $0.1, zeichen: "checkmark", farbe: Farbe.gut) }
                    Button("Übernehmen") { uebernimm(e) }.buttonStyle(.haupt).accessibilityIdentifier("uebernehmen")
                } else if !geraet.text.isEmpty { Text("Noch keine Messwerte erkannt.").foregroundStyle(Farbe.leise) }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } } }
        }
        .onDisappear { geraet.stopp() }
    }
    private func uebernimm(_ e: [(String, String, JSONWert)]) {
        geraet.stopp()
        for (id, _, w) in e {
            switch w {
            case .text(let t): if id == "n" { modell.waehleMittel(t) } else { modell.setzeText(id, t) }
            case .zahl(let v): modell.setze(id, v)
            default: break
            }
        }
        melder.zeige(e.count == 1 ? "Eine Angabe übernommen" : "\(e.count) Angaben übernommen")
        zu()
    }
}

/// Mikrofon neben einem Textfeld
struct DiktatKnopf: View {
    @Binding var text: String
    @State private var geraet = Diktiergeraet()
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button { if !geraet.laeuft { geraet.text = text }; geraet.umschalten() } label: { Label(geraet.laeuft ? "Aufnahme beenden" : "Diktieren", systemImage: geraet.laeuft ? "stop.fill" : "mic.fill").font(.subheadline.weight(.semibold)).frame(minHeight: 44) }
                .foregroundStyle(geraet.laeuft ? Farbe.warnung : Farbe.akzent)
            if let f = geraet.fehler { Text(f).font(.footnote).foregroundStyle(Farbe.warnung) }
        }
        .onChange(of: geraet.text) { _, t in if geraet.laeuft { text = t } }
        .onDisappear { geraet.stopp() }
    }
}
