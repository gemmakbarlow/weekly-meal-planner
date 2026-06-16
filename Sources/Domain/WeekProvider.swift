import Foundation

/// Which of the three available weeks is being viewed.
enum WeekSelection: Int, CaseIterable, Identifiable {
    case last = 0, this, next
    var id: Int { rawValue }
    var label: String {
        switch self {
        case .last: return "Last week"
        case .this: return "This week"
        case .next: return "Next week"
        }
    }
}

/// Computes Monday-based week boundaries. Uses a Gregorian calendar with Monday as the
/// first weekday so `weekStart` is always a Monday at 00:00 local time.
struct WeekProvider {
    var calendar: Calendar

    init(calendar: Calendar = .current) {
        var cal = calendar
        cal.firstWeekday = 2 // Monday
        self.calendar = cal
    }

    /// The Monday 00:00 of the week containing `date`.
    func weekStart(for date: Date) -> Date {
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: components) ?? calendar.startOfDay(for: date)
    }

    /// The three week-start Mondays [last, this, next] around `date`.
    func relativeWeeks(around date: Date) -> [Date] {
        let thisMonday = weekStart(for: date)
        let last = calendar.date(byAdding: .day, value: -7, to: thisMonday)!
        let next = calendar.date(byAdding: .day, value: 7, to: thisMonday)!
        return [last, thisMonday, next]
    }

    /// The calendar date of a given weekday within the week starting at `weekStart`.
    func date(of weekday: Weekday, inWeekStarting weekStart: Date) -> Date {
        calendar.date(byAdding: .day, value: weekday.rawValue, to: weekStart) ?? weekStart
    }
}
