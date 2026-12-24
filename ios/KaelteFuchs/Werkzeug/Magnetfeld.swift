import SwiftUI
import CoreMotion
import AudioToolbox

/// Liest den Magnetsensor. Was die Werte bedeuten, entscheidet der Rechenkern.
@Observable final class Magnetsensor {
    nonisolated struct Stand: Codable, Equatable, Sendable { var art = "wartet"; var wechsel: Double?; var gleich: Double?; var rate: Double?; var taugt: Bool? }
    nonisolated struct Vorgabe: Encodable, Sendable { let schwelle: Double; let gesamt: Double? }
    private(set) var stand = Stand()
    private(set) var fehlt = false
    var schwelle = 8.0
    var ton = true
    @ObservationIgnored private let sensor = CMMotionManager()
    @ObservationIgnored private var proben: [[Double]] = []
    @ObservationIgnored private var spitzen: [(Date, Stand)] = []
    @ObservationIgnored private var stumm = Date.distantPast
    @ObservationIgnored private var zaehler = 0
    @ObservationIgnored private var spiel: Task<Void, Never>?

    func start() {
        #if DEBUG
        if let a = Beispiele.wert("-magnet") { return spiele(a) }
        #endif
        guard sensor.isMagnetometerAvailable else { fehlt = true; return }
        sensor.magnetometerUpdateInterval = 0.01
        sensor.startMagnetometerUpdates(to: .main) { [weak self] d, _ in
            guard let d else { return }
            let p = [d.timestamp, d.magneticField.x, d.magneticField.y, d.magneticField.z]
            MainActor.assumeIsolated { self?.nimm(p) }
        }
        // Der bereinigte Wert kennt das Eigenfeld des Telefons und eignet sich deshalb für Gleichfelder
        if sensor.isDeviceMotionAvailable { sensor.deviceMotionUpdateInterval = 0.1; sensor.startDeviceMotionUpdates(using: .xArbitraryCorrectedZVertical) }
    }
    func stopp() { sensor.stopMagnetometerUpdates(); sensor.stopDeviceMotionUpdates(); spiel?.cancel() }

    private var gesamt: Double? {
        guard let f = sensor.deviceMotion?.magneticField, f.accuracy != .uncalibrated else { return nil }
        return (f.field.x * f.field.x + f.field.y * f.field.y + f.field.z * f.field.z).squareRoot()
    }
    private func nimm(_ p: [Double]) {
        // Der Lautsprecher erzeugt selbst ein Magnetfeld: nach einem Ton kurz weghören
        guard Date() > stumm else { proben.removeAll(); return }
        proben.append(p)
        if proben.count > 120 { proben.removeFirst(proben.count - 120) }
        zaehler += 1
        if proben.count >= 24, zaehler % 8 == 0 { werte(gesamt) }
    }
    private func werte(_ g: Double?) {
        guard let s: Stand = try? Kern.gemeinsam.frage("magnet", proben, Vorgabe(schwelle: schwelle, gesamt: g)) else { return }
        // Bei 100 Werten je Sekunde kann ein 50-Hz-Feld kurz unsichtbar sein. Deshalb gilt der höchste Stand der letzten anderthalb Sekunden.
        spitzen = spitzen.filter { $0.0.timeIntervalSinceNow > -1.5 } + [(Date(), s)]
        var neu = s
        if let h = spitzen.map(\.1).filter({ $0.art == "wechsel" }).max(by: { ($0.wechsel ?? 0) < ($1.wechsel ?? 0) }) { neu = h }
        let vorher = stand.art
        stand = neu
        if ton, vorher != "wartet", vorher != neu.art { stumm = Date().addingTimeInterval(0.45); proben.removeAll(); AudioServicesPlaySystemSound(neu.art == "nichts" ? 1114 : 1113) }
    }
    /// Die letzten Rohwerte als Text, damit sich die Erkennung an echten Spulen nachstellen lässt
    var messreihe: String { "zeit_s;x_uT;y_uT;z_uT\n" + proben.map { $0.map { String(format: "%.4f", locale: Locale(identifier: "en_US_POSIX"), $0) }.joined(separator: ";") }.joined(separator: "\n") }

    /// Vorgetäuschte Sensorwerte für den Simulator, der keinen Magnetsensor hat
    private func spiele(_ art: String) {
        spiel = Task { [weak self] in
            var i = 0.0
            while !Task.isCancelled {
                guard let self else { return }
                let t = i / 97, w = art == "wechsel" ? 140 * sin(2 * .pi * 50 * t) : 0
                proben.append([t, 30 + w, -20 + 0.4 * w, 40 + Double.random(in: -0.2...0.2)])
                if proben.count > 120 { proben.removeFirst() }
                i += 1
                if Int(i) % 40 == 0 { werte(art == "gleich" ? 420 : 49); try? await Task.sleep(for: .milliseconds(120)) }
            }
        }
    }
}

struct MagnetAnsicht: View {
    @State private var sensor = Magnetsensor()
    @Environment(\.scenePhase) private var phase

    private var titel: String { ["wechsel": "Wechselfeld", "gleich": "Gleichfeld", "nichts": "Kein Feld"][sensor.stand.art] ?? "Sensor startet" }
    private var farbe: Color { ["wechsel": Farbe.fuchs, "gleich": Farbe.eis][sensor.stand.art] ?? .white.opacity(0.55) }
    private var staerke: Double? { sensor.stand.art == "gleich" ? sensor.stand.gleich : sensor.stand.wechsel }
    private var deutung: String {
        if sensor.stand.taugt == false { return "Der Sensor liefert zu wenige Werte je Sekunde. Wechselfelder sind auf diesem Gerät nicht sicher erkennbar." }
        return switch sensor.stand.art {
        case "wechsel": "In der Nähe fließt Wechselstrom, zum Beispiel durch eine Ventilspule oder einen Motor. Ob das Ventil öffnet, zeigen erst Klacken, Druck und Temperatur."
        case "gleich": "Gleichstromspule oder Dauermagnet. Gegenprobe: Spule abschalten, das Feld muss verschwinden."
        case "nichts": "Geh näher heran und fahr mit dem oberen Teil des iPhones langsam um die Spule."
        default: "Halte das iPhone zuerst weg von Metall und Magneten."
        }
    }

    var body: some View {
        Seite(titel: "Magnetfeldtester") {
            if sensor.fehlt {
                Text("Kein Magnetsensor").font(.titel).foregroundStyle(Farbe.tinte)
                Text("Dieses Gerät hat keinen Magnetsensor. Der Tester braucht ein iPhone.")
            } else {
                anzeige
                Karte {
                    Text("Empfindlichkeit").font(.headline).foregroundStyle(Farbe.tinte)
                    Picker("Empfindlichkeit", selection: $sensor.schwelle) { Text("Fein").tag(3.0); Text("Normal").tag(8.0); Text("Grob").tag(30.0) }.pickerStyle(.segmented)
                    Text("Grob hilft, wenn Spulen dicht nebeneinander sitzen.").font(.subheadline).foregroundStyle(Farbe.leise)
                    Divider()
                    Toggle("Ton bei Feld an und Feld aus", isOn: $sensor.ton)
                }
            }
            Gefahr(text: "Kein Spannungsprüfer. „Kein Feld“ heißt nicht spannungsfrei. Vor Arbeiten freischalten und mit einem zweipoligen Spannungsprüfer prüfen. Abstand zu drehenden Teilen halten.")
            Ueberschrift("So prüfst du")
            Karte {
                ForEach(Array(["Hülle mit Magnet abnehmen, sonst misst du die Hülle.", "Zum Vergleich erst an einer Spule probieren, die sicher arbeitet.", "Oberen Teil des iPhones an die Spule halten.", "Spule ein- und ausschalten lassen. Das Feld muss mitgehen.", "Kein Feld trotz Ansteuerung: Spannung an der Spule und Spulenwiderstand messen."].enumerated()), id: \.offset) { i, t in AufzaehlungsPunkt(text: t, zeichen: "\(i + 1).circle.fill") }
            }
            Ueberschrift("Am Drehstrommotor")
            Text("Ein Wechselfeld am Gehäuse zeigt, dass der Motor Strom bekommt. Die Drehrichtung kann das iPhone nicht zeigen: Sein Sensor misst 100-mal je Sekunde, das Netz schwingt 50-mal, das reicht dafür nicht. Drehfeld mit dem Drehfeldmesser prüfen oder beim Start beobachten, ob der Saugdruck fällt und der Hochdruck steigt.")
            if !sensor.fehlt { ShareLink(item: sensor.messreihe) { Label("Messreihe teilen", systemImage: "square.and.arrow.up").font(.subheadline.weight(.semibold)).frame(minHeight: 44) }.foregroundStyle(Farbe.akzent) }
        }
        .onAppear { sensor.start() }
        .onDisappear { sensor.stopp() }
        .onChange(of: phase) { _, p in if p == .active { sensor.stopp(); sensor.start() } else { sensor.stopp() } }
    }

    private var anzeige: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().stroke(.white.opacity(0.14), lineWidth: 14)
                Circle().trim(from: 0, to: CGFloat(min(1, log10(max(1, staerke ?? 1)) / 3.3))).stroke(farbe, style: StrokeStyle(lineWidth: 14, lineCap: .round)).rotationEffect(.degrees(-90)).animation(.snappy, value: staerke)
                VStack(spacing: 2) {
                    Text(staerke.map { $0 < 1 ? "0" : zahl($0, 0) } ?? "–").font(.ziffer(44, .largeTitle)).foregroundStyle(.white).contentTransition(.numericText())
                    Text("µT, ungefähr").font(.footnote).foregroundStyle(.white.opacity(0.8))
                }
            }
            .frame(width: 190, height: 190)
            Text(titel).font(.titel).foregroundStyle(farbe).accessibilityIdentifier("magnet-art")
            Text(deutung).font(.subheadline).foregroundStyle(.white).multilineTextAlignment(.center)
        }
        .padding(20).frame(maxWidth: .infinity).background(Farbe.nacht, in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}
