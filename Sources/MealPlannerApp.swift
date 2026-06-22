import SwiftUI
import SwiftData

@main
struct MealPlannerApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: WeekPlanRecord.self, TrayRecord.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(repository: LocalMealPlanRepository(context: container.mainContext))
        }
    }
}

/// Owns the view model so it survives view redraws.
private struct RootView: View {
    @State private var viewModel: WeekPlannerViewModel

    init(repository: MealPlanRepository) {
        _viewModel = State(initialValue: WeekPlannerViewModel(repository: repository))
    }

    var body: some View {
        WeekPlannerView(viewModel: viewModel)
    }
}
