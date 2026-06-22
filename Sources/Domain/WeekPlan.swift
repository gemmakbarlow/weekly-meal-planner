import Foundation

/// A full Monday–Sunday plan, keyed by its Monday `weekStart`. The unassigned tray is no
/// longer part of a week — it is a single shared store (see `WeekPlannerViewModel.tray`)
/// so meals can be staged in one week and placed in another.
struct WeekPlan: Codable, Equatable {
    var weekStart: Date
    var days: [DayPlan]

    static func empty(weekStart: Date) -> WeekPlan {
        let days = Weekday.allCases.map { DayPlan(weekday: $0, content: .empty) }
        return WeekPlan(weekStart: weekStart, days: days)
    }

    /// Index of a weekday within `days`. Days are always stored in Monday…Sunday order.
    func index(of weekday: Weekday) -> Int {
        days.firstIndex { $0.weekday == weekday } ?? weekday.rawValue
    }

    func content(for weekday: Weekday) -> DayContent {
        days[index(of: weekday)].content
    }
}
