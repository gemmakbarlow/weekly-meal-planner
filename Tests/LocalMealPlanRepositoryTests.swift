import Testing
import Foundation
import SwiftData
@testable import MealPlanner

@MainActor
struct LocalMealPlanRepositoryTests {
    private func makeRepo() throws -> LocalMealPlanRepository {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WeekPlanRecord.self, TrayRecord.self, configurations: config)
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
        repo.save(week)

        let loaded = repo.week(starting: start)
        #expect(loaded == week)
    }

    @Test func trayRoundTrips() throws {
        let repo = try makeRepo()
        #expect(repo.loadTray().isEmpty)
        let meals = [Meal(title: "Leftovers"), Meal(title: "Soup", notes: "freeze half")]
        repo.saveTray(meals)
        #expect(repo.loadTray() == meals)

        repo.saveTray([meals[0]]) // updates in place
        #expect(repo.loadTray() == [meals[0]])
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
