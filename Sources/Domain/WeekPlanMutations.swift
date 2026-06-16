import Foundation

/// All mutations to a week. Pure value-semantic operations so they can be unit-tested
/// without any UI or persistence. The bump rule is the heart of drag-and-drop:
/// a displaced *meal* is preserved in the unassigned tray; a displaced *quick action*
/// is simply dropped (it is one tap to redo).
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

    /// Place `meal` on `weekday`, bumping whatever is already there per the bump rule.
    private mutating func place(_ meal: Meal, on weekday: Weekday) {
        let existing = content(for: weekday)
        if let bumped = existing.meal {
            unassigned.append(bumped)
        }
        days[index(of: weekday)].content = .meal(meal)
    }

    /// Drag a meal from one day to another.
    mutating func moveMeal(from source: Weekday, to target: Weekday) {
        guard source != target, let meal = content(for: source).meal else { return }
        clear(source)
        place(meal, on: target)
    }

    /// Drag a meal out of the tray onto a day.
    mutating func moveMealFromTray(mealID: UUID, to target: Weekday) {
        guard let idx = unassigned.firstIndex(where: { $0.id == mealID }) else { return }
        let meal = unassigned.remove(at: idx)
        place(meal, on: target)
    }

    /// Drag a meal off a day and into the tray.
    mutating func moveMealToTray(from source: Weekday) {
        guard let meal = content(for: source).meal else { return }
        clear(source)
        unassigned.append(meal)
    }
}
