import SwiftUI

// Marke: Nachtblau, Fuchsorange, Eisblau.
// Farbe ist Information: Blau = Saugseite, Rot = Druckseite, Grün = in Ordnung, Gelb-Schwarz = Gefahr, Orange = hier geht es weiter.

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
    /// sonne gilt bei erhöhtem Kontrast, also auch im Sonnenmodus der App
    init(hell: UInt32, dunkel: UInt32, sonne: UInt32? = nil) {
        self.init(uiColor: UIColor { t in
            if t.userInterfaceStyle == .dark { return UIColor(Color(hex: dunkel)) }
            return UIColor(Color(hex: t.accessibilityContrast == .high ? sonne ?? hell : hell))
        })
    }
}

enum Farbe {
    static let nacht = Color(hex: 0x12293E)
    static let nachtTief = Color(hex: 0x0A1722)
    static let fuchs = Color(hex: 0xF5A54C)
    static let eis = Color(hex: 0x74B9D3)
    static let tinte = Color(hell: 0x12293E, dunkel: 0xEFF5F9, sonne: 0x000000)
    /// Nebentext. Dunkler als das Grau von iOS, damit er auch im Maschinenraum und draußen lesbar bleibt.
    static let leise = Color(hell: 0x55626E, dunkel: 0xA7B2BC, sonne: 0x26313B)
    static let akzent = Color(hell: 0x9A4F07, dunkel: 0xF5A54C, sonne: 0x6B3400)
    static let saug = Color(hell: 0x1160B8, dunkel: 0x1A67C4, sonne: 0x003A94)
    static let saugTief = Color(hell: 0x0C4688, dunkel: 0x0F4180, sonne: 0x00245E)
    static let druck = Color(hell: 0xC22F25, dunkel: 0xC4352B, sonne: 0xA30D08)
    static let druckTief = Color(hell: 0x93201A, dunkel: 0x8A211A, sonne: 0x6E0400)
    static let saugText = Color(hell: 0x0C4F9C, dunkel: 0x7FB4F5)
    static let druckText = Color(hell: 0xA6231B, dunkel: 0xFF9188)
    static let gut = Color(hell: 0x0B7A4B, dunkel: 0x3CCB8C, sonne: 0x005C36)
    static let warnung = Color(hell: 0xA3341F, dunkel: 0xFFA28F, sonne: 0x7E1400)
    static let gefahr = Color(hex: 0xFFC400)
    static let flaeche = Color(hell: 0xE9EFF3, dunkel: 0x13283A)
    static let karte = Color(uiColor: .secondarySystemGroupedBackground)
}

extension Font {
    /// B612 wurde für Cockpit-Anzeigen entworfen: eindeutige Ziffern, gleich breit.
    static func ziffer(_ groesse: CGFloat, _ stil: Font.TextStyle = .body) -> Font { .custom("B612-Bold", size: groesse, relativeTo: stil) }
    static let titel = Font.custom("B612-Bold", size: 26, relativeTo: .title)
    static let abschnitt = Font.custom("B612-Bold", size: 19, relativeTo: .title3)
}

/// Zahl mit Komma und echtem Minuszeichen
func zahl(_ v: Double?, _ stellen: Int = 1) -> String {
    guard let v, v.isFinite else { return "–" }
    let grenze = 0.5 / pow(10, Double(stellen))
    let w = abs(v) < grenze ? 0 : v
    return w.formatted(.number.precision(.fractionLength(stellen)).locale(Locale(identifier: "de_DE"))).replacingOccurrences(of: "-", with: "−")
}
/// So viele Nachkommastellen wie nötig, höchstens vier
func zahlKnapp(_ v: Double?) -> String {
    guard let v, v.isFinite else { return "" }
    return v.formatted(.number.precision(.fractionLength(0...4)).locale(Locale(identifier: "de_DE"))).replacingOccurrences(of: "-", with: "−")
}

struct HauptKnopf: ButtonStyle {
    @Environment(\.isEnabled) private var an
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 14)
            .background(Farbe.fuchs.opacity(an ? 1 : 0.45), in: .rect(cornerRadius: 16))
            .foregroundStyle(Farbe.nacht)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(.rect)
    }
}

struct NebenKnopf: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 12)
            .foregroundStyle(Farbe.tinte)
            .background(RoundedRectangle(cornerRadius: 16).strokeBorder(Farbe.tinte.opacity(0.55), lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(.rect)
    }
}

extension ButtonStyle where Self == HauptKnopf { static var haupt: HauptKnopf { HauptKnopf() } }
extension ButtonStyle where Self == NebenKnopf { static var neben: NebenKnopf { NebenKnopf() } }

/// Zeile mit Titel und Erklärung
struct Reihe: View {
    let titel: String
    var unter: String = ""
    var zeichen: String? = nil
    var body: some View {
        HStack(spacing: 14) {
            if let zeichen { Image(systemName: zeichen).font(.title3).foregroundStyle(Farbe.akzent).frame(width: 30) }
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                if !unter.isEmpty { Text(unter).font(.subheadline).foregroundStyle(Farbe.leise) }
            }
            .multilineTextAlignment(.leading)
        }
        .frame(minHeight: 44)
        .padding(.vertical, 2)
    }
}

struct Gefahr: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill").font(.title3)
            Text(text).font(.subheadline.weight(.medium)).frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(.black)
        .padding(14)
        .background(Farbe.gefahr, in: .rect(cornerRadius: 14))
        .overlay(alignment: .leading) { Rectangle().fill(.black).frame(width: 5) }
        .clipShape(.rect(cornerRadius: 14))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Achtung. " + text)
    }
}

struct Karte<Inhalt: View>: View {
    @ViewBuilder var inhalt: Inhalt
    var body: some View {
        VStack(alignment: .leading, spacing: 10) { inhalt }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Farbe.karte, in: .rect(cornerRadius: 18))
    }
}

struct Ueberschrift: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View { Text(text).font(.abschnitt).foregroundStyle(Farbe.tinte).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10).accessibilityAddTraits(.isHeader) }
}

/// Ergebniszeilen des Rechenkerns: Hauptwerte groß, Rest als Liste
struct ErgebnisListe: View {
    let zeilen: [Zeile]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(zeilen.enumerated()), id: \.offset) { i, z in
                if i > 0 { Divider() }
                let lang = z.e.isEmpty && z.t.count > 16
                Group {
                    if lang {
                        VStack(alignment: .leading, spacing: 3) { beschriftung(z); wert(z).frame(maxWidth: .infinity, alignment: .leading) }
                    } else {
                        HStack(alignment: .firstTextBaseline) { beschriftung(z); Spacer(minLength: 12); wert(z).multilineTextAlignment(.trailing) }
                    }
                }
                .padding(.vertical, z.haupt == true ? 12 : 9)
                .accessibilityElement(children: .combine)
            }
        }
    }
    private func beschriftung(_ z: Zeile) -> some View { Text(z.l).font(z.haupt == true ? .body.weight(.semibold) : .subheadline).foregroundStyle(z.haupt == true ? Farbe.tinte : Farbe.leise) }
    private func wert(_ z: Zeile) -> some View {
        let farbe: Color = z.s == "warn" ? Farbe.warnung : z.s == "ok" ? Farbe.gut : Farbe.tinte
        let istText = z.e.isEmpty && z.t.count > 16
        return Text("\(Text(z.t).font(istText ? .body.weight(.semibold) : .ziffer(z.haupt == true ? 24 : 17)))\(Text(z.e.isEmpty ? "" : " " + z.e).font(.subheadline))").foregroundStyle(farbe)
    }
}

/// Kurze Rückmeldung am oberen Rand
@Observable final class Melder {
    var text: String?
    @ObservationIgnored private var lauf: Task<Void, Never>?
    func zeige(_ t: String) {
        text = t
        lauf?.cancel()
        lauf = Task { try? await Task.sleep(for: .seconds(2.6)); if !Task.isCancelled { text = nil } }
    }
}

struct MelderAnsicht: ViewModifier {
    @Environment(Melder.self) private var melder
    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let t = melder.text {
                Text(t).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 18).padding(.vertical, 12)
                    .background(Farbe.nacht, in: .capsule).overlay(Capsule().strokeBorder(.white.opacity(0.25)))
                    .padding(.top, 62).padding(.horizontal, 20)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .accessibilityAddTraits(.isStaticText)
            }
        }
        .animation(.snappy, value: melder.text)
    }
}

/// Scrollseite mit einheitlichem Rand
struct Seite<Inhalt: View>: View {
    let titel: String
    var gross = false
    @ViewBuilder var inhalt: Inhalt
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) { inhalt }
                .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 32)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(titel)
        .navigationBarTitleDisplayMode(gross ? .large : .inline)
    }
}

struct AufzaehlungsPunkt: View {
    let text: String
    var zeichen = "circle.fill"
    var farbe: Color = Farbe.akzent
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: zeichen).font(zeichen == "circle.fill" ? .system(size: 7) : .subheadline.weight(.bold)).foregroundStyle(farbe).frame(width: 16)
            Text(text).frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Auswahl mit großen Tippflächen
struct Auswahl<W: Hashable>: View {
    let optionen: [(W, String)]
    let gewaehlt: W?
    let tippe: (W) -> Void
    var body: some View {
        Umbruch(abstand: 8) {
            ForEach(optionen, id: \.0) { w, t in
                Button { tippe(w) } label: {
                    Text(t).font(.subheadline.weight(.semibold)).padding(.horizontal, 14).frame(minHeight: 44)
                        .foregroundStyle(gewaehlt == w ? Color(uiColor: .systemBackground) : Farbe.tinte)
                        .background(gewaehlt == w ? AnyShapeStyle(Farbe.tinte) : AnyShapeStyle(.clear), in: .capsule)
                        .overlay(Capsule().strokeBorder(Farbe.tinte.opacity(0.4), lineWidth: 1.2))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(gewaehlt == w ? .isSelected : [])
            }
        }
    }
}

/// Ordnet Elemente zeilenweise an und bricht um
struct Umbruch: Layout {
    var abstand: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let r = rechne(proposal.width ?? .infinity, subviews)
        return CGSize(width: proposal.width ?? r.breite, height: r.hoehe)
    }
    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (i, p) in rechne(b.width, subviews).punkte.enumerated() { subviews[i].place(at: CGPoint(x: b.minX + p.x, y: b.minY + p.y), proposal: ProposedViewSize(width: min(b.width, subviews[i].sizeThatFits(.unspecified).width), height: nil)) }
    }
    private func rechne(_ breite: CGFloat, _ s: Subviews) -> (punkte: [CGPoint], breite: CGFloat, hoehe: CGFloat) {
        var x: CGFloat = 0, y: CGFloat = 0, h: CGFloat = 0, w: CGFloat = 0, p: [CGPoint] = []
        for v in s {
            let ideal = v.sizeThatFits(.unspecified)
            let g = ideal.width > breite ? v.sizeThatFits(ProposedViewSize(width: breite, height: nil)) : ideal
            if x > 0, x + g.width > breite { x = 0; y += h + abstand; h = 0 }
            p.append(CGPoint(x: x, y: y))
            x += g.width + abstand
            h = max(h, g.height)
            w = max(w, x - abstand)
        }
        return (p, w, y + h)
    }
}
