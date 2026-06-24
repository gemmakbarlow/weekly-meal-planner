import Foundation

/// One weekday slot within a week. The `weekday` is fixed identity and never reorders.
struct DayPlan: Codable, Equatable, Identifiable {
    var weekday: Weekday
    var content: DayContent

    var id: Int { weekday.rawValue }
}
