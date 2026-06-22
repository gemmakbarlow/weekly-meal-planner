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
    /// All three weeks are kept resident so the UI can switch between them freely.
    private(set) var weeks: [WeekPlan]
    /// Shared unassigned tray — the same across every week, so a meal staged here from one
    /// week can be dropped onto a day in another.
    private(set) var tray: [Meal]

    init(repository: MealPlanRepository,
         provider: WeekProvider = WeekProvider(),
         today: Date = Date()) {
        self.repository = repository
        self.provider = provider
        self.weekStarts = provider.relativeWeeks(around: today)
        self.weeks = weekStarts.map { repository.week(starting: $0) }
        self.tray = repository.loadTray()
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

    /// Copy a meal (e.g. from last week) into the shared tray as a fresh meal.
    func copyToTray(_ meal: Meal) {
        var copy = meal
        copy.id = UUID()
        tray.append(copy)
        repository.saveTray(tray)
    }

    // MARK: - Edits

    /// Mutate the selected week in place, then persist it.
    private func mutateWeek(_ change: (inout WeekPlan) -> Void) {
        change(&weeks[selection.rawValue])
        repository.save(weeks[selection.rawValue])
    }

    private func pushToTray(_ meal: Meal?) {
        guard let meal else { return }
        tray.append(meal)
        repository.saveTray(tray)
    }

    func setMeal(_ meal: Meal, on weekday: Weekday) { mutateWeek { $0.setMeal(meal, on: weekday) } }
    func setTakeout(note: String? = nil, on weekday: Weekday) { mutateWeek { $0.setTakeout(note: note, on: weekday) } }
    func setDiningOut(note: String? = nil, on weekday: Weekday) { mutateWeek { $0.setDiningOut(note: note, on: weekday) } }
    func clear(_ weekday: Weekday) { mutateWeek { $0.clear(weekday) } }

    /// Move a meal between two days of the selected week, bumping any displaced meal to the
    /// shared tray.
    func moveMeal(from source: Weekday, to target: Weekday) {
        guard source != target else { return }
        var week = weeks[selection.rawValue]
        guard let meal = week.removeMeal(from: source) else { return }
        let displaced = week.placeMeal(meal, on: target)
        weeks[selection.rawValue] = week
        repository.save(week)
        pushToTray(displaced)
    }

    /// Place a tray meal onto a day of the selected week (works for any week — this is what
    /// lets you stage in Current and drop into Next). Any displaced meal returns to the tray.
    func moveMealFromTray(mealID: UUID, to target: Weekday) {
        guard let idx = tray.firstIndex(where: { $0.id == mealID }) else { return }
        let meal = tray.remove(at: idx)
        var week = weeks[selection.rawValue]
        let displaced = week.placeMeal(meal, on: target)
        weeks[selection.rawValue] = week
        repository.save(week)
        tray.append(contentsOf: [displaced].compactMap { $0 })
        repository.saveTray(tray)
    }

    /// Move a meal off a day of the selected week and into the shared tray.
    func moveMealToTray(from source: Weekday) {
        var week = weeks[selection.rawValue]
        guard let meal = week.removeMeal(from: source) else { return }
        weeks[selection.rawValue] = week
        repository.save(week)
        pushToTray(meal)
    }
}
