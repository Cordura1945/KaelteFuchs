import Foundation
import JavaScriptCore

/// Gemeinsamer Rechenkern (kern/*.js). Läuft in JavaScriptCore, ohne Netz.
final class Kern {
    static let gemeinsam = Kern()
    private let ctx: JSContext
    private let ruf: JSValue

    init() {
        ctx = JSContext()
        for datei in ["kern", "diagnose", "wissen", "bericht", "bruecke"] {
            guard let url = Bundle.main.url(forResource: datei, withExtension: "js"),
                  let text = try? String(contentsOf: url, encoding: .utf8) else { fatalError("Rechenkern fehlt: \(datei)") }
            ctx.evaluateScript(text, withSourceURL: url)
        }
        ruf = ctx.objectForKeyedSubscript("Bruecke").objectForKeyedSubscript("ruf")
        let url = Bundle.main.url(forResource: "stoffdaten", withExtension: "json")!
        let daten = try! String(contentsOf: url, encoding: .utf8)
        _ = ruf.call(withArguments: ["laden", "[" + daten + "]"])
        namen = ctx.evaluateScript("JSON.stringify(Kern.namen())").toString().data(using: .utf8).flatMap { try? JSONDecoder().decode([String].self, from: $0) } ?? []
    }

    private(set) var namen: [String] = []

    func satT(_ n: String, _ p: Double) -> (tb: Double?, td: Double?) {
        let v = ctx.objectForKeyedSubscript("Kern").invokeMethod("satT", withArguments: [n, p])!
        func z(_ k: String) -> Double? { let x = v.forProperty(k)!; return x.isNumber ? x.toDouble() : nil }
        return (z("tb"), z("td"))
    }
}
