import Testing
import Foundation
import SwiftData
@testable import MealPlanner

@MainActor
struct LocalMealPlanRepositoryTests {
    private func makeRepo() throws -> LocalMealPlanRepository {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WeekPlanRecord.self, configurations: config)
        return LocalMealPlanRepository(context: ModelContext(container))
    }

    @Test func absentWeekReturnsEmpty() throws {
        let repo = try makeRepo()
        let start = Date(timeIntervalSince1970: 0)
        let week = repo.week(starting: start)
        #expect(week.weekStart == start)
        #expect(week.days.allSatisfy { $0.content.isEmpty })
    }

    @Test func saveThenLoadRoundTrips() throws {
        let repo = try makeRepo()
        let start = Date(timeIntervalSince1970: 1_000_000)
        var week = WeekPlan.empty(weekStart: start)
        week.setMeal(Meal(title: "Tacos", notes: "spicy", link: URL(string: "https://x.com")), on: .monday)
        week.setTakeout(note: "Thai", on: .friday)
        week.unassigned = [Meal(title: "Leftovers")]
        repo.save(week)

        let loaded = repo.week(starting: start)
        #expect(loaded == week)
    }

    @Test func saveTwiceUpdatesInPlace() throws {
        let repo = try makeRepo()
        let start = Date(timeIntervalSince1970: 2_000_000)
        var week = WeekPlan.empty(weekStart: start)
        week.setMeal(Meal(title: "First"), on: .monday)
        repo.save(week)

        week.setMeal(Meal(title: "Second"), on: .monday)
        repo.save(week)

        let loaded = repo.week(starting: start)
        #expect(loaded.content(for: .monday).meal?.title == "Second")
    }
}
