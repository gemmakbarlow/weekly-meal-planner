import Testing
import Foundation
@testable import MealPlanner

struct WeekProviderTests {
    /// Build a fixed UTC calendar so tests are deterministic regardless of machine TZ.
    private var provider: WeekProvider {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return WeekProvider(calendar: cal)
    }

    private func date(_ iso: String) -> Date {
        let f = ISO8601DateFormatter()
        f.timeZone = TimeZone(identifier: "UTC")!
        return f.date(from: iso)!
    }

    @Test func weekStartReturnsMonday() {
        // 2026-06-15 is a Monday; 2026-06-18 is the Thursday of the same week.
        let monday = provider.weekStart(for: date("2026-06-18T13:00:00Z"))
        let comps = provider.calendar.dateComponents([.weekday], from: monday)
        #expect(comps.weekday == 2) // Monday
        #expect(provider.calendar.startOfDay(for: monday) == monday)
    }

    @Test func weekStartOnMondayIsSameDay() {
        let monday = provider.weekStart(for: date("2026-06-15T09:30:00Z"))
        let expected = provider.calendar.startOfDay(for: date("2026-06-15T00:00:00Z"))
        #expect(monday == expected)
    }

    @Test func relativeWeeksAreSevenDaysApart() {
        let weeks = provider.relativeWeeks(around: date("2026-06-17T00:00:00Z"))
        #expect(weeks.count == 3)
        #expect(provider.calendar.dateComponents([.day], from: weeks[0], to: weeks[1]).day == 7)
        #expect(provider.calendar.dateComponents([.day], from: weeks[1], to: weeks[2]).day == 7)
        // The middle week is this week's Monday.
        #expect(weeks[1] == provider.weekStart(for: date("2026-06-17T00:00:00Z")))
    }

    @Test func emptyWeekHasSevenOrderedDays() {
        let week = WeekPlan.empty(weekStart: date("2026-06-15T00:00:00Z"))
        #expect(week.days.map(\.weekday) == Weekday.allCases)
        #expect(week.days.allSatisfy { $0.content.isEmpty })
        #expect(week.unassigned.isEmpty)
    }
}
