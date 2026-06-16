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
    /// All three weeks are kept resident so the UI can page between them freely.
    private(set) var weeks: [WeekPlan]

    init(repository: MealPlanRepository,
         provider: WeekProvider = WeekProvider(),
         today: Date = Date()) {
        self.repository = repository
        self.provider = provider
        self.weekStarts = provider.relativeWeeks(around: today)
        self.weeks = weekStarts.map { repository.week(starting: $0) }
    }

    /// The week currently being viewed/edited.
    var activeWeek: WeekPlan { weeks[selection.rawValue] }

    func week(at index: Int) -> WeekPlan { weeks[index] }

    func selectWeek(_ selection: WeekSelection) {
        self.selection = selection
    }

    func date(of weekday: Weekday, weekStart: Date) -> Date {
        provider.date(of: weekday, inWeekStarting: weekStart)
    }

    /// Whether the given week may be edited. Last week is a read-only archive.
    func isEditable(weekIndex: Int) -> Bool {
        weekIndex != WeekSelection.last.rawValue
    }

    /// Copy a meal (e.g. from last week) into this week's Unassigned tray as a fresh meal.
    func copyToThisWeekTray(_ meal: Meal) {
        let thisIndex = WeekSelection.this.rawValue
        var copy = meal
        copy.id = UUID()
        weeks[thisIndex].unassigned.append(copy)
        repository.save(weeks[thisIndex])
    }

    // MARK: - Edits (mutate the selected week, then persist)

    private func mutate(_ change: (inout WeekPlan) -> Void) {
        change(&weeks[selection.rawValue])
        repository.save(weeks[selection.rawValue])
    }

    func setMeal(_ meal: Meal, on weekday: Weekday) { mutate { $0.setMeal(meal, on: weekday) } }
    func setTakeout(note: String? = nil, on weekday: Weekday) { mutate { $0.setTakeout(note: note, on: weekday) } }
    func setDiningOut(note: String? = nil, on weekday: Weekday) { mutate { $0.setDiningOut(note: note, on: weekday) } }
    func clear(_ weekday: Weekday) { mutate { $0.clear(weekday) } }
    func moveMeal(from source: Weekday, to target: Weekday) { mutate { $0.moveMeal(from: source, to: target) } }
    func moveMealFromTray(mealID: UUID, to target: Weekday) { mutate { $0.moveMealFromTray(mealID: mealID, to: target) } }
    func moveMealToTray(from source: Weekday) { mutate { $0.moveMealToTray(from: source) } }
}
