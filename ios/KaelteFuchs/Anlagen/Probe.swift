import SwiftUI
import UserNotifications

/// Meldet, wenn die Haltezeit einer Druck- oder Vakuumprobe um ist
final class Erinnerung: NSObject, UNUserNotificationCenterDelegate {
    static let gemeinsam = Erinnerung()
    var oeffne: ((String) -> Void)?

    static func plane(_ p: Probe) async -> Bool {
        let z = UNUserNotificationCenter.current()
        guard (try? await z.requestAuthorization(options: [.alert, .sound])) == true else { return false }
        let c = UNMutableNotificationContent()
        c.title = p.art == "vakuum" ? "Standprobe fertig" : "Druckprobe fertig"
        c.body = p.art == "vakuum" ? "Lies jetzt das Vakuum an der Anlage ab." : "Lies jetzt Druck und Temperatur ab."
        c.sound = .default
        c.userInfo = ["probe": p.id]
        let r = UNNotificationRequest(identifier: p.id, content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1, p.ende.timeIntervalSinceNow), repeats: false))
        return (try? await z.add(r)) != nil
    }
    static func loesche(_ id: String) { UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id]); UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id]) }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let id = response.notification.request.content.userInfo["probe"] as? String else { return }
        await MainActor.run { Erinnerung.gemeinsam.oeffne?(id) }
    }
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { [.banner, .sound] }
}

struct ProbeStart: View {
    let art: String
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav
    @Environment(Melder.self) private var melder
    @Environment(\.dismiss) private var zu
    @State private var p: Double?
    @State private var t: Double?
    @State private var minuten = 15
    @State private var anlage: String?
    @State private var folge: ZifferFolge?
    private var vak: Bool { art == "vakuum" }
    private let zeiten = [(15, "15 Minuten"), (30, "30 Minuten"), (60, "1 Stunde"), (240, "4 Stunden"), (1440, "24 Stunden")]
    var body: some View {
        NavigationStack {
            Form {
                Section(vak ? "Vakuum nach dem Absperren der Pumpe" : "Prüfdruck mit trockenem Stickstoff") {
                    Button { oeffne(0) } label: { LabeledContent(vak ? "Vakuum" : "Druck") { Text(p.map { "\(zahlKnapp($0)) \(vak ? "mbar" : "bar")" } ?? "eintragen").font(p == nil ? .body : .ziffer(18)).foregroundStyle(Farbe.akzent) } }.accessibilityIdentifier("probe-p")
                    Button { oeffne(1) } label: { LabeledContent(vak ? "Kälteste Rohrtemperatur" : "Rohrtemperatur") { Text(t.map { "\(zahlKnapp($0)) °C" } ?? "eintragen").font(t == nil ? .body : .ziffer(18)).foregroundStyle(Farbe.akzent) } }
                }
                .foregroundStyle(Farbe.tinte)
                Section("Haltezeit") { Picker("Haltezeit", selection: $minuten) { ForEach(zeiten, id: \.0) { Text($0.1).tag($0.0) } }.pickerStyle(.inline).labelsHidden() }
                if !modell.d.anlagen.isEmpty { Section { Picker("Anlage", selection: $anlage) { Text("Später zuordnen").tag(String?.none); ForEach(modell.d.anlagen) { Text($0.name).tag(Optional($0.id)) } } } }
                Section { Text(vak ? "Zielvakuum und Haltezeit gibt der Gerätehersteller vor." : "Prüfdruck nach Typenschild und Herstellerangabe. Nie Sauerstoff oder Druckluft verwenden, Sicherheitsventile beachten.").font(.subheadline).foregroundStyle(Farbe.leise) }
            }
            .navigationTitle(vak ? "Standprobe" : "Druckprobe").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { zu() } }
                ToolbarItem(placement: .confirmationAction) { Button("Starten") { starte() }.disabled(p == nil || t == nil).accessibilityIdentifier("probe-los") }
            }
            .ziffern($folge)
        }
    }
    private func oeffne(_ i: Int) {
        folge = ZifferFolge(felder: [ZifferFeld(id: "pp", titel: vak ? "Vakuum" : "Druck am Anfang", einheit: vak ? "mbar" : "bar", hinweis: vak ? "Am Vakuummeter an der Anlage" : "Überdruck am Manometer", wert: p, min: 0, max: vak ? 1100 : 130, druck: !vak) { p = $0 }, ZifferFeld(id: "pt", titel: "Temperatur am Anfang", einheit: "°C", wert: t, min: -40, max: 80) { t = $0 }], start: i)
    }
    private func starte() {
        guard let p, let t else { return }
        let x = Probe(art: art, start: Date(), ende: Date().addingTimeInterval(Double(minuten) * 60), p1: p, t1: t, anlage: anlage)
        modell.d.proben.append(x)
        zu()
        nav.geh(.probe(x.id))
        Task { if await !Erinnerung.plane(x) { melder.zeige("Ohne Mitteilungen: Zeit selbst im Blick behalten") } }
    }
}

struct ProbeZeile: View {
    let p: Probe
    @Environment(Modell.self) private var modell
    var body: some View {
        HStack {
            Reihe(titel: p.art == "vakuum" ? "Standprobe im Vakuum" : "Druckprobe", unter: modell.anlage(p.anlage)?.name ?? "Start \(zahlKnapp(p.p1)) \(p.art == "vakuum" ? "mbar" : "bar")", zeichen: "timer")
            Spacer()
            if p.ende > Date() { Text(timerInterval: p.start...p.ende, countsDown: true).font(.ziffer(17)).multilineTextAlignment(.trailing).frame(maxWidth: 92) } else { Text("ablesen").font(.headline).foregroundStyle(Farbe.akzent) }
        }
    }
}

struct ProbeAnsicht: View {
    let id: String
    @Environment(Modell.self) private var modell
    @Environment(Melder.self) private var melder
    @Environment(\.dismiss) private var zurueck
    @State private var p2: Double?
    @State private var t2: Double?
    @State private var folge: ZifferFolge?
    @State private var wahl = false
    var body: some View {
        if let p = modell.d.proben.first(where: { $0.id == id }) {
            let vak = p.art == "vakuum", e = ergebnis(p)
            Seite(titel: vak ? "Standprobe" : "Druckprobe") {
                TimelineView(.periodic(from: .now, by: 1)) { z in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(z.date < p.ende ? "Noch" : "Haltezeit ist um").font(.headline).foregroundStyle(Farbe.eis)
                        if z.date < p.ende { Text(timerInterval: z.date...p.ende, countsDown: true).font(.ziffer(46, .largeTitle)).foregroundStyle(.white) } else { Text("Jetzt ablesen").font(.titel).foregroundStyle(.white) }
                        ProgressView(value: min(1, max(0, z.date.timeIntervalSince(p.start) / max(1, p.ende.timeIntervalSince(p.start))))).tint(Farbe.fuchs)
                        Text("Start \(p.start.formatted(.dateTime.day().month().hour().minute().locale(Locale(identifier: "de_DE")))) mit \(zahlKnapp(p.p1)) \(vak ? "mbar" : "bar") bei \(zahlKnapp(p.t1)) °C").font(.subheadline).foregroundStyle(.white.opacity(0.85))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(18).background(Farbe.nacht, in: .rect(cornerRadius: 20))
                }
                Karte {
                    Button { oeffne(p, 0) } label: { zeile(vak ? "Vakuum jetzt" : "Druck jetzt", p2.map { "\(zahlKnapp($0)) \(vak ? "mbar" : "bar")" }) }.accessibilityIdentifier("probe-ende")
                    if !vak { Divider(); Button { oeffne(p, 1) } label: { zeile("Temperatur jetzt", t2.map { "\(zahlKnapp($0)) °C" }) } }
                }
                .buttonStyle(.plain)
                if let e {
                    if let f = e.fehler { Gefahr(text: f) } else {
                        Karte { ErgebnisListe(zeilen: e.zeilen) }
                        Button("Ergebnis bei der Anlage speichern") { if let a = p.anlage, modell.anlage(a) != nil { sichere(p, e, a) } else { wahl = true } }.buttonStyle(.haupt)
                    }
                }
                Button("Probe verwerfen", role: .destructive) { beende(p) }.frame(maxWidth: .infinity, minHeight: 44)
            }
            .ziffern($folge)
            .sheet(isPresented: $wahl) { AnlagenWahl { a in if let e { sichere(p, e, a) } } }
        } else { ContentUnavailableView("Diese Probe ist abgeschlossen", systemImage: "checkmark.circle") }
    }
    private func zeile(_ a: String, _ b: String?) -> some View { HStack { Text(a).foregroundStyle(Farbe.tinte); Spacer(); Text(b ?? "eintragen").font(b == nil ? .subheadline : .ziffer(19)).foregroundStyle(b == nil ? Farbe.akzent : Farbe.tinte) }.frame(minHeight: 44).contentShape(.rect) }
    private func oeffne(_ p: Probe, _ i: Int) {
        let vak = p.art == "vakuum"
        var f = [ZifferFeld(id: "p2", titel: vak ? "Vakuum jetzt" : "Druck jetzt", einheit: vak ? "mbar" : "bar", wert: p2, min: 0, max: vak ? 1100 : 130, druck: !vak) { p2 = $0 }]
        if !vak { f.append(ZifferFeld(id: "t2", titel: "Temperatur jetzt", einheit: "°C", hinweis: "An derselben Stelle wie am Anfang", wert: t2, min: -40, max: 80) { t2 = $0 }) }
        folge = ZifferFolge(felder: f, start: i)
    }
    private func ergebnis(_ p: Probe) -> RechnerErgebnis? {
        guard let p2 else { return nil }
        if p.art == "vakuum" { return try? modell.kern.frage("rechne", "vakuum", ["p": p.p1, "tu": p.t1, "pe": p2, "min": max(1, Date().timeIntervalSince(p.start) / 60)]) }
        guard let t2 else { return nil }
        return try? modell.kern.frage("rechne", "drucktest", ["p1": p.p1, "t1": p.t1, "p2": p2, "t2": t2])
    }
    private func sichere(_ p: Probe, _ e: RechnerErgebnis, _ a: String) {
        let vak = p.art == "vakuum", min = Int(Date().timeIntervalSince(p.start) / 60)
        let dauer = min >= 120 ? "\(min / 60) Stunden" : "\(max(1, min)) Minuten"
        let text = (vak ? "Standprobe im Vakuum: \(zahlKnapp(p.p1)) mbar bei \(zahlKnapp(p.t1)) °C, nach \(dauer) \(zahlKnapp(p2)) mbar." : "Druckprobe mit Stickstoff: \(zahlKnapp(p.p1)) bar bei \(zahlKnapp(p.t1)) °C, nach \(dauer) \(zahlKnapp(p2)) bar bei \(zahlKnapp(t2)) °C.") + "\n" + e.zeilen.map { "\($0.l): \($0.t) \($0.e)".trimmingCharacters(in: .whitespaces) }.joined(separator: "\n")
        modell.lege(Eintrag(anlage: a, art: "probe", datum: modell.heute, text: text))
        melder.zeige("Bei der Anlage gespeichert")
        beende(p)
    }
    private func beende(_ p: Probe) { Erinnerung.loesche(p.id); zurueck(); modell.d.proben.removeAll { $0.id == p.id } }
}
