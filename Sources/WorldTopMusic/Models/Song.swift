import Foundation

struct Song: Identifiable, Hashable {
    let id: String
    let rank: Int
    let title: String
    let artist: String
    let album: String
    let genre: String
    let artworkURL: URL?
    let previewURL: URL?
    let appleMusicURL: URL?

    var searchQuery: String {
        "\(title) \(artist)"
    }
}
