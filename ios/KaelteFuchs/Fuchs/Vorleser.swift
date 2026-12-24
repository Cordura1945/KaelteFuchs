import SwiftUI
import AVFoundation

/// Liest Antworten vor. Die Stimme kommt vom iPhone, das kostet nichts und geht ohne Netz.
@Observable final class Vorleser: NSObject, AVSpeechSynthesizerDelegate {
    static let gemeinsam = Vorleser()
    /// Nachricht, die gerade vorgelesen wird
    private(set) var spricht: String?
    @ObservationIgnored private let stimme = AVSpeechSynthesizer()
    private nonisolated struct Antworttext: Encodable, Sendable { let art, text: String; let fragen: [Antwort.Folge] }

    override init() { super.init(); stimme.delegate = self }

    func lies(_ n: Nachricht, _ m: Modell) {
        stopp()
        var t: String = (try? m.kern.frage("sprechtext", Antworttext(art: n.art ?? "", text: n.text, fragen: n.fragen ?? []))) ?? n.text
        if let k = n.ki { t += " Die KI ergänzt: " + k.replacingOccurrences(of: "*", with: "").replacingOccurrences(of: "\\[\\d+\\]", with: "", options: .regularExpression) }
        let u = AVSpeechUtterance(string: t)
        // Beste installierte deutsche Stimme. Bessere lädt man in den iOS-Einstellungen unter Bedienungshilfen.
        u.voice = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == "de-DE" }.max { $0.quality.rawValue < $1.quality.rawValue } ?? AVSpeechSynthesisVoice(language: "de-DE")
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        try? s.setActive(true)
        spricht = n.id
        stimme.speak(u)
    }
    func stopp() {
        guard spricht != nil else { return }
        spricht = nil
        stimme.stopSpeaking(at: .immediate)
        ruhe()
    }
    private func ruhe() { try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation) }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in if !self.stimme.isSpeaking { self.spricht = nil; self.ruhe() } }
    }
}
