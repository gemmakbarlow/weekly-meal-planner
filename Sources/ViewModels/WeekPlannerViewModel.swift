import Foundation
import Observation

/// Drives the planner UI. Holds the three available weeks (last/this/next), the active
/// selection, and routes every edit through the domain mutations followed by a repository
/// save. UI binds to `activeWeek`.
@Observable
@MainActor
final class WeekPlannerViewModel {
    private let repository: MealPlanRepository
    let provider: WeekProvider

    /// Monday dates for [last, this, next].
    let weekStarts: [Date]
    var selection: WeekSelection = .this
    private(set) var activeWeek: WeekPlan

    init(repository: MealPlanRepository,
         provider: WeekProvider = WeekProvider(),
         today: Date = Date()) {
        self.repository = repository
        self.provider = provider
        self.weekStarts = provider.relativeWeeks(around: today)
        self.activeWeek = repository.week(starting: weekStarts[WeekSelection.this.rawValue])
    }

    func selectWeek(_ selection: WeekSelection) {
        self.selection = selection
        activeWeek = repository.week(starting: weekStarts[selection.rawValue])
    }

    func date(of weekday: Weekday) -> Date {
        provider.date(of: weekday, inWeekStarting: activeWeek.weekStart)
    }

    // MARK: - Edits (mutate then persist)

    private func mutate(_ change: (inout WeekPlan) -> Void) {
        change(&activeWeek)
        repository.save(activeWeek)
    }

    func setMeal(_ meal: Meal, on weekday: Weekday) { mutate { $0.setMeal(meal, on: weekday) } }
    func setTakeout(note: String? = nil, on weekday: Weekday) { mutate { $0.setTakeout(note: note, on: weekday) } }
    func setDiningOut(note: String? = nil, on weekday: Weekday) { mutate { $0.setDiningOut(note: note, on: weekday) } }
    func clear(_ weekday: Weekday) { mutate { $0.clear(weekday) } }
    func moveMeal(from source: Weekday, to target: Weekday) { mutate { $0.moveMeal(from: source, to: target) } }
    func moveMealFromTray(mealID: UUID, to target: Weekday) { mutate { $0.moveMealFromTray(mealID: mealID, to: target) } }
    func moveMealToTray(from source: Weekday) { mutate { $0.moveMealToTray(from: source) } }
}
