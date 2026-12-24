import SwiftUI
import UserNotifications

@main
struct KaelteFuchsApp: App {
    @State private var modell = Modell.gemeinsam
    @State private var nav = Navigation.gemeinsam
    @State private var melder = Melder()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            Wurzel()
                .environment(modell).environment(nav).environment(melder)
                .environment(\.locale, Locale(identifier: "de_DE"))
                .tint(Farbe.akzent)
                .onOpenURL { url in oeffne(url) }
                .onAppear {
                    UNUserNotificationCenter.current().delegate = Erinnerung.gemeinsam
                    Erinnerung.gemeinsam.oeffne = { id in if modell.d.proben.contains(where: { $0.id == id }) { nav.zu(.werkzeug, .probe(id)) } }
                }
                .onChange(of: phase) { _, p in if p != .active { modell.jetztSichern() } }
        }
    }

    /// kaeltefuchs://anlage/<id>, kaeltefuchs://rechner/<id>, kaeltefuchs://mittel/<name>, kaeltefuchs://probe/<id>
    private func oeffne(_ url: URL) {
        if let t = Testo.lies(url, modell) { nav.zu(.messen); nav.testo = t; return }
        if url.isFileURL {
            // Geteilte JSON-Datei. iOS legt eine Kopie in „Inbox“ ab, die danach niemand mehr braucht.
            let t = Testo.liesDatei(url, modell)
            if url.pathComponents.contains("Inbox") { try? FileManager.default.removeItem(at: url) }
            nav.zu(.messen); nav.testo = t; return
        }
        guard url.scheme == "kaeltefuchs" else { return }
        let id = url.lastPathComponent
        switch url.host() {
        case "anlage" where modell.anlage(id) != nil: nav.zu(.anlagen, .anlage(id))
        case "rechner" where modell.rechner.contains { $0.id == id }: nav.zu(.werkzeug, .rechner(id))
        case "mittel" where modell.mittel.contains { $0.n == id }: modell.waehleMittel(id); nav.zu(.messen)
        case "probe" where modell.d.proben.contains { $0.id == id }: nav.zu(.werkzeug, .probe(id))
        default: nav.zu(.messen)
        }
    }
}

struct Wurzel: View {
    @Environment(Modell.self) private var modell
    @Environment(Navigation.self) private var nav

    var body: some View {
        @Bindable var nav = nav
        TabView(selection: $nav.reiter) {
            Tab("Messen", systemImage: "gauge.with.dots.needle.33percent", value: Reiter.messen) { Stapel(reiter: .messen) { MessenAnsicht() } }
            Tab("Störung", systemImage: "waveform.path.ecg", value: Reiter.stoerung) { Stapel(reiter: .stoerung) { StoerungAnsicht() } }
            Tab("Werkzeug", systemImage: "wrench.and.screwdriver", value: Reiter.werkzeug) { Stapel(reiter: .werkzeug) { WerkzeugAnsicht() } }
            Tab("Anlagen", systemImage: "building.2", value: Reiter.anlagen) { Stapel(reiter: .anlagen) { AnlagenAnsicht() } }
            Tab("Fuchs", image: "Fuchs", value: Reiter.fuchs) { Stapel(reiter: .fuchs) { FuchsAnsicht() } }
        }
        .modifier(MelderAnsicht())
        .modifier(Erscheinung(anzeige: modell.d.einst.anzeige, rolle: modell.d.einst.rolle))
        .fullScreenCover(isPresented: Binding { modell.d.einst.rolle == 0 } set: { _ in }) { Begruessung() }
    }
}

/// Hell, dunkel oder Sonne. Sonne heißt: höchster Kontrast und volle Displayhelligkeit, solange die App vorn ist.
struct Erscheinung: ViewModifier {
    let anzeige: String
    /// Nach der Begrüßung muss die Statusleiste neu gezeichnet werden
    let rolle: Int
    @Environment(\.scenePhase) private var phase
    @State private var vorher: CGFloat?
    func body(content: Content) -> some View {
        content.onChange(of: "\(anzeige) \(phase == .active)", initial: true) { _, _ in setze() }
            .onChange(of: rolle) { Task { try? await Task.sleep(for: .seconds(0.7)); for s in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) { for f in s.windows { f.rootViewController?.setNeedsStatusBarAppearanceUpdate() } } } }
    }
    private func setze() {
        for s in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for f in s.windows {
                f.overrideUserInterfaceStyle = anzeige == "dunkel" ? .dark : anzeige == "auto" ? .unspecified : .light
                if anzeige == "sonne" { f.traitOverrides.accessibilityContrast = .high } else if f.traitOverrides.contains(UITraitAccessibilityContrast.self) { f.traitOverrides.remove(UITraitAccessibilityContrast.self) }
            }
            if anzeige == "sonne", phase == .active { vorher = vorher ?? s.screen.brightness; s.screen.brightness = 1 } else if let v = vorher { s.screen.brightness = v; vorher = nil }
        }
    }
}

/// Erster Start: nur eine Frage. Sie stellt Erklärtiefe und Lernstufe ein.
struct Begruessung: View {
    @Environment(Modell.self) private var modell
    private let rollen: [(Int, String, String)] = [
        (1, "Azubi", "Mit Erklärungen, Übungen und Prüfungsfragen"),
        (2, "Geselle oder Monteur", "Messwerte und nächster Handgriff zuerst"),
        (3, "Meister, Techniker oder Planer", "Mit Hintergründen, Grenzen und Pflichten")]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Image("Fuchs").renderingMode(.template).resizable().scaledToFit().frame(width: 96, height: 96).foregroundStyle(Farbe.fuchs).padding(.top, 40).accessibilityHidden(true)
                Text("KälteFuchs").font(.ziffer(38, .largeTitle)).foregroundStyle(.white)
                Text("Dein digitaler Fachkollege.").font(.title3).foregroundStyle(Farbe.eis)
                Text("Wer bist du?").font(.titel).foregroundStyle(.white).padding(.top, 26)
                ForEach(rollen, id: \.0) { r, name, text in
                    Button { modell.d.einst.rolle = r; modell.d.einst.werkzeug = r == 1 ? 2 : 0 } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(name).font(.headline).foregroundStyle(.white)
                            Text(text).font(.subheadline).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.leading)
                        }
                        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading).padding(.horizontal, 18).padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 18).strokeBorder(Farbe.eis, lineWidth: 1.5)).contentShape(.rect)
                    }
                    .buttonStyle(.plain).accessibilityIdentifier("rolle-\(r)")
                }
                Text("Das ändert nur, wie ausführlich dir etwas erklärt wird. In den Einstellungen kannst du jederzeit wechseln.").font(.footnote).foregroundStyle(.white.opacity(0.75))
            }
            .padding(24).frame(maxWidth: 560).frame(maxWidth: .infinity)
        }
        .background(Farbe.nacht.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
    }
}
