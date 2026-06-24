import Testing
import Foundation
@testable import MealPlanner

struct WeekPlanMutationsTests {
    private func emptyWeek() -> WeekPlan {
        WeekPlan.empty(weekStart: Date(timeIntervalSince1970: 0))
    }

    @Test func setMealAndQuickActions() {
        var week = emptyWeek()
        let meal = Meal(title: "Tacos")
        week.setMeal(meal, on: .monday)
        #expect(week.content(for: .monday).meal == meal)

        week.setTakeout(note: "Thai", on: .tuesday)
        #expect(week.content(for: .tuesday) == .takeout(note: "Thai"))

        week.setDiningOut(note: "Anniversary", on: .wednesday)
        #expect(week.content(for: .wednesday) == .diningOut(note: "Anniversary"))

        week.clear(.monday)
        #expect(week.content(for: .monday).isEmpty)
    }

    @Test func placeMealOnEmptyDayReturnsNoDisplacement() {
        var week = emptyWeek()
        let meal = Meal(title: "Pasta")
        let displaced = week.placeMeal(meal, on: .friday)
        #expect(displaced == nil)
        #expect(week.content(for: .friday).meal == meal)
    }

    @Test func placeMealOnMealReturnsDisplacedMeal() {
        var week = emptyWeek()
        let a = Meal(title: "A")
        let b = Meal(title: "B")
        week.setMeal(b, on: .tuesday)
        let displaced = week.placeMeal(a, on: .tuesday)
        #expect(displaced == b)
        #expect(week.content(for: .tuesday).meal == a)
    }

    @Test func placeMealOnQuickActionDropsItWithoutDisplacement() {
        var week = emptyWeek()
        let meal = Meal(title: "Roast")
        week.setTakeout(on: .tuesday)
        let displaced = week.placeMeal(meal, on: .tuesday)
        #expect(displaced == nil) // quick action not preserved
        #expect(week.content(for: .tuesday).meal == meal)
    }

    @Test func removeMealReturnsAndClears() {
        var week = emptyWeek()
        let meal = Meal(title: "Curry")
        week.setMeal(meal, on: .thursday)
        let removed = week.removeMeal(from: .thursday)
        #expect(removed == meal)
        #expect(week.content(for: .thursday).isEmpty)
    }

    @Test func removeMealFromEmptyDayReturnsNil() {
        var week = emptyWeek()
        #expect(week.removeMeal(from: .thursday) == nil)
        #expect(week.removeMeal(from: .monday) == nil)
    }
}
