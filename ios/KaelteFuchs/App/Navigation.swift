import SwiftUI
import Observation

enum Reiter: String, Hashable, CaseIterable { case messen, stoerung, werkzeug, anlagen, fuchs }

enum Ziel: Hashable {
    case auswertung, stillstand, magnet, testo, einheiten, mittelliste, bauteile, themen, formeln, vorschriften, kenn, daten, quizwahl, trainer, simulator, chat, einstellungen, lizenzen, datenschutz, typenschild
    case ph(String), rechner(String), mittel(String), bauteil(String), thema(String), recht(String), codes(String), eigenerCode(String), pfad(String), ergebnis(String, String)
    case quiz(Int), vorgaben(String), anlage(String), eintrag(String), notiz(String), liste(String), bericht(String), probe(String), listenwahl(String?), notfall(String)
}

@Observable final class Navigation {
    static let gemeinsam = Navigation()
    var reiter: Reiter = .messen
    var pfade: [Reiter: [Ziel]] = [:]
    /// Frage, mit der der Fuchs geöffnet wird
    var frage: String?
    /// Messung, die gerade von testo Smart kam
    var testo: TestoMessung?

    func pfad(_ r: Reiter) -> Binding<[Ziel]> { Binding { self.pfade[r] ?? [] } set: { self.pfade[r] = $0 } }
    func geh(_ z: Ziel) { pfade[reiter, default: []].append(z) }
    func zu(_ r: Reiter, _ z: Ziel...) { pfade[r] = z; reiter = r }
    func fragFuchs(_ t: String) { frage = t; pfade[.fuchs] = [.chat]; reiter = .fuchs }

    static func ziel(_ v: Verweis, mittel: String) -> Ziel {
        switch v.art {
        case "rechner": .rechner(v.id)
        case "mittel": .mittel(v.id)
        case "mittelliste": .mittelliste
        case "notfall": .notfall(v.id)
        case "pfad": v.knoten.map { .ergebnis(v.id, $0) } ?? .pfad(v.id)
        case "bauteil": .bauteil(v.id)
        case "thema": .thema(v.id)
        case "recht": .recht(v.id)
        case "codes": .codes(v.id)
        case "eigenercode": .eigenerCode(v.id)
        case "liste": .listenwahl(v.id)
        case "ph": .ph(mittel)
        case "einheiten": .einheiten
        case "stillstand": .stillstand
        case "magnet": .magnet
        case "testo": .testo
        case "kenn": .kenn
        case "auswertung": .auswertung
        case "simulator": .simulator
        case "quiz": .quizwahl
        case "trainer": .trainer
        case "anlage": .anlage(v.id)
        default: .notiz(v.id)
        }
    }
}

struct ZielAnsicht: View {
    let ziel: Ziel
    var body: some View {
        switch ziel {
        case .auswertung: AuswertungAnsicht()
        case .stillstand: StillstandAnsicht()
        case .magnet: MagnetAnsicht()
        case .testo: Seite(titel: "Messwerte von testo") { TestoInhalt() }
        case .einheiten: EinheitenAnsicht()
        case .mittelliste: MittelListe()
        case .bauteile: BauteileAnsicht()
        case .themen: ThemenAnsicht()
        case .formeln: FormelnAnsicht()
        case .vorschriften: VorschriftenAnsicht()
        case .kenn: KennAnsicht()
        case .daten: DatenAnsicht()
        case .quizwahl: QuizWahl()
        case .trainer: TrainerAnsicht()
        case .simulator: SimulatorAnsicht()
        case .chat: ChatAnsicht()
        case .einstellungen: EinstellungenAnsicht()
        case .lizenzen: LizenzenAnsicht()
        case .datenschutz: DatenschutzAnsicht()
        case .typenschild: FotoAnsicht()
        case .ph(let n): PhAnsicht(start: n)
        case .rechner(let id): RechnerAnsicht(id: id)
        case .mittel(let n): MittelAnsicht(n: n)
        case .bauteil(let id): BauteilAnsicht(id: id)
        case .thema(let id): ThemaAnsicht(id: id)
        case .recht(let id): RechtAnsicht(id: id)
        case .codes(let id): CodesAnsicht(offen: id)
        case .eigenerCode(let id): EigenerCodeAnsicht(id: id)
        case .pfad(let id): PfadAnsicht(id: id)
        case .ergebnis(let id, let k): PfadAnsicht(id: id, start: k)
        case .quiz(let s): QuizAnsicht(stufe: s)
        case .vorgaben(let p): VorgabenAnsicht(profil: p)
        case .anlage(let id): AnlageAnsicht(id: id)
        case .eintrag(let id): EintragAnsicht(id: id)
        case .notiz(let id): NotizAnsicht(id: id)
        case .liste(let id): ListeAnsicht(id: id)
        case .listenwahl(let id): ListenStart(id: id)
        case .bericht(let id): BerichtAnsicht(id: id)
        case .probe(let id): ProbeAnsicht(id: id)
        case .notfall(let id): NotfallAnsicht(id: id)
        }
    }
}

/// Ein Reiter mit eigener Navigation
struct Stapel<Wurzel: View>: View {
    let reiter: Reiter
    @Environment(Navigation.self) private var nav
    @ViewBuilder var wurzel: Wurzel
    var body: some View {
        NavigationStack(path: nav.pfad(reiter)) {
            wurzel.navigationDestination(for: Ziel.self) { ZielAnsicht(ziel: $0) }
        }
    }
}
