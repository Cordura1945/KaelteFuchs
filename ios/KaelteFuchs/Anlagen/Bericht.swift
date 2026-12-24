import SwiftUI
import PDFKit

struct BerichtAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @State private var dabei: Set<String>?
    @State private var unterschrift: [[CGPoint]] = []
    @State private var unterschreiben = false
    @State private var pdf: BerichtDatei?
    @State private var arbeitet = false

    private nonisolated struct Bild: Encodable, Sendable { let b, h: Int; let jpeg: String }
    private nonisolated struct EintragKern: Encodable, Sendable { let art, datum: String; let text: String?; let kg: Double?; let messung: Messung?; let vermutung: [String]?; let liste: String?; let punkte: [Punkt]?; let bilder: [Bild]? }
    private nonisolated struct Auftrag: Encodable, Sendable { let L: Double; let heute, betrieb, techniker, text: String; let anlage: Anlage; let eintraege, alle: [EintragKern]; let unterschrift: [[[Double]]] }
    private nonisolated struct Ergebnis: Decodable, Sendable { let pdf, text: String }

    var body: some View {
        if let a = modell.anlage(id) {
            let e = modell.eintraege(id).filter { $0.art != "bericht" }
            let gewaehlt = dabei ?? Set(e.filter { $0.datum == modell.heute }.map(\.id))
            Form {
                Section {
                    TextField("Stichpunkte reichen: Verflüssiger gereinigt, Lüfterkondensator getauscht", text: Binding { modell.d.berichte[id] ?? "" } set: { modell.d.berichte[id] = $0 }, axis: .vertical).lineLimit(4...14).accessibilityIdentifier("arbeiten")
                    DiktatKnopf(text: Binding { modell.d.berichte[id] ?? "" } set: { modell.d.berichte[id] = $0 })
                } header: { Text("Ausgeführte Arbeiten") }
                Section {
                    if e.isEmpty { Text("Noch keine Einträge an dieser Anlage. Der Bericht enthält dann nur deinen Text.").foregroundStyle(Farbe.leise) }
                    ForEach(e) { x in
                        Button { var g = gewaehlt; if g.contains(x.id) { g.remove(x.id) } else { g.insert(x.id) }; dabei = g } label: {
                            HStack { Image(systemName: gewaehlt.contains(x.id) ? "checkmark.circle.fill" : "circle").font(.title3).foregroundStyle(gewaehlt.contains(x.id) ? Farbe.gut : Farbe.leise); Text("\(Eintrag.namen[x.art] ?? "Eintrag") vom \(Modell.datum(x.datum))").foregroundStyle(Farbe.tinte) }.frame(minHeight: 44).contentShape(.rect)
                        }
                        .buttonStyle(.plain).accessibilityAddTraits(gewaehlt.contains(x.id) ? .isSelected : [])
                    }
                } header: { Text("Das kommt mit hinein") }
                Section("Unterschrift") {
                    Button { unterschreiben = true } label: { if unterschrift.isEmpty { Label("Kunde unterschreiben lassen", systemImage: "signature").frame(minHeight: 44) } else { UnterschriftBild(striche: unterschrift).frame(height: 90) } }
                    if !unterschrift.isEmpty { Button("Unterschrift löschen", role: .destructive) { unterschrift = [] } }
                }
                if modell.d.einst.betrieb.isEmpty { Section { TextField("Betrieb", text: Binding { modell.d.einst.betrieb } set: { modell.d.einst.betrieb = $0 }); TextField("Dein Name", text: Binding { modell.d.einst.techniker } set: { modell.d.einst.techniker = $0 }) } header: { Text("Kopf des Berichts") } footer: { Text("Steht danach in den Einstellungen.") } }
                Section { Button { erstelle(a, e.filter { gewaehlt.contains($0.id) }, e) } label: { if arbeitet { ProgressView() } else { Text("PDF erstellen") } }.buttonStyle(.haupt).disabled(arbeitet).listRowInsets(EdgeInsets()).listRowBackground(Color.clear).accessibilityIdentifier("pdf") }
            }
            .navigationTitle("Arbeitsbericht").navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $unterschreiben) { UnterschriftFeld(striche: $unterschrift, kunde: a.kunde) }
            .sheet(item: $pdf) { BerichtVorschau(datei: $0) { modell.lege(Eintrag(anlage: id, art: "bericht", datum: modell.heute, text: "Arbeitsbericht als PDF erstellt.\n\n\($0.text)")); modell.d.berichte[id] = nil } }
        }
    }

    private func kern(_ x: Eintrag, bilder: Bool) -> EintragKern {
        let b = bilder ? (x.bilder ?? []).compactMap { b -> Bild? in
            guard let roh = try? Data(contentsOf: Ablage.bild(b)), let u = UIImage(data: roh), let jpeg = u.verkleinert(1200).jpegData(compressionQuality: 0.7), let k = UIImage(data: jpeg)?.cgImage, let s = String(data: jpeg, encoding: .isoLatin1) else { return nil }
            return Bild(b: k.width, h: k.height, jpeg: s)
        } : nil
        return EintragKern(art: x.art, datum: x.datum, text: x.text, kg: x.kg, messung: x.messung, vermutung: x.vermutung, liste: x.liste, punkte: x.punkte, bilder: b)
    }
    private func erstelle(_ a: Anlage, _ mit: [Eintrag], _ alle: [Eintrag]) {
        arbeitet = true
        let auftrag = Auftrag(L: modell.luftdruck, heute: modell.heute, betrieb: modell.d.einst.betrieb, techniker: modell.d.einst.techniker, text: modell.d.berichte[id] ?? "", anlage: a, eintraege: mit.reversed().map { kern($0, bilder: true) }, alle: alle.map { kern($0, bilder: false) }, unterschrift: unterschrift.map { $0.map { [Double($0.x), Double($0.y)] } })
        let name = "Arbeitsbericht \(a.name) \(modell.heute)".components(separatedBy: CharacterSet.alphanumerics.union(CharacterSet(charactersIn: " ._-")).inverted).joined()
        Task {
            do {
                let r: Ergebnis = try await KernHintergrund.gemeinsam.frage("bericht", auftrag)
                let u = URL.temporaryDirectory.appending(path: name + ".pdf")
                try r.pdf.data(using: .isoLatin1)?.write(to: u, options: .atomic)
                pdf = BerichtDatei(url: u, text: r.text)
            } catch { melder.zeige("Der Bericht ließ sich nicht erstellen") }
            arbeitet = false
        }
    }
}

struct BerichtDatei: Identifiable { let url: URL; let text: String; var id: URL { url } }

struct BerichtVorschau: View {
    let datei: BerichtDatei
    let gesichert: (BerichtDatei) -> Void
    @Environment(\.dismiss) private var zu
    @State private var vermerkt = false
    var body: some View {
        NavigationStack {
            PdfBild(url: datei.url).ignoresSafeArea(edges: .bottom)
                .navigationTitle("Vorschau").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Schließen") { zu() } }
                    ToolbarItem(placement: .confirmationAction) { ShareLink(item: datei.url) { Label("Senden", systemImage: "square.and.arrow.up") }.simultaneousGesture(TapGesture().onEnded { vermerke() }) }
                }
        }
    }
    private func vermerke() { if !vermerkt { vermerkt = true; gesichert(datei) } }
}

struct PdfBild: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PDFView { let v = PDFView(); v.autoScales = true; v.document = PDFDocument(url: url); return v }
    func updateUIView(_ v: PDFView, context: Context) {}
}

struct UnterschriftBild: View {
    let striche: [[CGPoint]]
    var body: some View {
        Canvas { c, g in
            let p = striche.flatMap(\.self)
            guard let x0 = p.map(\.x).min(), let x1 = p.map(\.x).max(), let y0 = p.map(\.y).min(), let y1 = p.map(\.y).max() else { return }
            let k = min((g.width - 8) / max(1, x1 - x0), (g.height - 8) / max(1, y1 - y0))
            for s in striche { var w = Path(); w.addLines(s.map { CGPoint(x: 4 + ($0.x - x0) * k, y: 4 + ($0.y - y0) * k) }); c.stroke(w, with: .color(Farbe.tinte), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)) }
        }
        .accessibilityLabel("Unterschrift")
    }
}

struct UnterschriftFeld: View {
    @Binding var striche: [[CGPoint]]
    let kunde: String
    @Environment(\.dismiss) private var zu
    @State private var strich: [CGPoint] = []
    var body: some View {
        NavigationStack {
            Canvas { c, _ in for s in striche + [strich] where s.count > 1 { var w = Path(); w.addLines(s); c.stroke(w, with: .color(.black), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)) } }
                .background(.white)
                .overlay(alignment: .bottom) { VStack(spacing: 6) { Rectangle().fill(.black.opacity(0.4)).frame(height: 1); Text(kunde.isEmpty ? "Unterschrift Kunde" : "Unterschrift \(kunde)").font(.subheadline).foregroundStyle(.black.opacity(0.6)) }.padding(30).allowsHitTesting(false) }
                .contentShape(.rect)
                .gesture(DragGesture(minimumDistance: 0).onChanged { strich.append($0.location) }.onEnded { _ in if strich.count > 1 { striche.append(strich) }; strich = [] })
                .accessibilityLabel("Unterschriftsfeld")
                .navigationTitle("Bitte unterschreiben").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Neu") { striche = [] } }; ToolbarItem(placement: .confirmationAction) { Button("Fertig") { zu() } } }
        }
        .preferredColorScheme(.light)
    }
}

extension UIImage {
    func verkleinert(_ kante: CGFloat) -> UIImage {
        let k = min(1, kante / max(size.width, size.height)), g = CGSize(width: (size.width * k).rounded(), height: (size.height * k).rounded()), f = UIGraphicsImageRendererFormat()
        f.scale = 1
        f.opaque = true
        return UIGraphicsImageRenderer(size: g, format: f).image { _ in draw(in: CGRect(origin: .zero, size: g)) }
    }
}
