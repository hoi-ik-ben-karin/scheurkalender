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

struct Top40Hit: Identifiable, Codable, Hashable {
    let id: String
    let year: Int
    let month: Int
    let day: Int
    let title: String
    let artist: String
    let sourceURL: URL
}
