import Foundation

/// A single planned dinner: a title, optional notes, and an optional tappable link.
struct Meal: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var link: URL?
}
