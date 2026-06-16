import Foundation

/// A full Monday–Sunday plan, keyed by its Monday `weekStart`, plus an unassigned tray
/// holding meals that have been bumped or staged but not yet placed on a day.
struct WeekPlan: Codable, Equatable {
    var weekStart: Date
    var days: [DayPlan]
    var unassigned: [Meal]

    static func empty(weekStart: Date) -> WeekPlan {
        let days = Weekday.allCases.map { DayPlan(weekday: $0, content: .empty) }
        return WeekPlan(weekStart: weekStart, days: days, unassigned: [])
    }

    /// Index of a weekday within `days`. Days are always stored in Monday…Sunday order.
    func index(of weekday: Weekday) -> Int {
        days.firstIndex { $0.weekday == weekday } ?? weekday.rawValue
    }

    func content(for weekday: Weekday) -> DayContent {
        days[index(of: weekday)].content
    }
}
