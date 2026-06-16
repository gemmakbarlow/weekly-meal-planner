import Foundation

/// Abstraction over week persistence. The UI and view models depend only on this
/// protocol so the v1 SwiftData store can later be swapped for a Firebase-backed one.
protocol MealPlanRepository {
    /// Returns the stored week for `weekStart`, or an empty week if none exists.
    func week(starting weekStart: Date) -> WeekPlan
    /// Persists `week`, keyed by its `weekStart`.
    func save(_ week: WeekPlan)
}
