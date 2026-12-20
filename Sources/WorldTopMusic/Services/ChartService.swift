import Foundation

@MainActor
final class ChartService: ObservableObject {
    @Published var songs: [Song] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cache: [String: [Song]] = [:]

    func fetchChart(_ chartType: ChartType, for country: Country, language: AppLanguage, forceRefresh: Bool = false) async {
        let cacheKey = "\(country.id)-\(chartType.id)"
        if !forceRefresh, let cached = cache[cacheKey] {
            self.songs = cached
            self.errorMessage = nil
            return
        }

        isLoading = true
        errorMessage = nil

        let urlString = "https://itunes.apple.com/\(country.id)/rss/\(chartType.feedPath)/json"
        guard let url = URL(string: urlString) else {
            errorMessage = language == .es
                ? "URL inválida para \(country.name(in: language))."
                : "Invalid URL for \(country.name(in: language))."
            isLoading = false
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw URLError(.badServerResponse)
            }

            let decoded = try JSONDecoder().decode(ITunesRSSResponse.self, from: data)
            let entries = decoded.feed.entry ?? []
            let parsedSongs: [Song] = entries.enumerated().map { index, entry in
                let rawArtwork = entry.images.last?.label ?? ""
                let highResArtwork = rawArtwork.replacingOccurrences(of: "170x170bb", with: "600x600bb")

                let previewLink = entry.links.first { $0.attributes.type?.contains("audio") == true }?.attributes.href
                let storeLink = entry.links.first { $0.attributes.rel == "alternate" }?.attributes.href

                return Song(
                    id: entry.id.attributes.imId ?? "\(cacheKey)-\(index + 1)",
                    rank: index + 1,
                    title: entry.name.label,
                    artist: entry.artist.label,
                    album: entry.collection?.name.label ?? "",
                    genre: entry.category?.attributes.label ?? (language == .es ? "Música" : "Music"),
                    artworkURL: URL(string: highResArtwork),
                    previewURL: previewLink.flatMap { URL(string: $0) },
                    appleMusicURL: storeLink.flatMap { URL(string: $0) }
                )
            }

            cache[cacheKey] = parsedSongs
            self.songs = parsedSongs
            if parsedSongs.isEmpty {
                self.errorMessage = language == .es
                    ? "Esta lista no tiene resultados disponibles para \(country.name(in: language))."
                    : "This chart has no available results for \(country.name(in: language))."
            }
        } catch {
            self.errorMessage = language == .es
                ? "No se pudo cargar \(chartType.title(in: language)) de \(country.name(in: language)). Verifica tu conexión a internet."
                : "Could not load \(chartType.title(in: language)) for \(country.name(in: language)). Check your internet connection."
            self.songs = []
        }

        isLoading = false
    }
}

// MARK: - iTunes RSS JSON Decodable Models

private struct ITunesRSSResponse: Decodable {
    let feed: ITunesFeed
}

private struct ITunesFeed: Decodable {
    let entry: [ITunesEntry]?
}

private struct ITunesEntry: Decodable {
    let id: ITunesID
    let name: ITunesLabel
    let artist: ITunesLabel
    let images: [ITunesLabel]
    let links: [ITunesLink]
    let collection: ITunesCollection?
    let category: ITunesCategory?

    enum CodingKeys: String, CodingKey {
        case id
        case name = "im:name"
        case artist = "im:artist"
        case images = "im:image"
        case links = "link"
        case collection = "im:collection"
        case category
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(ITunesID.self, forKey: .id)
        name = try container.decode(ITunesLabel.self, forKey: .name)
        artist = try container.decode(ITunesLabel.self, forKey: .artist)
        images = (try? container.decode([ITunesLabel].self, forKey: .images)) ?? []
        if let linkArray = try? container.decode([ITunesLink].self, forKey: .links) {
            links = linkArray
        } else if let singleLink = try? container.decode(ITunesLink.self, forKey: .links) {
            links = [singleLink]
        } else {
            links = []
        }
        collection = try? container.decode(ITunesCollection.self, forKey: .collection)
        category = try? container.decode(ITunesCategory.self, forKey: .category)
    }
}

private struct ITunesLabel: Decodable {
    let label: String
}

private struct ITunesID: Decodable {
    let attributes: ITunesIDAttributes
}

private struct ITunesIDAttributes: Decodable {
    let imId: String?

    enum CodingKeys: String, CodingKey {
        case imId = "im:id"
    }
}

private struct ITunesLink: Decodable {
    let attributes: ITunesLinkAttributes
}

private struct ITunesLinkAttributes: Decodable {
    let rel: String?
    let type: String?
    let href: String?
}

private struct ITunesCollection: Decodable {
    let name: ITunesLabel

    enum CodingKeys: String, CodingKey {
        case name = "im:name"
    }
}

private struct ITunesCategory: Decodable {
    let attributes: ITunesCategoryAttributes
}

private struct ITunesCategoryAttributes: Decodable {
    let label: String?
}
