import XCTest

/// Prüfung mit dem Audit von Xcode: Bezeichnungen, Tippflächen, Kontrast
final class BarriereTests: Rolle {
    /// Meldet Befunde ins Protokoll, damit sie bewertet werden können. Der Cloud-Mac ist langsam, deshalb je Prüfart einzeln.
    func testBarrierefreiheit() {
        starte("-rolle", "2", "-messung", "-anlagen")
        func pruefe(_ ort: String) {
            for (n, a) in [("Bezeichnung", XCUIAccessibilityAuditType.sufficientElementDescription), ("Tippfläche", .hitRegion), ("Kontrast", .contrast)] {
                do { try app.performAccessibilityAudit(for: a) { b in print("KF: \(ort), \(n): \(b.compactDescription) | \(b.element?.label ?? "-") | \(b.element?.identifier ?? "-")"); return true } } catch { print("KF: \(ort), \(n): nicht fertig geworden") }
            }
        }
        pruefe("Start")
        tippe("auswerten"); pruefe("Auswertung")
        reiter("Störung"); pruefe("Störung")
    }
}
