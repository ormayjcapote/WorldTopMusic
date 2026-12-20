import SwiftUI

enum StreamingTier: String, CaseIterable, Identifiable {
    case all = "Todos"
    case free = "Gratis"
    case paid = "Pago"

    var id: String { rawValue }

    func title(in language: AppLanguage) -> String {
        switch (self, language) {
        case (.all, .es): return "Todos"
        case (.all, .en): return "All"
        case (.free, .es): return "Gratis"
        case (.free, .en): return "Free"
        case (.paid, .es): return "Pago"
        case (.paid, .en): return "Paid"
        }
    }
}

enum StreamingService: String, CaseIterable, Identifiable {
    // Servicios Gratis (o con nivel gratuito sin suscripción)
    case youtube = "YouTube"
    case youtubeMusic = "YouTube Music"
    case soundcloud = "SoundCloud"
    case audiomack = "Audiomack"
    case bandcamp = "Bandcamp"
    case mixcloud = "Mixcloud"
    case shazam = "Shazam"

    // Servicios de Pago (Suscripción / Premium)
    case spotify = "Spotify"
    case appleMusic = "Apple Music"
    case amazonMusic = "Amazon Music"
    case tidal = "TIDAL"
    case deezer = "Deezer"
    case qobuz = "Qobuz"
    case pandora = "Pandora"
    case napster = "Napster"
    case anghami = "Anghami"
    case jiosaavn = "JioSaavn"

    var id: String { rawValue }

    var tier: StreamingTier {
        switch self {
        case .youtube, .youtubeMusic, .soundcloud, .audiomack, .bandcamp, .mixcloud, .shazam:
            return .free
        case .spotify, .appleMusic, .amazonMusic, .tidal, .deezer, .qobuz, .pandora, .napster, .anghami, .jiosaavn:
            return .paid
        }
    }

    func badgeText(in language: AppLanguage) -> String {
        switch (self, language) {
        case (.youtube, .es), (.soundcloud, .es), (.audiomack, .es), (.bandcamp, .es), (.mixcloud, .es), (.shazam, .es):
            return "Gratis"
        case (.youtube, .en), (.soundcloud, .en), (.audiomack, .en), (.bandcamp, .en), (.mixcloud, .en), (.shazam, .en):
            return "Free"
        case (.youtubeMusic, .es):
            return "Gratis / Premium"
        case (.youtubeMusic, .en):
            return "Free / Premium"
        case (.spotify, .es), (.deezer, .es), (.pandora, .es), (.anghami, .es), (.jiosaavn, .es):
            return "Pago / Gratis"
        case (.spotify, .en), (.deezer, .en), (.pandora, .en), (.anghami, .en), (.jiosaavn, .en):
            return "Paid / Free"
        case (.appleMusic, .es), (.amazonMusic, .es), (.tidal, .es), (.qobuz, .es), (.napster, .es):
            return "Pago"
        case (.appleMusic, .en), (.amazonMusic, .en), (.tidal, .en), (.qobuz, .en), (.napster, .en):
            return "Paid"
        }
    }

    var systemImage: String {
        switch self {
        case .youtube:
            return "play.rectangle.fill"
        case .youtubeMusic:
            return "play.circle.fill"
        case .soundcloud:
            return "cloud.fill"
        case .audiomack:
            return "waveform.circle.fill"
        case .bandcamp:
            return "music.note.house.fill"
        case .mixcloud:
            return "dial.high.fill"
        case .shazam:
            return "shazam.logo.fill"
        case .spotify:
            return "dot.radiowaves.left.and.right"
        case .appleMusic:
            return "music.note"
        case .amazonMusic:
            return "headphones"
        case .tidal:
            return "sparkles"
        case .deezer:
            return "waveform"
        case .qobuz:
            return "hifispeaker.fill"
        case .pandora:
            return "radio.fill"
        case .napster:
            return "music.mic"
        case .anghami:
            return "globe.europe.africa.fill"
        case .jiosaavn:
            return "globe.asia.australia.fill"
        }
    }

    var brandColor: Color {
        switch self {
        case .youtube:
            return Color.red
        case .youtubeMusic:
            return Color(red: 0.95, green: 0.15, blue: 0.25)
        case .soundcloud:
            return Color.orange
        case .audiomack:
            return Color(red: 1.0, green: 0.65, blue: 0.0)
        case .bandcamp:
            return Color(red: 0.12, green: 0.62, blue: 0.76)
        case .mixcloud:
            return Color(red: 0.32, green: 0.24, blue: 0.78)
        case .shazam:
            return Color(red: 0.0, green: 0.53, blue: 1.0)
        case .spotify:
            return Color(red: 0.11, green: 0.73, blue: 0.33)
        case .appleMusic:
            return Color.pink
        case .amazonMusic:
            return Color.blue
        case .tidal:
            return Color.cyan
        case .deezer:
            return Color.purple
        case .qobuz:
            return Color(red: 0.15, green: 0.45, blue: 0.85)
        case .pandora:
            return Color(red: 0.14, green: 0.38, blue: 0.95)
        case .napster:
            return Color(red: 0.2, green: 0.25, blue: 0.75)
        case .anghami:
            return Color(red: 0.58, green: 0.2, blue: 0.88)
        case .jiosaavn:
            return Color(red: 0.16, green: 0.72, blue: 0.65)
        }
    }

    func url(for song: Song) -> URL? {
        let encodedQuery = song.searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        switch self {
        case .appleMusic:
            if let directURL = song.appleMusicURL {
                return directURL
            }
            return URL(string: "https://music.apple.com/search?term=\(encodedQuery)")
        case .spotify:
            return URL(string: "https://open.spotify.com/search/\(encodedQuery)")
        case .youtube:
            return URL(string: "https://www.youtube.com/results?search_query=\(encodedQuery)")
        case .youtubeMusic:
            return URL(string: "https://music.youtube.com/search?q=\(encodedQuery)")
        case .soundcloud:
            return URL(string: "https://soundcloud.com/search?q=\(encodedQuery)")
        case .audiomack:
            return URL(string: "https://audiomack.com/search?q=\(encodedQuery)")
        case .bandcamp:
            return URL(string: "https://bandcamp.com/search?q=\(encodedQuery)")
        case .mixcloud:
            return URL(string: "https://www.mixcloud.com/search/?q=\(encodedQuery)")
        case .shazam:
            return URL(string: "https://www.shazam.com/search?q=\(encodedQuery)")
        case .deezer:
            return URL(string: "https://www.deezer.com/search/\(encodedQuery)")
        case .tidal:
            return URL(string: "https://listen.tidal.com/search?q=\(encodedQuery)")
        case .amazonMusic:
            return URL(string: "https://music.amazon.com/search/\(encodedQuery)")
        case .qobuz:
            return URL(string: "https://play.qobuz.com/search/tracks/\(encodedQuery)")
        case .pandora:
            return URL(string: "https://www.pandora.com/search/\(encodedQuery)/all")
        case .napster:
            return URL(string: "https://web.napster.com/search?query=\(encodedQuery)")
        case .anghami:
            return URL(string: "https://play.anghami.com/search/\(encodedQuery)")
        case .jiosaavn:
            return URL(string: "https://www.jiosaavn.com/search/song/\(encodedQuery)")
        }
    }

    static var freeServices: [StreamingService] {
        allCases.filter { $0.tier == .free }
    }

    static var paidServices: [StreamingService] {
        allCases.filter { $0.tier == .paid }
    }
}
