import AppIntents

/// „Hey Siri, frag KälteFuchs“: Die Antwort kommt aus Rechenkern und Nachschlagewerk und wird vorgelesen.
/// So geht es auch mit Handschuhen und ohne Netz.
nonisolated struct FragFuchs: AppIntent {
    static let title: LocalizedStringResource = "Den Fuchs fragen"
    static let description = IntentDescription("Beantwortet eine Fachfrage aus Rechenkern und Nachschlagewerk.")
    @Parameter(title: "Frage", requestValueDialog: "Was willst du wissen?")
    var frage: String

    init() {}
    init(frage: String) { self.frage = frage }

    @MainActor func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let t = Modell.gemeinsam.vorlesen(frage)
        return .result(value: t, dialog: "\(t)")
    }
}

nonisolated struct MessungStarten: AppIntent {
    static let title: LocalizedStringResource = "Messung starten"
    static let description = IntentDescription("Öffnet die Monteurhilfe.")
    static let openAppWhenRun = true

    @MainActor func perform() async throws -> some IntentResult {
        Navigation.gemeinsam.zu(.messen)
        return .result()
    }
}

nonisolated struct Kurzbefehle: AppShortcutsProvider {
    @AppShortcutsBuilder static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: FragFuchs(), phrases: ["Frag \(.applicationName)", "\(.applicationName) fragen", "Frage an \(.applicationName)"], shortTitle: "Fuchs fragen", systemImageName: "bubble.left.and.text.bubble.right")
        AppShortcut(intent: MessungStarten(), phrases: ["Messen mit \(.applicationName)", "\(.applicationName) Messung starten"], shortTitle: "Messen", systemImageName: "gauge.with.dots.needle.33percent")
    }
}
