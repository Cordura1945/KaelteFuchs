import SwiftUI
import PhotosUI
import Vision

/// Liest Text auf Fotos direkt auf dem Gerät. Ein Bild verlässt das Telefon dabei nicht.
nonisolated enum Texterkennung {
    static func lies(_ bild: UIImage) async -> String {
        guard let cg = bild.verkleinertFuerText().cgImage else { return "" }
        return await Task.detached(priority: .userInitiated) {
            let r = VNRecognizeTextRequest()
            r.recognitionLevel = .accurate
            r.recognitionLanguages = ["de-DE", "en-US"]
            r.usesLanguageCorrection = false
            try? VNImageRequestHandler(cgImage: cg).perform([r])
            let t = (r.results ?? []).compactMap { o in o.topCandidates(1).first.map { (o.boundingBox, $0.string) } }.sorted { $0.0.midY > $1.0.midY }
            // Was auf gleicher Höhe steht, gehört auf Typenschildern zusammen
            var zeilen: [[(CGRect, String)]] = []
            for x in t { if let l = zeilen.last?.first, abs(l.0.midY - x.0.midY) < max(l.0.height, x.0.height) * 0.55 { zeilen[zeilen.count - 1].append(x) } else { zeilen.append([x]) } }
            return zeilen.map { $0.sorted { $0.0.minX < $1.0.minX }.map(\.1).joined(separator: "  ") }.joined(separator: "\n")
        }.value
    }
}
extension UIImage {
    /// Richtet das Bild auf und begrenzt es auf eine Größe, bei der kleine Schrift lesbar bleibt
    nonisolated func verkleinertFuerText() -> UIImage {
        let k = min(1, 3000 / max(size.width, size.height)), g = CGSize(width: size.width * k, height: size.height * k), f = UIGraphicsImageRendererFormat()
        f.scale = 1
        return UIGraphicsImageRenderer(size: g, format: f).image { _ in draw(in: CGRect(origin: .zero, size: g)) }
    }
}

struct Kamera: UIViewControllerRepresentable {
    let fertig: (UIImage) -> Void
    @Environment(\.dismiss) private var zu
    func makeUIViewController(context: Context) -> UIImagePickerController { let c = UIImagePickerController(); c.sourceType = .camera; c.delegate = context.coordinator; return c }
    func updateUIViewController(_ c: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Helfer { Helfer(self) }
    final class Helfer: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let k: Kamera
        init(_ k: Kamera) { self.k = k }
        func imagePickerController(_ p: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) { if let u = info[.originalImage] as? UIImage { k.fertig(u) }; k.zu() }
        func imagePickerControllerDidCancel(_ p: UIImagePickerController) { k.zu() }
    }
}

/// Knöpfe für Kamera und Fotoauswahl
struct BildQuelle: View {
    let fertig: (UIImage) -> Void
    @State private var kamera = false
    @State private var auswahl: PhotosPickerItem?
    var body: some View {
        HStack(spacing: 10) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) { Button { kamera = true } label: { Label("Kamera", systemImage: "camera") }.buttonStyle(.haupt) }
            PhotosPicker(selection: $auswahl, matching: .images) { Label("Fotos", systemImage: "photo.on.rectangle").font(.headline).frame(maxWidth: .infinity, minHeight: 52).foregroundStyle(Farbe.tinte).background(RoundedRectangle(cornerRadius: 16).strokeBorder(Farbe.tinte.opacity(0.55), lineWidth: 1.5)).contentShape(.rect) }.buttonStyle(.plain)
        }
        .fullScreenCover(isPresented: $kamera) { Kamera(fertig: fertig).ignoresSafeArea() }
        .onChange(of: auswahl) { _, a in Task { if let d = try? await a?.loadTransferable(type: Data.self), let u = UIImage(data: d) { fertig(u) }; auswahl = nil } }
    }
}

/// Foto auswerten: Typenschild, Reglermeldung oder Schaltplan
struct FotoAnsicht: View {
    var uebernimm: ((Typenschild) -> Void)? = nil
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(\.dismiss) private var zu
    @State private var bild: UIImage?
    @State private var text = ""
    @State private var liest = false
    @State private var formular: Anlage?

    private nonisolated struct CodeKern: Encodable { let code, hersteller, modell, text, quelle: String }

    var body: some View {
        Seite(titel: uebernimm == nil ? "Foto auswerten" : "Typenschild") {
            if bild == nil { Text(uebernimm == nil ? "Fotografiere ein Typenschild, eine Reglermeldung oder einen Schaltplan. Der Text wird auf dem Gerät gelesen, das Foto verlässt dein Telefon nicht." : "Halte das Telefon gerade vor das Schild. Spiegelung vermeiden, nah genug herangehen.").foregroundStyle(Farbe.leise) }
            if let b = bild { Image(uiImage: b).resizable().scaledToFit().frame(maxHeight: 260).clipShape(.rect(cornerRadius: 14)).frame(maxWidth: .infinity).accessibilityLabel("Aufgenommenes Foto") }
            BildQuelle { lies($0) }
            if liest { ProgressView("Text wird gelesen").frame(maxWidth: .infinity) } else if bild != nil { ergebnis }
        }
        .toolbar { if uebernimm != nil { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } } } }
        .sheet(item: $formular) { AnlageFormular(a: $0) { nav.zu(.anlagen, .anlage($0.id)) } }
        .onAppear { if bild == nil, let u = Beispiele.foto { lies(u) } }
    }
    private func lies(_ u: UIImage) {
        bild = u
        text = ""
        liest = true
        Task { text = await Texterkennung.lies(u); liest = false }
    }

    @ViewBuilder private var ergebnis: some View {
        let t: Typenschild = (try? modell.kern.frage("typenschild", text)) ?? Typenschild()
        let codes: [GefundenerCode] = (try? modell.kern.frage("codesIn", text, modell.d.codes.map { CodeKern(code: $0.code, hersteller: $0.hersteller, modell: $0.modell, text: $0.text, quelle: $0.quelle) })) ?? []
        let kz: [Kennzeichen] = (try? modell.kern.frage("kennzeichen", text)) ?? []
        let z = zeilen(t)
        if text.isEmpty { Label("Kein Text erkannt. Versuch es näher und ohne Spiegelung.", systemImage: "eye.slash").foregroundStyle(Farbe.warnung) }
        if z.count >= 2 || uebernimm != nil && !z.isEmpty {
            Ueberschrift("Typenschild")
            Karte { ErgebnisListe(zeilen: z) }
            Text("Bitte mit dem Schild vergleichen. Unlesbares bleibt leer, geraten wird nichts.").font(.footnote).foregroundStyle(Farbe.leise)
            Button(uebernimm == nil ? "Als neue Anlage anlegen" : "Übernehmen") {
                if let uebernimm { uebernimm(t) } else {
                    var a = Anlage()
                    a.name = [t.hersteller, t.modell].compactMap(\.self).joined(separator: " "); a.hersteller = t.hersteller ?? ""; a.modell = t.modell ?? ""; a.serie = t.serie ?? ""; a.baujahr = t.baujahr ?? ""; a.n = t.n ?? modell.m.n; a.kg = t.kg; a.psHD = t.psHD; a.psND = t.psND
                    formular = a
                }
            }
            .buttonStyle(.haupt).accessibilityIdentifier("foto-uebernehmen")
        }
        if uebernimm == nil {
            if !codes.isEmpty { Ueberschrift("Mögliche Fehlercodes"); Karte { ForEach(codes, id: \.self) { c in VStack(alignment: .leading, spacing: 3) { Text("\(c.code), \(c.hersteller) \(c.modell)").font(.headline); Text(c.text); Text("Quelle: \(c.quelle)").font(.footnote).foregroundStyle(Farbe.leise) } } }; Text("Gilt nur, wenn es genau dieses Gerät ist.").font(.footnote).foregroundStyle(Farbe.leise) }
            if kz.count >= 3 { Ueberschrift("Bezeichnungen im Schaltplan"); Karte { ForEach(Array(kz.enumerated()), id: \.element.id) { i, k in if i > 0 { Divider() }; HStack(alignment: .firstTextBaseline, spacing: 14) { Text(k.k).font(.ziffer(17)).foregroundStyle(Farbe.akzent).frame(width: 48, alignment: .leading); VStack(alignment: .leading, spacing: 2) { Text(k.neu).font(.subheadline); Text("Alt: \(k.alt)").font(.footnote).foregroundStyle(Farbe.leise) } } } } }
            if !text.isEmpty {
                Button("Den Fuchs dazu fragen") { modell.anhang = bild; modell.anhangText = text; nav.zu(.fuchs, .chat) }.buttonStyle(.neben)
                DisclosureGroup("Gelesener Text") { Text(text).font(.footnote.monospaced()).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading) }.font(.subheadline.weight(.semibold))
            }
        }
    }
    private func zeilen(_ t: Typenschild) -> [Zeile] {
        var z: [Zeile] = []
        func a(_ l: String, _ w: String?) { if let w { z.append(Zeile(l: l, t: w, e: "")) } }
        a("Hersteller", t.hersteller); a("Modell", t.modell); a("Seriennummer", t.serie); a("Baujahr", t.baujahr); a("Kältemittel", t.n)
        a("Füllmenge", t.kg.map { "\(zahlKnapp($0)) kg" }); a("Zulässiger Druck HD", t.psHD.map { "\(zahlKnapp($0)) bar" }); a("Zulässiger Druck ND", t.psND.map { "\(zahlKnapp($0)) bar" }); a("Spannung", t.spannung); a("Nennstrom", t.strom.map { "\(zahlKnapp($0)) A" })
        return z
    }
}

/// Fotos an einer Anlage ablegen
struct FotoBlatt: View {
    let fertig: ([String], String) -> Void
    @Environment(\.dismiss) private var zu
    @State private var bilder: [UIImage] = []
    @State private var text = ""
    var body: some View {
        NavigationStack {
            Seite(titel: "Fotos") {
                BildQuelle { bilder.append($0) }
                ForEach(Array(bilder.enumerated()), id: \.offset) { i, b in Image(uiImage: b).resizable().scaledToFit().clipShape(.rect(cornerRadius: 14)).overlay(alignment: .topTrailing) { Button { bilder.remove(at: i) } label: { Image(systemName: "xmark.circle.fill").font(.title).symbolRenderingMode(.palette).foregroundStyle(.white, .black.opacity(0.6)).padding(8) }.accessibilityLabel("Foto entfernen") } }
                TextField("Was zeigt das Foto?", text: $text, axis: .vertical).lineLimit(1...4).padding(14).background(Farbe.karte, in: .rect(cornerRadius: 14))
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } }; ToolbarItem(placement: .confirmationAction) { Button("Sichern") { sichern() }.disabled(bilder.isEmpty) } }
        }
    }
    private func sichern() {
        let ids = bilder.compactMap { b -> String? in
            let id = UUID().uuidString
            guard let d = b.verkleinert(1800).jpegData(compressionQuality: 0.8), (try? d.write(to: Ablage.bild(id), options: .atomic)) != nil else { return nil }
            return id
        }
        fertig(ids, text.trimmingCharacters(in: .whitespacesAndNewlines))
        zu()
    }
}
