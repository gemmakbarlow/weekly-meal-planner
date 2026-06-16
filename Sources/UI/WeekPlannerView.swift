import SwiftUI

/// Top-level planner: week picker, seven fixed weekday cards, the unassigned tray, and a
/// toolbar Export action. Days never reorder.
struct WeekPlannerView: View {
    @Bindable var viewModel: WeekPlannerViewModel
    private let launcher = DeepLinkLauncher()

    @State private var editorTarget: EditorTarget?
    @State private var shareItem: ShareItem?

    /// Identifies which day's editor sheet is open.
    private struct EditorTarget: Identifiable {
        let weekday: Weekday
        let meal: Meal?
        var id: Int { weekday.rawValue }
    }

    private struct ShareItem: Identifiable {
        let url: URL
        var id: URL { url }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                weekPicker
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(viewModel.activeWeek.days) { day in
                            DayCardView(
                                day: day,
                                dateLabel: dateLabel(for: day.weekday),
                                viewModel: viewModel,
                                launcher: launcher,
                                presentEditor: { weekday, meal in
                                    editorTarget = EditorTarget(weekday: weekday, meal: meal)
                                }
                            )
                        }
                        UnassignedTrayView(viewModel: viewModel)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .background(Theme.background)
            .navigationTitle("Dinner Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        exportPDF()
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                    .tint(Theme.accent)
                }
            }
            .sheet(item: $editorTarget) { target in
                MealEditorView(weekday: target.weekday, meal: target.meal) { meal in
                    viewModel.setMeal(meal, on: target.weekday)
                }
            }
            .sheet(item: $shareItem) { item in
                ShareSheet(items: [item.url])
            }
        }
        .tint(Theme.accent)
    }

    private var weekPicker: some View {
        Picker("Week", selection: Binding(
            get: { viewModel.selection },
            set: { viewModel.selectWeek($0) }
        )) {
            ForEach(WeekSelection.allCases) { selection in
                Text(selection.label).tag(selection)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    private func dateLabel(for weekday: Weekday) -> String {
        let date = viewModel.date(of: weekday)
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    private func exportPDF() {
        let url = PDFExporter.makePDF(
            for: viewModel.activeWeek,
            provider: viewModel.provider,
            weekTitle: viewModel.selection.label
        )
        shareItem = ShareItem(url: url)
    }
}
