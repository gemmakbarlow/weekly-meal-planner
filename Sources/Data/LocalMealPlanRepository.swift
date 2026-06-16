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
}
