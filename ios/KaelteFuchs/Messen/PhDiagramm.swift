import SwiftUI

enum PhEbene: String, CaseIterable, Hashable { case temperatur = "Temperatur", isentropen = "Isentropen", dampfanteil = "Dampfanteil" }

/// Umrechnung zwischen Diagramm und Bildschirm
struct PhMass {
    let g: PhLinien.Grenzen
    let groesse: CGSize
    private let links: CGFloat = 34, unten: CGFloat = 26, rechts: CGFloat = 8, oben: CGFloat = 8
    var feld: CGRect { CGRect(x: links, y: oben, width: groesse.width - links - rechts, height: groesse.height - oben - unten) }
    func x(_ h: Double) -> CGFloat { feld.minX + CGFloat((h - g.h0) / (g.h1 - g.h0)) * feld.width }
    func y(_ p: Double) -> CGFloat { feld.maxY - CGFloat(log(p / g.p0) / log(g.p1 / g.p0)) * feld.height }
    func punkt(_ q: [Double]) -> CGPoint { CGPoint(x: x(q[0]), y: y(q[1])) }
    func h(_ x: CGFloat) -> Double { g.h0 + Double((x - feld.minX) / feld.width) * (g.h1 - g.h0) }
    func p(_ y: CGFloat) -> Double { g.p0 * exp(Double((feld.maxY - y) / feld.height) * log(g.p1 / g.p0)) }
}

struct PhBild: View {
    let n: String
    let kreis: Kreis?
    var ebenen: Set<PhEbene>
    var marke: (h: Double, p: Double)? = nil
    var fertig: ((PhLinien) -> Void)? = nil
    @State private var linien: PhLinien?
    private static var speicher: [String: PhLinien] = [:]

    var body: some View {
        Group {
            if let l = linien { Canvas { c, s in zeichne(&c, s, l) } } else { ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity) }
        }
        .accessibilityElement().accessibilityLabel("log-p-h-Diagramm \(n)")
        .task(id: n) {
            if let l = Self.speicher[n] { linien = l; fertig?(l); return }
            linien = nil
            if let l: PhLinien = try? await KernHintergrund.gemeinsam.frage("phLinien", n) { Self.speicher[n] = l; linien = l; fertig?(l) }
        }
    }

    private func zug(_ m: PhMass, _ q: [[Double]]) -> Path { var p = Path(); p.addLines(q.map(m.punkt)); return p }

    private func zeichne(_ c: inout GraphicsContext, _ s: CGSize, _ l: PhLinien) {
        let m = PhMass(g: l.grenzen, groesse: s), f = m.feld, grau = Farbe.leise
        for p in [0.5, 1, 2, 5, 10, 20, 50, 100] where p > l.grenzen.p0 * 1.05 && p < l.grenzen.p1 {
            var r = Path(); r.move(to: CGPoint(x: f.minX, y: m.y(p))); r.addLine(to: CGPoint(x: f.maxX, y: m.y(p)))
            c.stroke(r, with: .color(grau.opacity(0.3)), lineWidth: 0.6)
            c.draw(Text(zahlKnapp(p)).font(.caption2).foregroundStyle(grau), at: CGPoint(x: f.minX - 5, y: m.y(p)), anchor: .trailing)
        }
        let schritt = l.grenzen.h1 - l.grenzen.h0 > 900 ? 300.0 : 100.0
        var h = (l.grenzen.h0 / schritt).rounded(.up) * schritt
        while h < l.grenzen.h1 { c.draw(Text(zahl(h, 0)).font(.caption2).foregroundStyle(grau), at: CGPoint(x: m.x(h), y: f.maxY + 5), anchor: .top); h += schritt }
        var k = c
        k.clip(to: Path(f))
        if ebenen.contains(.dampfanteil) { for q in l.xl { k.stroke(zug(m, q.pts), with: .color(grau.opacity(0.5)), lineWidth: 0.8) } }
        if ebenen.contains(.isentropen) { for q in l.isen { k.stroke(zug(m, q.pts), with: .color(Farbe.gut.opacity(0.65)), lineWidth: 0.9) } }
        if ebenen.contains(.temperatur) {
            for q in l.iso {
                k.stroke(zug(m, q.pts), with: .color(grau.opacity(0.75)), lineWidth: 0.9)
                if Int(q.T) % 40 == 0, let e = q.pts.dropFirst(Int(Double(q.pts.count) * 0.8)).first, m.x(e[0]) < f.maxX - 30 {
                    k.draw(Text("\(zahl(q.T, 0))°").font(.caption2.weight(.semibold)).foregroundStyle(Farbe.tinte), at: CGPoint(x: m.x(e[0]) + 3, y: m.y(e[1]) - 1), anchor: .bottomLeading)
                }
            }
        }
        k.stroke(zug(m, l.glocke), with: .color(Farbe.tinte), style: StrokeStyle(lineWidth: 2.2, lineJoin: .round))
        if let r = kreis, let h1 = r.h1, let h2 = r.h2, let h2s = r.h2s, let h3 = r.h3, let h4 = r.h4, let p0 = r.p0, let pc = r.pc {
            let dick = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
            k.stroke(zug(m, [[h1, p0], [h2s, pc]]), with: .color(Farbe.gut), lineWidth: 1.5)
            k.stroke(zug(m, [[h1, p0], [h2, pc], [h3, pc]]), with: .color(Farbe.druck), style: dick)
            k.stroke(zug(m, [[h3, pc], [h4, p0]]), with: .color(grau), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            k.stroke(zug(m, [[h4, p0], [h1, p0]]), with: .color(Farbe.saug), style: dick)
            for (i, q) in [[h1, p0], [h2, pc], [h3, pc], [h4, p0]].enumerated() {
                let z = m.punkt(q)
                k.fill(Path(ellipseIn: CGRect(x: z.x - 9.5, y: z.y - 9.5, width: 19, height: 19)), with: .color(Farbe.tinte))
                k.draw(Text("\(i + 1)").font(.custom("B612-Bold", fixedSize: 12)).foregroundStyle(Color(uiColor: .systemBackground)), at: z)
            }
        }
        if let q = marke {
            var r = Path(); r.move(to: CGPoint(x: m.x(q.h), y: f.minY)); r.addLine(to: CGPoint(x: m.x(q.h), y: f.maxY)); r.move(to: CGPoint(x: f.minX, y: m.y(q.p))); r.addLine(to: CGPoint(x: f.maxX, y: m.y(q.p)))
            k.stroke(r, with: .color(Farbe.akzent), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))
            k.fill(Path(ellipseIn: CGRect(x: m.x(q.h) - 6, y: m.y(q.p) - 6, width: 12, height: 12)), with: .color(Farbe.akzent))
        }
    }
}

/// Diagramm zum Ablesen: Finger auflegen und ziehen
struct PhAnsicht: View {
    @State private var n: String
    @State private var marke: (h: Double, p: Double)?
    @State private var linien: PhLinien?
    @State private var ebenen: Set<PhEbene> = [.temperatur]
    @State private var mittel = false
    @Environment(Modell.self) private var modell
    init(start: String) { _n = State(initialValue: start.isEmpty ? Modell.gemeinsam.m.n : start) }

    var body: some View {
        let kreis: Kreis? = n == modell.m.n && modell.m.p0u != nil && modell.m.pcu != nil ? (try? modell.kern.vielleicht("kreis", modell.m, modell.luftdruck)) : nil
        let eigener = kreis?.fehler == nil ? kreis : nil
        VStack(spacing: 10) {
            GeometryReader { geo in
                PhBild(n: n, kreis: eigener, ebenen: ebenen, marke: marke) { linien = $0 }
                    .contentShape(.rect)
                    .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                        guard let l = linien else { return }
                        let m = PhMass(g: l.grenzen, groesse: geo.size)
                        let x = min(m.feld.maxX, max(m.feld.minX, v.location.x)), y = min(m.feld.maxY, max(m.feld.minY, v.location.y))
                        marke = (m.h(x), m.p(y))
                    })
            }
            .padding(6).background(Farbe.karte, in: .rect(cornerRadius: 18))
            ablesung.frame(minHeight: 62)
            HStack(spacing: 8) { ForEach(PhEbene.allCases, id: \.self) { schalter($0) }; Spacer(minLength: 0) }
            Text(eigener == nil ? "Trage unter „Messen“ beide Drücke für \(n) ein, dann erscheint hier dein Kreislauf." : "Dein Kreislauf: 1 Sauggas, 2 Heißgas, 3 Flüssigkeit, 4 nach dem Ventil. Grün: verlustfreie Verdichtung.").font(.footnote).foregroundStyle(Farbe.leise).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14).padding(.bottom, 10)
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("log-p-h-Diagramm").navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(n) { mittel = true }.font(.ziffer(16)) } }
        .sheet(isPresented: $mittel) { MittelWahl(gewaehlt: n) { n = $0; marke = nil } }
    }

    private func schalter(_ e: PhEbene) -> some View {
        let an = Binding<Bool> { ebenen.contains(e) } set: { neu in if neu { ebenen.insert(e) } else { ebenen.remove(e) } }
        return Toggle(e.rawValue, isOn: an).toggleStyle(.button).font(.subheadline.weight(.semibold)).buttonBorderShape(.capsule)
    }

    @ViewBuilder private var ablesung: some View {
        if let q = marke {
            let z: Zustand? = try? modell.kern.vielleicht("zustandPH", n, q.p, q.h)
            if let z {
                HStack(alignment: .top) {
                    wert("Druck", "\(zahl(q.p, 1)) bar abs.")
                    wert("Temperatur", "\(zahl(z.T)) °C")
                    wert("Enthalpie", "\(zahl(q.h, 0)) kJ/kg")
                    if let x = z.x { wert("Dampfanteil", "\(zahl(x * 100, 0)) %") } else if let x = z.sh { wert("Überhitzung", "\(zahl(x, 0)) K") } else if let x = z.sc { wert("Unterkühlung", "\(zahl(x, 0)) K") } else { wert("Dichte", "\(zahl(z.rho, 0)) kg/m³") }
                }
            } else { Text("Hier liegen keine Stoffwerte vor.").foregroundStyle(Farbe.leise) }
        } else { Text("Finger auflegen und ziehen, um Werte abzulesen.").foregroundStyle(Farbe.leise) }
    }
    private func wert(_ a: String, _ b: String) -> some View {
        VStack(alignment: .leading, spacing: 2) { Text(a).font(.caption).foregroundStyle(Farbe.leise); Text(b).font(.ziffer(15)).foregroundStyle(Farbe.tinte) }.lineLimit(1).minimumScaleFactor(0.6).frame(maxWidth: .infinity, alignment: .leading).accessibilityElement(children: .combine)
    }
}
