import Foundation
import JavaScriptCore

struct KernFehler: LocalizedError {
    let text: String
    var errorDescription: String? { text }
}

/// Gemeinsamer Rechenkern (Ordner kern/). Läuft in JavaScriptCore auf dem Gerät, ohne Netz.
/// Android nutzt dieselben Dateien. Jeder Aufruf geht als JSON hinein und kommt als JSON heraus.
nonisolated final class Kern: @unchecked Sendable {
    static let gemeinsam = Kern()

    private let ctx: JSContext
    private let ruf: JSValue
    private let sattT: JSValue
    private let sattP: JSValue

    init() {
        ctx = JSContext()
        ctx.exceptionHandler = { _, fehler in
            print("KF: Rechenkern meldet \(fehler?.toString() ?? "unbekannt")")
        }
        for datei in ["kern", "diagnose", "wissen", "fuchs", "bericht", "messgeraet", "bruecke"] {
            ctx.evaluateScript(Kern.text(datei, "js"), withSourceURL: URL(string: "\(datei).js"))
        }
        ruf = ctx.objectForKeyedSubscript("Bruecke").objectForKeyedSubscript("ruf")
        let k = ctx.objectForKeyedSubscript("Kern")
        sattT = k!.objectForKeyedSubscript("satT")
        sattP = k!.objectForKeyedSubscript("satP")
        _ = ruf.call(withArguments: ["laden", "[" + Kern.text("stoffdaten", "json") + "]"])
    }

    private static func text(_ name: String, _ endung: String) -> String {
        guard let url = Bundle.main.url(forResource: name, withExtension: endung),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            fatalError("Rechenkern fehlt im Paket: \(name).\(endung)")
        }
        return text
    }

    private struct Beliebig: Encodable {
        let wert: any Encodable
        func encode(to encoder: Encoder) throws { try wert.encode(to: encoder) }
    }

    private struct Antwort<T: Decodable>: Decodable {
        let ok: T?
        let fehler: String?
    }

    /// Ergebnis oder nil, wenn der Kern „nichts" antwortet.
    func vielleicht<T: Decodable>(_ name: String, _ args: any Encodable...) throws -> T? {
        try aufruf(name, args)
    }

    func frage<T: Decodable>(_ name: String, _ args: any Encodable...) throws -> T {
        guard let x: T = try aufruf(name, args) else { throw KernFehler(text: "Kein Ergebnis.") }
        return x
    }

    private func aufruf<T: Decodable>(_ name: String, _ args: [any Encodable]) throws -> T? {
        let daten = try JSONEncoder().encode(args.map(Beliebig.init))
        let text = String(decoding: daten, as: UTF8.self)
        guard let roh = ruf.call(withArguments: [name, text])?.toString() else { throw KernFehler(text: "Rechenkern antwortet nicht.") }
        let a = try JSONDecoder().decode(Antwort<T>.self, from: Data(roh.utf8))
        if let f = a.fehler { throw KernFehler(text: f) }
        return a.ok
    }

    // Schneller Weg für das Ziehen an der Skala
    func saettigung(_ n: String, druck p: Double) -> (siede: Double?, tau: Double?) { paar(sattT.call(withArguments: [n, p]), "tb", "td") }
    func druck(_ n: String, bei t: Double) -> (siede: Double?, tau: Double?) { paar(sattP.call(withArguments: [n, t]), "pb", "pd") }

    private func paar(_ v: JSValue?, _ a: String, _ b: String) -> (Double?, Double?) {
        func z(_ k: String) -> Double? {
            guard let x = v?.forProperty(k), x.isNumber else { return nil }
            let d = x.toDouble()
            return d.isFinite ? d : nil
        }
        return (z(a), z(b))
    }
}

/// Zweite Instanz für längere Rechnungen, damit die Oberfläche nicht wartet.
actor KernHintergrund {
    static let gemeinsam = KernHintergrund()
    private let kern = Kern()
    func frage<T: Decodable & Sendable>(_ name: String, _ args: any Encodable & Sendable...) throws -> T {
        switch args.count {
        case 0: return try kern.frage(name)
        case 1: return try kern.frage(name, args[0])
        case 2: return try kern.frage(name, args[0], args[1])
        default: return try kern.frage(name, args[0], args[1], args[2])
        }
    }
}
