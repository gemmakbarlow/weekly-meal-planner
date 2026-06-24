import SwiftUI

/// One swipeable week page: seven fixed weekday rows in a List (so each row gets native
/// swipe actions). Days never reorder.
struct WeekPageView: View {
    @Bindable var viewModel: WeekPlannerViewModel
    let weekIndex: Int
    let launcher: DeepLinkLauncher
    let presentEditor: (Weekday, Meal?) -> Void

    private var week: WeekPlan { viewModel.week(at: weekIndex) }

    var body: some View {
        List {
            ForEach(week.days) { day in
                DayCardView(
                    day: day,
                    dateLabel: dateLabel(for: day.weekday),
                    isEditable: viewModel.isEditable(weekIndex: weekIndex),
                    viewModel: viewModel,
                    launcher: launcher,
                    presentEditor: presentEditor
                )
                .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
    }

    private func dateLabel(for weekday: Weekday) -> String {
        viewModel.date(of: weekday, weekStart: week.weekStart)
            .formatted(.dateTime.month(.abbreviated).day())
    }
}
