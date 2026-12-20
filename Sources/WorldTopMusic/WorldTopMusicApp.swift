import AppKit
import SwiftUI

@main
struct WorldTopMusicApp: App {
    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("WorldTopMusic") {
            ContentView()
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 980, height: 660)
    }
}
