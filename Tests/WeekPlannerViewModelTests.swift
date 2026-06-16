import Testing
import Foundation
@testable import MealPlanner

/// In-memory fake so the view model can be tested without SwiftData.
final class FakeRepository: MealPlanRepository, @unchecked Sendable {
    var storage: [Date: WeekPlan] = [:]
    private(set) var saveCount = 0

    func week(starting weekStart: Date) -> WeekPlan {
        storage[weekStart] ?? .empty(weekStart: weekStart)
    }

    func save(_ week: WeekPlan) {
        storage[week.weekStart] = week
        saveCount += 1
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

    @Test func copyToThisWeekTrayAddsFreshMealAndPersists() {
        let (vm, repo) = makeVM()
        // Put a meal on last week directly via repository-backed state.
        vm.selectWeek(.last)
        let original = Meal(title: "Roast chicken", notes: "from last week")
        // Last week isn't editable through the normal path, so seed via copy source.
        vm.copyToThisWeekTray(original)

        let tray = vm.week(at: WeekSelection.this.rawValue).unassigned
        #expect(tray.count == 1)
        #expect(tray[0].title == "Roast chicken")
        #expect(tray[0].id != original.id) // fresh identity
        #expect(repo.week(starting: vm.weekStarts[WeekSelection.this.rawValue]).unassigned.count == 1)
    }

    @Test func editsArePerWeek() {
        let (vm, _) = makeVM()
        vm.setMeal(Meal(title: "This"), on: .monday)
        vm.selectWeek(.next)
        #expect(vm.activeWeek.content(for: .monday).isEmpty)
        vm.selectWeek(.this)
        #expect(vm.activeWeek.content(for: .monday).meal?.title == "This")
    }
}
