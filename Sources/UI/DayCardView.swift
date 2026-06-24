import SwiftUI

/// One weekday row inside a week's List. The whole row is the drag target/source for a
/// meal; edit/quick-actions/clear are exposed via swipe actions (no inline icons).
struct DayCardView: View {
    let day: DayPlan
    let dateLabel: String
    /// When false (last week), the row is a read-only archive: no edit/clear/quick-action/
    /// drag, only a Copy action on meals.
    let isEditable: Bool
    @Bindable var viewModel: WeekPlannerViewModel
    let launcher: DeepLinkLauncher
    /// Ask the parent to present the editor sheet for this weekday with an optional meal.
    let presentEditor: (Weekday, Meal?) -> Void

    @State private var isTargeted = false

    private var weekday: Weekday { day.weekday }
    private var rowMinHeight: CGFloat { day.content.meal != nil ? 88 : 56 }

    /// Takeout / Restaurant cells are purple; everything else is the light-blue card.
    private var isQuickAction: Bool {
        switch day.content {
        case .takeout, .diningOut: return true
        case .empty, .meal: return false
        }
    }
    private var baseBackground: Color {
        isQuickAction ? Theme.quickActionBackground : Theme.cardBackground
    }

    @ViewBuilder
    var body: some View {
        if isEditable {
            editableCard
        } else {
            readOnlyCard
        }
    }

    /// Editable week: drag source, drop target, and edit/clear/quick-action swipes.
    private var editableCard: some View {
        draggableCard
            .dropDestination(for: MealDragPayload.self) { payloads, _ in
                guard let payload = payloads.first else { return false }
                apply(payload)
                return true
            } isTargeted: { isTargeted = $0 }
            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                // Edit only applies to meals (and adding to empty days); takeout/restaurant
                // cells expose just Clear.
                if !isQuickAction {
                    Button {
                        presentEditor(weekday, day.content.meal)
                    } label: {
                        Label(day.content.isEmpty ? "Add" : "Edit", systemImage: "square.and.pencil")
                    }
                    .tint(Theme.accent)
                }
                if !day.content.isEmpty {
                    Button(role: .destructive) { viewModel.clear(weekday) } label: {
                        Label("Clear", systemImage: "trash")
                    }
                }
            }
            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                Button { viewModel.setTakeout(on: weekday) } label: {
                    Label("Takeout", systemImage: "bag")
                }
                .tint(Theme.accent)
                Button { viewModel.setDiningOut(on: weekday) } label: {
                    Label("Restaurant", systemImage: "fork.knife")
                }
                .tint(.teal)
            }
    }

    /// Read-only week (last week): no edit, drag, or swipe actions.
    private var readOnlyCard: some View {
        card
    }

    /// The styled card, made draggable only when it holds a meal.
    @ViewBuilder
    private var draggableCard: some View {
        if let meal = day.content.meal {
            card.draggable(MealDragPayload(mealID: meal.id, origin: .day(weekday)))
        } else {
            card
        }
    }

    private var card: some View {
        HStack(alignment: .center, spacing: 12) {
            if day.content.isEmpty {
                header(fullWidth: true)
            } else {
                header(fullWidth: false)
                content
                Spacer(minLength: 0)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: rowMinHeight, alignment: .leading)
        .background(isTargeted ? Theme.dropHighlight : baseBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                .stroke(isTargeted ? Theme.accent : Color.clear, lineWidth: 2)
        )
        .contentShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .onTapGesture {
            if isEditable, day.content.meal != nil || day.content.isEmpty {
                presentEditor(weekday, day.content.meal)
            }
        }
    }

    @ViewBuilder
    private func header(fullWidth: Bool) -> some View {
        let stack = VStack(alignment: .leading, spacing: 2) {
            // Empty cells (full width) show the full name; cells with content use the
            // compact label so the narrow column leaves room for the meal/quick action.
            Text(fullWidth ? weekday.label : weekday.shortLabel)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.primaryText)
            Text(dateLabel)
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
        }
        if fullWidth {
            stack.frame(maxWidth: .infinity, alignment: .leading)
        } else {
            stack.frame(width: 68, alignment: .leading)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch day.content {
        case .empty:
            Text("—")
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)

        case let .meal(meal):
            mealView(meal)

        case let .takeout(note):
            quickActionView(title: "Takeout", note: note, systemImage: "bag.fill",
                            linkLabel: "Seamless") { launcher.open(.seamless) }

        case let .diningOut(note):
            quickActionView(title: "Restaurant", note: note, systemImage: "fork.knife",
                            linkLabel: "Resy") { launcher.open(.resy) }
        }
    }

    private func mealView(_ meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(meal.title)
                .font(.title3.weight(.medium))
                .foregroundStyle(Theme.primaryText)
            if !meal.notes.isEmpty {
                Text(meal.notes)
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
            }
            if let link = meal.link {
                Button {
                    launcher.open(link: link)
                } label: {
                    Label("Open link", systemImage: "link")
                        .font(.footnote)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Theme.accent)
            }
        }
    }

    private func quickActionView(title: String, note: String?, systemImage: String,
                                 linkLabel: String, openAction: @escaping () -> Void) -> some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Label(title, systemImage: systemImage)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Theme.primaryText)
                    .lineLimit(1)
                if let note, !note.isEmpty {
                    Text(note)
                        .font(.subheadline)
                        .foregroundStyle(Theme.secondaryText)
                }
            }
            Spacer(minLength: 8)
            Button(action: openAction) {
                HStack(spacing: 4) {
                    Text(linkLabel)
                    Image(systemName: "arrow.up.right")
                }
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .fixedSize()
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.quickActionAccent)
            .controlSize(.small)
        }
        .frame(maxWidth: .infinity)
    }

    private func apply(_ payload: MealDragPayload) {
        switch payload.origin {
        case let .day(source):
            viewModel.moveMeal(from: source, to: weekday)
        case .tray:
            viewModel.moveMealFromTray(mealID: payload.mealID, to: weekday)
        }
    }
}
