import SwiftUI

/// Ein Zahlenfeld, das mit der großen Tastatur ausgefüllt wird
struct ZifferFeld: Identifiable {
    let id: String
    let titel: String
    var einheit = ""
    var hinweis = ""
    var wert: Double? = nil
    var min: Double? = nil
    var max: Double? = nil
    var druck = false
    let setze: (Double?) -> Void
}

/// Mehrere Felder nacheinander: „Weiter" springt zum nächsten
struct ZifferFolge: Identifiable {
    let id = UUID()
    let felder: [ZifferFeld]
    var start = 0
}

/// Große Tasten mit Komma und Vorzeichen, auch mit Handschuhen bedienbar
struct ZifferBlatt: View {
    let folge: ZifferFolge
    @Environment(\.dismiss) private var schliessen
    @Environment(Modell.self) private var modell
    @State private var index = 0
    @State private var text = ""
    @State private var frisch = true
    @State private var negativ = false
    @State private var fehler = ""
    @State private var tipp = 0

    private var feld: ZifferFeld { folge.felder[index] }
    private var psi: Bool { feld.druck && modell.d.einst.psi }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(feld.titel).font(.abschnitt).foregroundStyle(Farbe.tinte)
                Spacer()
                if feld.druck {
                    Button(psi ? "psi" : "bar") { modell.d.einst.psi.toggle(); lade() }
                        .font(.subheadline.weight(.bold)).buttonStyle(.bordered).tint(Farbe.akzent)
                        .accessibilityLabel(psi ? "Einheit psi, auf bar wechseln" : "Einheit bar, auf psi wechseln")
                }
                Button { schliessen() } label: { Image(systemName: "xmark").font(.headline).frame(width: 44, height: 36) }
                    .foregroundStyle(Farbe.leise).accessibilityLabel("Schließen").accessibilityIdentifier("taste-zu")
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(text.isEmpty ? "0" : text.replacingOccurrences(of: "-", with: "−"))
                    .font(.ziffer(40, .largeTitle)).foregroundStyle(text.isEmpty || frisch ? Farbe.tinte.opacity(0.45) : Farbe.tinte)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .accessibilityIdentifier("eingabe")
                Text(psi ? "psi" : feld.einheit).font(.title3).foregroundStyle(Farbe.leise)
                Spacer()
            }
            Text(fehler.isEmpty ? feld.hinweis : fehler)
                .font(.footnote).foregroundStyle(fehler.isEmpty ? AnyShapeStyle(Farbe.leise) : AnyShapeStyle(Farbe.warnung))
                .frame(maxWidth: .infinity, minHeight: 18, alignment: .leading)
            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                GridRow { taste("7"); taste("8"); taste("9"); zeichen("delete.left", "Löschen", "weg") { loesche() } }
                GridRow { taste("4"); taste("5"); taste("6"); zeichen("plus.forwardslash.minus", "Vorzeichen", "vz") { vorzeichen() } }
                GridRow { taste("1"); taste("2"); taste("3"); taste(",") }
                GridRow {
                    taste("0")
                    Button("Leeren") { text = ""; frisch = false; fehler = "" }.buttonStyle(Taste()).font(.headline).accessibilityIdentifier("taste-leer")
                    Button { fertig() } label: { Text(index + 1 < folge.felder.count ? "Weiter" : "Fertig").frame(maxWidth: .infinity) }
                        .buttonStyle(HauptKnopf()).gridCellColumns(2).accessibilityIdentifier("taste-fertig")
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 8)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .presentationDetents([.height(430)])
        .presentationDragIndicator(.hidden)
        .presentationBackgroundInteraction(.enabled)
        .presentationBackground(Color(uiColor: .systemBackground))
        .sensoryFeedback(.impact(weight: .light), trigger: tipp)
        .onAppear { index = folge.start; lade() }
    }

    private struct Taste: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label.frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(Farbe.tinte)
                .background(configuration.isPressed ? Farbe.eis.opacity(0.5) : Farbe.flaeche, in: .rect(cornerRadius: 14))
                .contentShape(.rect)
        }
    }
    private func taste(_ z: String) -> some View {
        Button(z) { tippe(z) }.buttonStyle(Taste()).font(.ziffer(26, .title2)).accessibilityLabel(z == "," ? "Komma" : z).accessibilityIdentifier("taste-\(z)")
    }
    private func zeichen(_ bild: String, _ name: String, _ id: String, _ f: @escaping () -> Void) -> some View {
        Button { tipp += 1; f() } label: { Image(systemName: bild).font(.title2) }.buttonStyle(Taste()).accessibilityLabel(name).accessibilityIdentifier("taste-\(id)")
    }

    private func lade() {
        let w = feld.wert.map { psi ? $0 / 0.0689475729 : $0 }
        text = w.map { zahlKnapp((($0 * 1000).rounded() / 1000)).replacingOccurrences(of: ".", with: "").replacingOccurrences(of: "−", with: "-") } ?? ""
        frisch = true
        negativ = false
        fehler = ""
    }
    private func tippe(_ z: String) {
        tipp += 1
        fehler = ""
        if frisch { text = negativ ? "-" : ""; frisch = false }
        if z == "," {
            if text.contains(",") { return }
            if text.isEmpty || text == "-" { text += "0" }
        }
        if text == "0", z != "," { text = "" }
        if text.count < 9 { text += z }
    }
    private func vorzeichen() {
        text = text.hasPrefix("-") ? String(text.dropFirst()) : "-" + text
        negativ = text.hasPrefix("-")
        if text == "-" { frisch = false }
    }
    private func loesche() {
        fehler = ""
        if frisch { text = ""; frisch = false } else if !text.isEmpty { text.removeLast() }
    }
    private func fertig() {
        tipp += 1
        var v = Double(text.replacingOccurrences(of: ",", with: "."))
        if psi, let x = v { v = (x * 0.0689475729 * 1000).rounded() / 1000 }
        if let v {
            if let u = feld.min, v < u { fehler = "Mindestens \(zahlKnapp(u)) \(feld.einheit)"; return }
            if let o = feld.max, v > o { fehler = "Höchstens \(zahlKnapp(o)) \(feld.einheit)"; return }
        }
        feld.setze(v)
        if index + 1 < folge.felder.count { index += 1; lade() } else { schliessen() }
    }
}

extension View {
    func ziffern(_ folge: Binding<ZifferFolge?>) -> some View { sheet(item: folge) { ZifferBlatt(folge: $0) } }
}
