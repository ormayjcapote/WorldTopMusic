import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var systemImage: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    func title(in language: AppLanguage) -> String {
        switch (self, language) {
        case (.system, .es): return "Sistema"
        case (.system, .en): return "System"
        case (.light, .es): return "Claro"
        case (.light, .en): return "Light"
        case (.dark, .es): return "Oscuro"
        case (.dark, .en): return "Dark"
        }
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case es
    case en

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .es: return "ES"
        case .en: return "EN"
        }
    }

    var fullName: String {
        switch self {
        case .es: return "Español"
        case .en: return "English"
        }
    }
}

enum ChartType: String, CaseIterable, Identifiable {
    case top10Songs
    case top25Songs
    case top50Songs
    case top10Albums
    case top10MusicVideos
    case top10Pop
    case top10Latin
    case top10HipHop
    case top10Rock
    case top10Electronic

    var id: String { rawValue }

    var feedPath: String {
        switch self {
        case .top10Songs: return "topsongs/limit=10"
        case .top25Songs: return "topsongs/limit=25"
        case .top50Songs: return "topsongs/limit=50"
        case .top10Albums: return "topalbums/limit=10"
        case .top10MusicVideos: return "topmusicvideos/limit=10"
        case .top10Pop: return "topsongs/limit=10/genre=14"
        case .top10Latin: return "topsongs/limit=10/genre=12"
        case .top10HipHop: return "topsongs/limit=10/genre=18"
        case .top10Rock: return "topsongs/limit=10/genre=21"
        case .top10Electronic: return "topsongs/limit=10/genre=7"
        }
    }

    func title(in language: AppLanguage) -> String {
        switch (self, language) {
        case (.top10Songs, .es): return "Top 10 Canciones"
        case (.top10Songs, .en): return "Top 10 Songs"
        case (.top25Songs, .es): return "Top 25 Canciones"
        case (.top25Songs, .en): return "Top 25 Songs"
        case (.top50Songs, .es): return "Top 50 Canciones"
        case (.top50Songs, .en): return "Top 50 Songs"
        case (.top10Albums, .es): return "Top 10 Álbumes"
        case (.top10Albums, .en): return "Top 10 Albums"
        case (.top10MusicVideos, .es): return "Top 10 Videos Musicales"
        case (.top10MusicVideos, .en): return "Top 10 Music Videos"
        case (.top10Pop, .es): return "Top 10 Pop"
        case (.top10Pop, .en): return "Top 10 Pop"
        case (.top10Latin, .es): return "Top 10 Latino"
        case (.top10Latin, .en): return "Top 10 Latin"
        case (.top10HipHop, .es): return "Top 10 Hip-Hop / Rap"
        case (.top10HipHop, .en): return "Top 10 Hip-Hop / Rap"
        case (.top10Rock, .es): return "Top 10 Rock"
        case (.top10Rock, .en): return "Top 10 Rock"
        case (.top10Electronic, .es): return "Top 10 Electrónica"
        case (.top10Electronic, .en): return "Top 10 Electronic"
        }
    }
}

struct L10n {
    let lang: AppLanguage

    func t(_ es: String, _ en: String) -> String {
        lang == .es ? es : en
    }
}
