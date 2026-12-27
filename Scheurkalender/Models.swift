import Foundation

struct Birthday: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let month: Int
    let day: Int
}

struct ArtistBirthday: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let month: Int
    let day: Int
    let sourceURL: URL
    let imageURL: URL
    let imageCredit: String
    let imageLicense: String
    let imageSourceURL: URL
}

enum Top40EntryKind: String, Codable, Hashable {
    case numberOne = "number-one"
    case noChart = "no-chart"
}

struct Top40Hit: Identifiable, Codable, Hashable {
    let id: String
    let year: Int
    let month: Int
    let day: Int
    let title: String?
    let artist: String?
    let sourceURL: URL
    let kind: Top40EntryKind?
    let note: String?

    init(
        id: String,
        year: Int,
        month: Int,
        day: Int,
        title: String?,
        artist: String?,
        sourceURL: URL,
        kind: Top40EntryKind? = nil,
        note: String? = nil
    ) {
        self.id = id
        self.year = year
        self.month = month
        self.day = day
        self.title = title
        self.artist = artist
        self.sourceURL = sourceURL
        self.kind = kind
        self.note = note
    }
}
