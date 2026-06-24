import Foundation

/// What is planned for a given day. Exactly one of these states.
enum DayContent: Codable, Equatable {
    case empty
    case meal(Meal)
    case takeout(note: String?)
    case diningOut(note: String?)

    var meal: Meal? {
        if case let .meal(meal) = self { return meal }
        return nil
    }

    var isEmpty: Bool {
        if case .empty = self { return true }
        return false
    }
}
