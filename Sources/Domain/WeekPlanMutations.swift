import Foundation

/// All mutations to a single week. Pure value-semantic operations so they can be unit
/// tested without any UI or persistence. The unassigned tray is owned by the view model
/// (it is shared across weeks), so the "bump" operations here return the displaced meal
/// rather than storing it; the caller decides to push it onto the shared tray.
extension WeekPlan {
    mutating func setMeal(_ meal: Meal, on weekday: Weekday) {
        days[index(of: weekday)].content = .meal(meal)
    }

    mutating func setTakeout(note: String? = nil, on weekday: Weekday) {
        days[index(of: weekday)].content = .takeout(note: note)
    }

    mutating func setDiningOut(note: String? = nil, on weekday: Weekday) {
        days[index(of: weekday)].content = .diningOut(note: note)
    }

    mutating func clear(_ weekday: Weekday) {
        days[index(of: weekday)].content = .empty
    }

    /// Place `meal` on `weekday`, returning whatever meal was displaced (a `.meal` is
    /// returned so the caller can re-home it; a quick action is simply dropped → nil).
    @discardableResult
    mutating func placeMeal(_ meal: Meal, on weekday: Weekday) -> Meal? {
        let displaced = content(for: weekday).meal
        days[index(of: weekday)].content = .meal(meal)
        return displaced
    }

    /// Remove and return the meal on `weekday` (clearing the day), or nil if it has none.
    @discardableResult
    mutating func removeMeal(from weekday: Weekday) -> Meal? {
        guard let meal = content(for: weekday).meal else { return nil }
        clear(weekday)
        return meal
    }
}
