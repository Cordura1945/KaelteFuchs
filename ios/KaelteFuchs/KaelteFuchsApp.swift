import SwiftUI

@main
struct KaelteFuchsApp: App {
    var body: some Scene {
        WindowGroup { Text(Kern.gemeinsam.namen.joined(separator: ", ")).padding() }
    }
}
