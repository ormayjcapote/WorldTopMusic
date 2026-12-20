import Foundation

enum Region: String, CaseIterable, Identifiable {
    case all
    case americas
    case europe
    case asia
    case oceania
    case africa

    var id: String { rawValue }

    func title(in language: AppLanguage) -> String {
        switch (self, language) {
        case (.all, .es): return "Todos"
        case (.all, .en): return "All"
        case (.americas, .es): return "América"
        case (.americas, .en): return "Americas"
        case (.europe, .es): return "Europa"
        case (.europe, .en): return "Europe"
        case (.asia, .es): return "Asia"
        case (.asia, .en): return "Asia"
        case (.oceania, .es): return "Oceanía"
        case (.oceania, .en): return "Oceania"
        case (.africa, .es): return "África"
        case (.africa, .en): return "Africa"
        }
    }
}

struct Country: Identifiable, Hashable {
    let id: String // ISO 3166-1 alpha-2 lowercase code
    let nameES: String
    let nameEN: String
    let flag: String
    let region: Region

    func name(in language: AppLanguage) -> String {
        language == .es ? nameES : nameEN
    }

    static let allCountries: [Country] = [
        // Americas
        Country(id: "us", nameES: "Estados Unidos", nameEN: "United States", flag: "🇺🇸", region: .americas),
        Country(id: "mx", nameES: "México", nameEN: "Mexico", flag: "🇲🇽", region: .americas),
        Country(id: "co", nameES: "Colombia", nameEN: "Colombia", flag: "🇨🇴", region: .americas),
        Country(id: "ar", nameES: "Argentina", nameEN: "Argentina", flag: "🇦🇷", region: .americas),
        Country(id: "br", nameES: "Brasil", nameEN: "Brazil", flag: "🇧🇷", region: .americas),
        Country(id: "cl", nameES: "Chile", nameEN: "Chile", flag: "🇨🇱", region: .americas),
        Country(id: "pe", nameES: "Perú", nameEN: "Peru", flag: "🇵🇪", region: .americas),
        Country(id: "ca", nameES: "Canadá", nameEN: "Canada", flag: "🇨🇦", region: .americas),
        Country(id: "do", nameES: "República Dominicana", nameEN: "Dominican Republic", flag: "🇩🇴", region: .americas),
        Country(id: "ec", nameES: "Ecuador", nameEN: "Ecuador", flag: "🇪🇨", region: .americas),

        // Europe
        Country(id: "es", nameES: "España", nameEN: "Spain", flag: "🇪🇸", region: .europe),
        Country(id: "gb", nameES: "Reino Unido", nameEN: "United Kingdom", flag: "🇬🇧", region: .europe),
        Country(id: "fr", nameES: "Francia", nameEN: "France", flag: "🇫🇷", region: .europe),
        Country(id: "de", nameES: "Alemania", nameEN: "Germany", flag: "🇩🇪", region: .europe),
        Country(id: "it", nameES: "Italia", nameEN: "Italy", flag: "🇮🇹", region: .europe),
        Country(id: "pt", nameES: "Portugal", nameEN: "Portugal", flag: "🇵🇹", region: .europe),
        Country(id: "nl", nameES: "Países Bajos", nameEN: "Netherlands", flag: "🇳🇱", region: .europe),
        Country(id: "se", nameES: "Suecia", nameEN: "Sweden", flag: "🇸🇪", region: .europe),

        // Asia
        Country(id: "jp", nameES: "Japón", nameEN: "Japan", flag: "🇯🇵", region: .asia),
        Country(id: "kr", nameES: "Corea del Sur", nameEN: "South Korea", flag: "🇰🇷", region: .asia),
        Country(id: "in", nameES: "India", nameEN: "India", flag: "🇮🇳", region: .asia),
        Country(id: "ph", nameES: "Filipinas", nameEN: "Philippines", flag: "🇵🇭", region: .asia),
        Country(id: "id", nameES: "Indonesia", nameEN: "Indonesia", flag: "🇮🇩", region: .asia),
        Country(id: "th", nameES: "Tailandia", nameEN: "Thailand", flag: "🇹🇭", region: .asia),

        // Oceania
        Country(id: "au", nameES: "Australia", nameEN: "Australia", flag: "🇦🇺", region: .oceania),
        Country(id: "nz", nameES: "Nueva Zelanda", nameEN: "New Zealand", flag: "🇳🇿", region: .oceania),

        // Africa
        Country(id: "za", nameES: "Sudáfrica", nameEN: "South Africa", flag: "🇿🇦", region: .africa),
        Country(id: "ng", nameES: "Nigeria", nameEN: "Nigeria", flag: "🇳🇬", region: .africa),
        Country(id: "eg", nameES: "Egipto", nameEN: "Egypt", flag: "🇪🇬", region: .africa)
    ]
}
