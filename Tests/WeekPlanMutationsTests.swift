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

    @Test func moveMealToEmptyDay() {
        var week = emptyWeek()
        let meal = Meal(title: "Pasta")
        week.setMeal(meal, on: .monday)
        week.moveMeal(from: .monday, to: .friday)
        #expect(week.content(for: .monday).isEmpty)
        #expect(week.content(for: .friday).meal == meal)
        #expect(week.unassigned.isEmpty)
    }

    @Test func moveMealOntoMealBumpsTargetToTray() {
        var week = emptyWeek()
        let a = Meal(title: "A")
        let b = Meal(title: "B")
        week.setMeal(a, on: .monday)
        week.setMeal(b, on: .tuesday)
        week.moveMeal(from: .monday, to: .tuesday)
        #expect(week.content(for: .tuesday).meal == a)
        #expect(week.content(for: .monday).isEmpty)
        #expect(week.unassigned == [b]) // displaced meal preserved
    }

    @Test func moveMealOntoQuickActionDropsQuickAction() {
        var week = emptyWeek()
        let meal = Meal(title: "Roast")
        week.setMeal(meal, on: .monday)
        week.setTakeout(on: .tuesday)
        week.moveMeal(from: .monday, to: .tuesday)
        #expect(week.content(for: .tuesday).meal == meal)
        #expect(week.unassigned.isEmpty) // quick action not preserved
    }

    @Test func moveFromTrayAppliesBumpRule() {
        var week = emptyWeek()
        let existing = Meal(title: "Existing")
        let trayMeal = Meal(title: "Tray")
        week.setMeal(existing, on: .sunday)
        week.unassigned = [trayMeal]
        week.moveMealFromTray(mealID: trayMeal.id, to: .sunday)
        #expect(week.content(for: .sunday).meal == trayMeal)
        #expect(week.unassigned == [existing])
    }

    @Test func moveMealToTrayLeavesDayEmpty() {
        var week = emptyWeek()
        let meal = Meal(title: "Curry")
        week.setMeal(meal, on: .thursday)
        week.moveMealToTray(from: .thursday)
        #expect(week.content(for: .thursday).isEmpty)
        #expect(week.unassigned == [meal])
    }
}
