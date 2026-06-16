import SwiftUI

/// Top-level planner: a segmented week picker, three horizontally paged week views
/// (last / this / next), a toolbar Export action, and a sticky Unassigned tray pinned to
/// the bottom.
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
            VStack(spacing: 10) {
                weekPicker
                pages
                UnassignedTrayView(viewModel: viewModel) // sticky, always last
                    .padding(.horizontal)
                    .padding(.bottom, 8)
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
        Picker("Week", selection: selectionBinding) {
            ForEach(WeekSelection.allCases) { selection in
                Text(selection.label).tag(selection)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    private var pages: some View {
        TabView(selection: selectionBinding) {
            ForEach(WeekSelection.allCases) { selection in
                WeekPageView(
                    viewModel: viewModel,
                    weekIndex: selection.rawValue,
                    launcher: launcher,
                    presentEditor: { weekday, meal in
                        editorTarget = EditorTarget(weekday: weekday, meal: meal)
                    }
                )
                .tag(selection)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private var selectionBinding: Binding<WeekSelection> {
        Binding(
            get: { viewModel.selection },
            set: { viewModel.selectWeek($0) }
        )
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
