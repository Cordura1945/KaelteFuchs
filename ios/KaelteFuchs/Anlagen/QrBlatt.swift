import SwiftUI
import CoreImage.CIFilterBuiltins

/// Aufkleber für die Anlage: Die Kamera dieses iPhones öffnet damit die Historie
struct QrBlatt: View {
    let a: Anlage
    @Environment(\.dismiss) private var zu

    static func adresse(_ a: Anlage) -> String { "kaeltefuchs://anlage/\(a.id)" }
    static func bild(_ text: String) -> UIImage? {
        let f = CIFilter.qrCodeGenerator()
        f.message = Data(text.utf8)
        f.correctionLevel = "M"
        guard let o = f.outputImage?.transformed(by: CGAffineTransform(scaleX: 14, y: 14)), let c = CIContext().createCGImage(o, from: o.extent) else { return nil }
        return UIImage(cgImage: c)
    }

    var body: some View {
        NavigationStack {
            Seite(titel: "QR-Code") {
                if let b = Self.bild(Self.adresse(a)) {
                    let bild = Image(uiImage: b)
                    VStack(spacing: 14) {
                        bild.interpolation(.none).resizable().scaledToFit().frame(maxWidth: 240).accessibilityLabel("QR-Code für \(a.name)")
                        Text(a.name).font(.abschnitt).foregroundStyle(.black).multilineTextAlignment(.center)
                    }
                    .padding(24).frame(maxWidth: .infinity).background(.white, in: .rect(cornerRadius: 16))
                    ShareLink(item: bild, preview: SharePreview("QR-Code \(a.name)", image: bild)) { Text("Teilen oder drucken").frame(maxWidth: .infinity) }.buttonStyle(.haupt)
                    Text("Als Aufkleber an die Anlage kleben. Die Kamera dieses iPhones öffnet damit direkt die Historie. Andere Geräte haben deine Daten nicht.").font(.subheadline).foregroundStyle(Farbe.leise)
                }
            }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { zu() } } }
        }
    }
}
