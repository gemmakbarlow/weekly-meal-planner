import SwiftUI

/// One weekday row. Renders its content, exposes add / quick-action / clear via a menu,
/// acts as a drag source (for meals) and a drop destination (applying the bump rule).
struct DayCardView: View {
    let day: DayPlan
    let dateLabel: String
    @Bindable var viewModel: WeekPlannerViewModel
    let launcher: DeepLinkLauncher
    /// Ask the parent to present the editor sheet for this weekday with an optional meal.
    let presentEditor: (Weekday, Meal?) -> Void

    @State private var isTargeted = false

    private var weekday: Weekday { day.weekday }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            header
            content
            Spacer(minLength: 0)
            menu
        }
        .padding(14)
        .background(isTargeted ? Theme.dropHighlight : Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                .stroke(isTargeted ? Theme.accent : Color.clear, lineWidth: 2)
        )
        .dropDestination(for: MealDragPayload.self) { payloads, _ in
            guard let payload = payloads.first else { return false }
            apply(payload)
            return true
        } isTargeted: { isTargeted = $0 }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(weekday.label)
                .font(.headline)
                .foregroundStyle(Theme.primaryText)
            Text(dateLabel)
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
        }
        .frame(width: 92, alignment: .leading)
    }

    @ViewBuilder
    private var content: some View {
        switch day.content {
        case .empty:
            Button {
                presentEditor(weekday, nil)
            } label: {
                Label("Add dinner", systemImage: "plus.circle")
                    .font(.subheadline)
                    .foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)

        case let .meal(meal):
            mealView(meal)

        case let .takeout(note):
            quickActionView(title: "Takeout", note: note, systemImage: "bag.fill",
                            linkLabel: "Open Seamless") { launcher.open(.seamless) }

        case let .diningOut(note):
            quickActionView(title: "Eating out", note: note, systemImage: "fork.knife",
                            linkLabel: "Open Resy") { launcher.open(.resy) }
        }
    }

    private func mealView(_ meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(meal.title)
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.primaryText)
            if !meal.notes.isEmpty {
                Text(meal.notes)
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }
            if let link = meal.link {
                Button {
                    launcher.open(link: link)
                } label: {
                    Label("Open link", systemImage: "link")
                        .font(.caption)
                }
                .tint(Theme.accent)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { presentEditor(weekday, meal) }
        .draggable(MealDragPayload(mealID: meal.id, origin: .day(weekday)))
    }

    private func quickActionView(title: String, note: String?, systemImage: String,
                                 linkLabel: String, openAction: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: systemImage)
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.primaryText)
            if let note, !note.isEmpty {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }
            Button(action: openAction) {
                Label(linkLabel, systemImage: "arrow.up.right.square")
                    .font(.caption)
            }
            .tint(Theme.accent)
        }
    }

    private var menu: some View {
        Menu {
            Button { presentEditor(weekday, day.content.meal) } label: {
                Label(day.content.isEmpty ? "Add dinner" : "Edit dinner", systemImage: "square.and.pencil")
            }
            Button { viewModel.setTakeout(on: weekday) } label: {
                Label("Takeout (Seamless)", systemImage: "bag")
            }
            Button { viewModel.setDiningOut(on: weekday) } label: {
                Label("Eating out (Resy)", systemImage: "fork.knife")
            }
            if !day.content.isEmpty {
                Divider()
                Button(role: .destructive) { viewModel.clear(weekday) } label: {
                    Label("Clear", systemImage: "trash")
                }
            }
        } label: {
            Image(systemName: "ellipsis.circle")
                .font(.title3)
                .foregroundStyle(Theme.accent)
        }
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
