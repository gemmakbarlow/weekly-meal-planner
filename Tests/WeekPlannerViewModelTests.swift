import Testing
import Foundation
@testable import MealPlanner

/// In-memory fake so the view model can be tested without SwiftData.
final class FakeRepository: MealPlanRepository, @unchecked Sendable {
    var storage: [Date: WeekPlan] = [:]
    var trayStorage: [Meal] = []
    private(set) var saveCount = 0
    private(set) var saveTrayCount = 0

    func week(starting weekStart: Date) -> WeekPlan {
        storage[weekStart] ?? .empty(weekStart: weekStart)
    }

    func save(_ week: WeekPlan) {
        storage[week.weekStart] = week
        saveCount += 1
    }

    func loadTray() -> [Meal] { trayStorage }

    func saveTray(_ meals: [Meal]) {
        trayStorage = meals
        saveTrayCount += 1
    }
}

@MainActor
struct WeekPlannerViewModelTests {
    private func makeVM() -> (WeekPlannerViewModel, FakeRepository) {
        let repo = FakeRepository()
        let vm = WeekPlannerViewModel(repository: repo, today: Date(timeIntervalSince1970: 1_700_000_000))
        return (vm, repo)
    }

    @Test func initLoadsThisWeek() {
        let (vm, _) = makeVM()
        #expect(vm.selection == .this)
        #expect(vm.activeWeek.weekStart == vm.weekStarts[1])
    }

    @Test func selectWeekSwapsActiveWeek() {
        let (vm, _) = makeVM()
        vm.selectWeek(.next)
        #expect(vm.activeWeek.weekStart == vm.weekStarts[2])
        vm.selectWeek(.last)
        #expect(vm.activeWeek.weekStart == vm.weekStarts[0])
    }

    @Test func editsPersistThroughRepository() {
        let (vm, repo) = makeVM()
        vm.setMeal(Meal(title: "Stir fry"), on: .monday)
        #expect(repo.saveCount == 1)
        #expect(repo.week(starting: vm.weekStarts[1]).content(for: .monday).meal?.title == "Stir fry")
    }

    @Test func lastWeekIsNotEditable() {
        let (vm, _) = makeVM()
        #expect(vm.isEditable(weekIndex: WeekSelection.last.rawValue) == false)
        #expect(vm.isEditable(weekIndex: WeekSelection.this.rawValue))
        #expect(vm.isEditable(weekIndex: WeekSelection.next.rawValue))
    }

    @Test func editsArePerWeek() {
        let (vm, _) = makeVM()
        vm.setMeal(Meal(title: "This"), on: .monday)
        vm.selectWeek(.next)
        #expect(vm.activeWeek.content(for: .monday).isEmpty)
        vm.selectWeek(.this)
        #expect(vm.activeWeek.content(for: .monday).meal?.title == "This")
    }

    @Test func movingMealToTrayClearsDayAndPersistsTray() {
        let (vm, repo) = makeVM()
        vm.setMeal(Meal(title: "Curry"), on: .thursday)
        vm.moveMealToTray(from: .thursday)
        #expect(vm.activeWeek.content(for: .thursday).isEmpty)
        #expect(vm.tray.map(\.title) == ["Curry"])
        #expect(repo.trayStorage.map(\.title) == ["Curry"])
    }

    @Test func trayIsSharedAcrossWeeks() {
        let (vm, _) = makeVM()
        // Stage a meal from this week...
        vm.setMeal(Meal(title: "Lasagne"), on: .monday)
        vm.moveMealToTray(from: .monday)
        let mealID = vm.tray[0].id

        // ...switch to next week and drop it onto a day there.
        vm.selectWeek(.next)
        vm.moveMealFromTray(mealID: mealID, to: .friday)

        #expect(vm.tray.isEmpty)
        #expect(vm.activeWeek.content(for: .friday).meal?.title == "Lasagne")
        // This week is untouched.
        vm.selectWeek(.this)
        #expect(vm.activeWeek.content(for: .monday).isEmpty)
    }

    @Test func placingTrayMealOntoOccupiedDayBumpsToTray() {
        let (vm, _) = makeVM()
        vm.setMeal(Meal(title: "Existing"), on: .sunday)
        vm.copyToTray(Meal(title: "FromTray"))
        let trayID = vm.tray[0].id
        vm.moveMealFromTray(mealID: trayID, to: .sunday)
        #expect(vm.activeWeek.content(for: .sunday).meal?.title == "FromTray")
        #expect(vm.tray.map(\.title) == ["Existing"])
    }

    @Test func copyToTrayAddsFreshMeal() {
        let (vm, repo) = makeVM()
        let original = Meal(title: "Roast chicken", notes: "from last week")
        vm.copyToTray(original)
        #expect(vm.tray.count == 1)
        #expect(vm.tray[0].title == "Roast chicken")
        #expect(vm.tray[0].id != original.id) // fresh identity
        #expect(repo.trayStorage.count == 1)
    }
}
