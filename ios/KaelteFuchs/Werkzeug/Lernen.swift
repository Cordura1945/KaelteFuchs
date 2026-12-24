import SwiftUI

// MARK: Prüfungsfragen
struct QuizWahl: View {
    @Environment(Modell.self) private var modell
    private let stufen = [(1, "Azubi", "Grundlagen, Sicherheit, erste Fehlerbilder"), (2, "Geselle", "Fehlersuche, Recht, Wärmepumpe"), (3, "Meister", "Thermodynamik, Regelung, Betreiberpflichten")]
    var body: some View {
        List {
            Section { ForEach(stufen, id: \.0) { s, n, t in
                let alle = modell.wissen.quiz.filter { $0.s == s }, sicher = alle.filter { (modell.d.lernen.fragen[$0.f] ?? 0) >= 2 }.count
                NavigationLink(value: Ziel.quiz(s)) { VStack(alignment: .leading, spacing: 8) { Reihe(titel: n, unter: t); ProgressView(value: Double(sicher), total: Double(max(1, alle.count))).tint(Farbe.gut); Text("\(sicher) von \(alle.count) Fragen sitzen").font(.footnote).foregroundStyle(Farbe.leise) }.padding(.vertical, 4) }.accessibilityIdentifier("quiz-\(s)")
            } } footer: { Text("Eine Frage sitzt, wenn du sie zweimal nacheinander richtig beantwortest. Falsche kommen früher wieder.") }
        }
        .navigationTitle("Prüfungsfragen")
    }
}

struct QuizAnsicht: View {
    let stufe: Int
    @Environment(Modell.self) private var modell
    @Environment(\.dismiss) private var zurueck
    @State private var runde: [(frage: Wissen.Frage, folge: [Int])] = []
    @State private var nr = 0
    @State private var gewaehlt: Int?
    @State private var richtig = 0

    var body: some View {
        Seite(titel: nr < runde.count ? "Frage \(nr + 1) von \(runde.count)" : "Ergebnis") {
            if runde.isEmpty { ProgressView() } else if nr < runde.count { frage(runde[nr]) } else { ende }
        }
        .onAppear { if runde.isEmpty { neu() } }
        .sensoryFeedback(trigger: gewaehlt) { _, neu in neu == nil ? nil : neu == 0 ? .success : .error }
    }
    /// Unsichere Fragen zuerst, innerhalb gleicher Sicherheit zufällig
    private func neu() {
        let l = modell.d.lernen.fragen
        runde = modell.wissen.quiz.filter { $0.s == stufe }.shuffled().sorted { (l[$0.f] ?? 0) < (l[$1.f] ?? 0) }.prefix(10).shuffled().map { ($0, [0, 1, 2].shuffled()) }
        nr = 0
        richtig = 0
        gewaehlt = nil
    }
    @ViewBuilder private func frage(_ x: (frage: Wissen.Frage, folge: [Int])) -> some View {
        ProgressView(value: Double(nr), total: Double(runde.count)).tint(Farbe.akzent)
        Text(x.frage.th).font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.leise)
        Text(x.frage.f).font(.titel).foregroundStyle(Farbe.tinte)
        ForEach(x.folge, id: \.self) { i in
            Button { antworte(i, x.frage) } label: {
                HStack {
                    Text(x.frage.a[i]).font(.headline).multilineTextAlignment(.leading)
                    Spacer()
                    if gewaehlt != nil, i == 0 { Image(systemName: "checkmark.circle.fill").foregroundStyle(Farbe.gut) } else if gewaehlt == i { Image(systemName: "xmark.circle.fill").foregroundStyle(Farbe.warnung) }
                }
                .foregroundStyle(Farbe.tinte).padding(.horizontal, 18).padding(.vertical, 12).frame(maxWidth: .infinity, minHeight: 64)
                .background(Farbe.karte, in: .rect(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(gewaehlt == nil ? .clear : i == 0 ? Farbe.gut : gewaehlt == i ? Farbe.warnung : .clear, lineWidth: 2.5))
                .contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityIdentifier("option-\(i)")
        }
        if let g = gewaehlt {
            Text("\(Text(g == 0 ? "Richtig. " : "Nicht ganz. ").bold())\(Text(x.frage.e))").padding(.top, 4)
            Button(nr + 1 < runde.count ? "Weiter" : "Zum Ergebnis") { nr += 1; gewaehlt = nil }.buttonStyle(.haupt).accessibilityIdentifier("weiter")
        }
    }
    private func antworte(_ i: Int, _ f: Wissen.Frage) {
        guard gewaehlt == nil else { return }
        gewaehlt = i
        modell.d.lernen.fragenN += 1
        if i == 0 { richtig += 1; modell.d.lernen.fragenOk += 1; modell.d.lernen.fragen[f.f, default: 0] += 1 } else { modell.d.lernen.fragen[f.f] = 0 }
    }
    @ViewBuilder private var ende: some View {
        Text("\(richtig) von \(runde.count) richtig").font(.ziffer(34, .largeTitle)).foregroundStyle(Farbe.tinte)
        Text(richtig == runde.count ? "Alles gewusst. Die nächste Runde bringt neue Fragen." : "Die falschen Fragen kommen in der nächsten Runde wieder.")
        Button("Noch eine Runde") { neu() }.buttonStyle(.haupt)
        Button("Fertig") { zurueck() }.buttonStyle(.neben)
    }
}

// MARK: Rechentrainer
struct TrainerAnsicht: View {
    @Environment(Modell.self) private var modell
    @State private var art: AufgabenArt?
    @State private var aufgabe: Aufgabe?
    @State private var loesung: Double?
    @State private var fertig = false
    @State private var folge: ZifferFolge?
    var body: some View {
        Group {
            if let a = aufgabe { Seite(titel: a.name) { stelle(a) } } else {
                let l: [AufgabenArt] = (try? modell.kern.frage("aufgaben")) ?? []
                List {
                    ForEach([1, 2, 3], id: \.self) { s in Section(["", "Azubi", "Geselle", "Meister"][s]) { ForEach(l.filter { $0.stufe == s }) { x in Button { art = x; neu() } label: { HStack { Reihe(titel: x.name); Spacer(); Image(systemName: "chevron.right").foregroundStyle(Farbe.leise) }.contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("aufgabe-\(x.id)") } } }
                    Section {} footer: { Text("Jede Aufgabe bekommt neue Zahlen. Gerechnet wird mit denselben Funktionen wie in den Werkzeugen.") }
                }
                .navigationTitle("Rechentrainer")
            }
        }
        .ziffern($folge)
    }
    private func neu() {
        guard let art else { return }
        aufgabe = try? modell.kern.frage("aufgabe", art.id, Int.random(in: 1...999_999_999))
        loesung = nil
        fertig = false
    }
    @ViewBuilder private func stelle(_ a: Aufgabe) -> some View {
        let richtig = loesung.map { abs($0 - a.l) <= a.tol } ?? false
        Text(a.frage).font(.title3).lineSpacing(4)
        Button { if !fertig { folge = ZifferFolge(felder: [ZifferFeld(id: "l", titel: "Deine Lösung", einheit: a.e, wert: loesung) { loesung = $0 }]) } } label: {
            HStack { Text("Deine Lösung").foregroundStyle(Farbe.tinte); Spacer(); Text(loesung.map { "\(zahlKnapp($0)) \(a.e)" } ?? "eingeben").font(loesung == nil ? .headline : .ziffer(24)).foregroundStyle(Farbe.akzent) }.padding(16).frame(minHeight: 64).background(Farbe.karte, in: .rect(cornerRadius: 16)).contentShape(.rect)
        }
        .buttonStyle(.plain).accessibilityIdentifier("loesung")
        if fertig {
            Karte { Label(loesung == nil ? "Lösung" : richtig ? "Richtig" : "Noch nicht", systemImage: loesung == nil ? "lightbulb" : richtig ? "checkmark.circle.fill" : "xmark.circle.fill").font(.headline).foregroundStyle(loesung == nil ? Farbe.tinte : richtig ? Farbe.gut : Farbe.warnung); Text(a.lt).font(.ziffer(28, .title)).foregroundStyle(Farbe.tinte) }
            Ueberschrift("Lösungsweg")
            ForEach(Array(a.w.enumerated()), id: \.offset) { i, s in AufzaehlungsPunkt(text: s, zeichen: "\(i + 1).circle.fill") }
            Button("Nächste Aufgabe") { neu() }.buttonStyle(.haupt).padding(.top, 6)
        } else {
            Button("Prüfen") { fertig = true; modell.d.lernen.rechnenN += 1; if richtig { modell.d.lernen.rechnenOk += 1 } }.buttonStyle(.haupt).disabled(loesung == nil).accessibilityIdentifier("pruefen")
            Button("Lösungsweg zeigen") { fertig = true; loesung = nil }.buttonStyle(.neben)
        }
        Button("Andere Aufgabe wählen") { aufgabe = nil }.frame(maxWidth: .infinity, minHeight: 44)
    }
}

// MARK: Störungssimulator
struct SimulatorAnsicht: View {
    @Environment(Modell.self) private var modell
    @State private var fall: Fall?
    @State private var offen: [String] = []
    @State private var tipp: String?
    @State private var wahl = false
    @State private var laedt = false
    private let orte: [(String, CGFloat, CGFloat)] = [("se", 105, 17), ("sa", 295, 17), ("pc", 340, 128), ("tH", 340, 176), ("strom", 262, 250), ("p0", 340, 318), ("tS", 340, 366), ("tF", 60, 112), ("trockner", 60, 199), ("glas", 60, 245), ("eis", 200, 420), ("qe", 105, 484), ("qa", 295, 484)]

    var body: some View {
        Seite(titel: "Störungssimulator") {
            if let f = fall { if let t = tipp { loesung(f, t) } else { laeuft(f) } } else {
                Text("Finde den versteckten Fehler").font(.titel).foregroundStyle(Farbe.tinte)
                Text("Ein Rechenmodell erzeugt eine Anlage mit einer Störung. Du entscheidest, was du misst, und legst dich dann fest. Je weniger Messungen, desto besser.")
                Button("Deutlicher Fehler") { neu(false) }.buttonStyle(.haupt).disabled(laedt).accessibilityIdentifier("fall-leicht")
                Button("Schleichender Fehler") { neu(true) }.buttonStyle(.neben).disabled(laedt)
                if laedt { ProgressView().frame(maxWidth: .infinity) }
                Text("Vereinfachtes Modell für stationären Betrieb. Echte Anlagen streuen stärker.").font(.footnote).foregroundStyle(Farbe.leise)
            }
        }
        .id("\(fall?.seed ?? 0) \(tipp != nil)")
    }
    private func neu(_ schwer: Bool) {
        laedt = true
        let seed = ProcessInfo.processInfo.arguments.contains("-fest") ? 7 : Int.random(in: 1...999_999_999)
        Task {
            let f: Fall? = try? await KernHintergrund.gemeinsam.frage("fall", seed, schwer)
            fall = f
            offen = []
            tipp = nil
            laedt = false
        }
    }
    private func bild(_ f: Fall, _ aktiv: Bool) -> some View {
        Schaubild(punkte: orte.filter { f.namen[$0.0] != nil }.map { id, x, y in .init(id: id, name: f.namen[id] ?? "", text: offen.contains(id) ? f.werte[id] ?? "" : f.namen[id] ?? "", x: x, y: y, offen: offen.contains(id)) }) { id in if aktiv, !offen.contains(id) { withAnimation { offen.append(id) } } }
    }
    @ViewBuilder private func stand(_ f: Fall) -> some View {
        let z: [[String]] = (try? modell.kern.frage("fallStand", f, offen)) ?? []
        if !z.isEmpty { Karte { ErgebnisListe(zeilen: z.map { Zeile(l: $0[0], t: $0[1], e: "", haupt: $0[0].hasPrefix("Über") || $0[0].hasPrefix("Unter")) }) } }
    }
    @ViewBuilder private func laeuft(_ f: Fall) -> some View {
        Text("\(f.anlage) mit \(f.n)").font(.titel).foregroundStyle(Farbe.tinte)
        Text("„\(f.klage)“").font(.body.italic())
        Text(offen.isEmpty ? "Tippe auf einen Messpunkt." : offen.count == 1 ? "Eine Messung." : "\(offen.count) Messungen.").font(.subheadline).foregroundStyle(Farbe.leise)
        bild(f, true)
        Umbruch { ForEach(["raum", "still"], id: \.self) { k in
            Button(offen.contains(k) ? "\(f.namen[k] ?? ""): \(f.werte[k] ?? "")" : f.namen[k] ?? "") { if !offen.contains(k) { offen.append(k) } }.font(.subheadline.weight(.semibold)).padding(.horizontal, 14).frame(minHeight: 44).overlay(Capsule().strokeBorder(Farbe.tinte.opacity(0.4), lineWidth: 1.2)).buttonStyle(.plain).foregroundStyle(Farbe.tinte)
        } }
        stand(f)
        Button("Festlegen") { wahl = true }.buttonStyle(.haupt).accessibilityIdentifier("festlegen")
        Button("Anderer Fall") { fall = nil }.buttonStyle(.neben)
            .sheet(isPresented: $wahl) {
                NavigationStack {
                    List(f.auswahl) { w in Button { tipp = w.id; modell.d.lernen.faelleN += 1; if w.id == f.fehler { modell.d.lernen.faelleOk += 1 }; wahl = false } label: { Text(w.name).foregroundStyle(Farbe.tinte).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(.rect) }.buttonStyle(.plain).accessibilityIdentifier("ursache-\(w.id)") }
                        .navigationTitle("Was ist die Ursache?").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Zurück") { wahl = false } } }
                }
            }
    }
    @ViewBuilder private func loesung(_ f: Fall, _ t: String) -> some View {
        if let l: FallLoesung = try? modell.kern.frage("fallLoesung", f, t) {
            Label(l.richtig ? "Richtig erkannt" : "Es war etwas anderes", systemImage: l.richtig ? "checkmark.circle.fill" : "xmark.circle.fill").font(.titel).foregroundStyle(l.richtig ? Farbe.gut : Farbe.warnung)
            Text(l.richtig ? "\(l.name). Du hast \(offen.count == 1 ? "eine Messung" : "\(offen.count) Messungen") gebraucht." : "\(l.name), nicht „\(l.getippt)“.").font(.headline)
            Text(l.warum)
            if !l.dafuer.isEmpty { Karte { Text("Das hat dafür gesprochen").font(.headline); ForEach(l.dafuer, id: \.self) { AufzaehlungsPunkt(text: $0, zeichen: "plus", farbe: Farbe.gut) } } }
            Karte { Text("So bestätigst du es an der Anlage").font(.headline); Text(l.best) }
            bild(f, false)
            stand(f)
            Button("Nächster Fall") { neu(f.schwer) }.buttonStyle(.haupt)
            Button("Fertig") { fall = nil; tipp = nil }.buttonStyle(.neben)
        }
    }
}
