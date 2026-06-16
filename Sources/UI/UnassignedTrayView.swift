import SwiftUI

/// Horizontal shelf of meals that have been bumped or staged. Meals drag out onto days;
/// a meal dragged from a day drops here to be unassigned.
struct UnassignedTrayView: View {
    @Bindable var viewModel: WeekPlannerViewModel
    @State private var isTargeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Unassigned")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.secondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    if viewModel.activeWeek.unassigned.isEmpty {
                        Text("Drag a meal here to unassign it")
                            .font(.caption)
                            .foregroundStyle(Theme.secondaryText)
                            .padding(.vertical, 8)
                    }
                    ForEach(viewModel.activeWeek.unassigned) { meal in
                        Text(meal.title)
                            .font(.subheadline)
                            .foregroundStyle(Theme.primaryText)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Theme.cardBackground)
                            .clipShape(Capsule())
                            .draggable(MealDragPayload(mealID: meal.id, origin: .tray))
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(isTargeted ? Theme.dropHighlight : Color(white: 0.97))
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .dropDestination(for: MealDragPayload.self) { payloads, _ in
            guard let payload = payloads.first,
                  case let .day(source) = payload.origin else { return false }
            viewModel.moveMealToTray(from: source)
            return true
        } isTargeted: { isTargeted = $0 }
    }
}
