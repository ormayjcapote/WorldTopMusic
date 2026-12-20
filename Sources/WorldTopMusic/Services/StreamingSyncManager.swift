import AppKit
import Foundation

@MainActor
final class StreamingSyncManager: ObservableObject {
    @Published var syncedSong: Song?
    @Published var syncedService: StreamingService?
    @Published var statusMessage: String?

    /// Checks whether a native macOS desktop app is installed for the given streaming service.
    func isNativeAppInstalled(for service: StreamingService) -> Bool {
        let bundleIdentifiers: [String]
        switch service {
        case .spotify:
            bundleIdentifiers = ["com.spotify.client"]
        case .appleMusic:
            bundleIdentifiers = ["com.apple.Music"]
        case .tidal:
            bundleIdentifiers = ["com.tidal.desktop"]
        case .deezer:
            bundleIdentifiers = ["com.deezer.deezer-desktop"]
        case .amazonMusic:
            bundleIdentifiers = ["com.amazon.music"]
        default:
            return false
        }

        return bundleIdentifiers.contains { id in
            NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) != nil
        }
    }

    /// Plays or opens a song synchronized with the user's favorite streaming service.
    /// Uses native macOS app deep links when installed, falling back to web playback.
    func playInService(_ service: StreamingService, song: Song) {
        self.syncedSong = song
        self.syncedService = service

        if let nativeURL = nativeDeepLink(for: service, song: song), isNativeAppInstalled(for: service) {
            NSWorkspace.shared.open(nativeURL)
            statusMessage = "Sincronizado con la app de \(service.rawValue)"
        } else if let webURL = service.url(for: song) {
            NSWorkspace.shared.open(webURL)
            statusMessage = "Abierto en \(service.rawValue) Web"
        }
    }

    /// Sends Play/Pause command to Spotify or Apple Music desktop apps on macOS.
    func togglePlayPauseInNativeApp() {
        guard let service = syncedService else { return }
        switch service {
        case .spotify:
            runAppleScript("tell application \"Spotify\" to playpause")
        case .appleMusic:
            runAppleScript("tell application \"Music\" to playpause")
        default:
            break
        }
    }

    func nextTrackInNativeApp() {
        guard let service = syncedService else { return }
        switch service {
        case .spotify:
            runAppleScript("tell application \"Spotify\" to next track")
        case .appleMusic:
            runAppleScript("tell application \"Music\" to next track")
        default:
            break
        }
    }

    func previousTrackInNativeApp() {
        guard let service = syncedService else { return }
        switch service {
        case .spotify:
            runAppleScript("tell application \"Spotify\" to previous track")
        case .appleMusic:
            runAppleScript("tell application \"Music\" to previous track")
        default:
            break
        }
    }

    var supportsNativeRemoteControls: Bool {
        guard let service = syncedService else { return false }
        return (service == .spotify || service == .appleMusic) && isNativeAppInstalled(for: service)
    }

    private func nativeDeepLink(for service: StreamingService, song: Song) -> URL? {
        let encoded = song.searchQuery.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        switch service {
        case .spotify:
            return URL(string: "spotify:search:\(encoded)")
        case .appleMusic:
            if let direct = song.appleMusicURL {
                let musicScheme = direct.absoluteString.replacingOccurrences(of: "https://", with: "music://")
                return URL(string: musicScheme)
            }
            return URL(string: "music://music.apple.com/search?term=\(encoded)")
        case .tidal:
            return URL(string: "tidal://search?q=\(encoded)")
        case .deezer:
            return URL(string: "deezer://www.deezer.com/search/\(encoded)")
        default:
            return nil
        }
    }

    private func runAppleScript(_ source: String) {
        var error: NSDictionary?
        if let script = NSAppleScript(source: source) {
            script.executeAndReturnError(&error)
        }
    }
}
