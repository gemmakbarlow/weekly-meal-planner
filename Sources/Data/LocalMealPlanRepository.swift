import Foundation
import SwiftData

/// SwiftData record: one row per week, storing the `WeekPlan` as a JSON payload keyed by
/// its Monday `weekStart`. Storing JSON keeps the schema trivial and decoupled from the
/// rich `DayContent` enum, which SwiftData cannot model directly.
@Model
final class WeekPlanRecord {
    @Attribute(.unique) var weekStart: Date
    var payload: Data

    init(weekStart: Date, payload: Data) {
        self.weekStart = weekStart
        self.payload = payload
    }
}

/// SwiftData record for the single shared unassigned tray. There is only ever one row,
/// identified by a fixed key, storing the meals as a JSON payload.
@Model
final class TrayRecord {
    @Attribute(.unique) var key: String
    var payload: Data

    static let sharedKey = "shared-tray"

    init(payload: Data) {
        self.key = TrayRecord.sharedKey
        self.payload = payload
    }
}

/// SwiftData-backed implementation of `MealPlanRepository`.
struct LocalMealPlanRepository: MealPlanRepository {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func week(starting weekStart: Date) -> WeekPlan {
        let key = weekStart
        let descriptor = FetchDescriptor<WeekPlanRecord>(
            predicate: #Predicate { $0.weekStart == key }
        )
        if let record = try? context.fetch(descriptor).first,
           let plan = try? JSONDecoder().decode(WeekPlan.self, from: record.payload) {
            return plan
        }
        return .empty(weekStart: weekStart)
    }

    func save(_ week: WeekPlan) {
        guard let payload = try? JSONEncoder().encode(week) else { return }
        let key = week.weekStart
        let descriptor = FetchDescriptor<WeekPlanRecord>(
            predicate: #Predicate { $0.weekStart == key }
        )
        if let existing = try? context.fetch(descriptor).first {
            existing.payload = payload
        } else {
            context.insert(WeekPlanRecord(weekStart: week.weekStart, payload: payload))
        }
        try? context.save()
    }

    func loadTray() -> [Meal] {
        let key = TrayRecord.sharedKey
        let descriptor = FetchDescriptor<TrayRecord>(
            predicate: #Predicate { $0.key == key }
        )
        if let record = try? context.fetch(descriptor).first,
           let meals = try? JSONDecoder().decode([Meal].self, from: record.payload) {
            return meals
        }
        return []
    }

    func saveTray(_ meals: [Meal]) {
        guard let payload = try? JSONEncoder().encode(meals) else { return }
        let key = TrayRecord.sharedKey
        let descriptor = FetchDescriptor<TrayRecord>(
            predicate: #Predicate { $0.key == key }
        )
        if let existing = try? context.fetch(descriptor).first {
            existing.payload = payload
        } else {
            context.insert(TrayRecord(payload: payload))
        }
        try? context.save()
    }
}
