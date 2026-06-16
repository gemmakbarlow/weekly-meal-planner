import SwiftUI

/// Sheet for creating or editing a meal: title, notes, and an optional tappable link.
struct MealEditorView: View {
    let weekday: Weekday
    @State private var title: String
    @State private var notes: String
    @State private var linkText: String
    private let existingID: UUID?
    let onSave: (Meal) -> Void

    @Environment(\.dismiss) private var dismiss

    init(weekday: Weekday, meal: Meal?, onSave: @escaping (Meal) -> Void) {
        self.weekday = weekday
        self.existingID = meal?.id
        self.onSave = onSave
        _title = State(initialValue: meal?.title ?? "")
        _notes = State(initialValue: meal?.notes ?? "")
        _linkText = State(initialValue: meal?.link?.absoluteString ?? "")
    }

    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Meal") {
                    TextField("Title", text: $title)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
                Section("Link") {
                    TextField("https://…", text: $linkText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                }
            }
            .navigationTitle("\(weekday.label) dinner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(trimmedTitle.isEmpty)
                }
            }
        }
        .tint(Theme.accent)
    }

    private func save() {
        let trimmedLink = linkText.trimmingCharacters(in: .whitespacesAndNewlines)
        let meal = Meal(
            id: existingID ?? UUID(),
            title: trimmedTitle,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            link: trimmedLink.isEmpty ? nil : URL(string: trimmedLink)
        )
        onSave(meal)
        dismiss()
    }
}
