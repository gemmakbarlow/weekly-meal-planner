import SwiftUI

/// A clean, print-friendly rendering of a week, used only for PDF export.
struct PrintableWeekView: View {
    let week: WeekPlan
    let provider: WeekProvider
    let weekTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Dinner Plan — \(weekTitle)")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.black)
            Text(rangeLabel)
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.3))
                .padding(.bottom, 16)

            ForEach(week.days) { day in
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading) {
                        Text(day.weekday.label)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                        Text(dateLabel(for: day.weekday))
                            .font(.system(size: 12))
                            .foregroundStyle(Color(white: 0.4))
                    }
                    .frame(width: 130, alignment: .leading)

                    Text(description(for: day.content))
                        .font(.system(size: 15))
                        .foregroundStyle(.black)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                Divider()
            }
        }
        .padding(36)
        .frame(width: 612, alignment: .leading) // US Letter width @72dpi
        .background(.white)
    }

    private var rangeLabel: String {
        let start = week.weekStart
        let end = provider.date(of: .sunday, inWeekStarting: start)
        return "\(start.formatted(.dateTime.month().day())) – \(end.formatted(.dateTime.month().day().year()))"
    }

    private func dateLabel(for weekday: Weekday) -> String {
        provider.date(of: weekday, inWeekStarting: week.weekStart)
            .formatted(.dateTime.month(.abbreviated).day())
    }

    private func description(for content: DayContent) -> String {
        switch content {
        case .empty:
            return "—"
        case let .meal(meal):
            return meal.notes.isEmpty ? meal.title : "\(meal.title) · \(meal.notes)"
        case let .takeout(note):
            return note.map { "Takeout · \($0)" } ?? "Takeout"
        case let .diningOut(note):
            return note.map { "Restaurant · \($0)" } ?? "Restaurant"
        }
    }
}
