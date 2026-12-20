import AppKit
import SwiftUI

@main
struct WorldTop10MusicApp: App {
    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("Top 10 Música Mundial") {
            ContentView()
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 980, height: 660)
    }
}
