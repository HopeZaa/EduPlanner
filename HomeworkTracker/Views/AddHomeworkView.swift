import CoreData
import SwiftUI

struct AddHomeworkView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext

    @StateObject private var viewModel: AddHomeworkFormViewModel

    init(seed: AddHomeworkSeed) {
        _viewModel = StateObject(wrappedValue: AddHomeworkFormViewModel(seed: seed))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Title", text: $viewModel.title)
                        .textInputAutocapitalization(.words)

                    Toggle("Set Due Date", isOn: $viewModel.hasDueDate.animation())

                    if viewModel.hasDueDate {
                        DatePicker(
                            "Due Date",
                            selection: $viewModel.dueDate,
                            displayedComponents: .date
                        )
                    }
                }

                Section("Notes/Remarks") {
                    TextField("Notes/Remarks", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(5...9)
                }
            }
            .navigationTitle("Add Homework")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveHomework()
                    }
                    .fontWeight(.semibold)
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }

    private func saveHomework() {
        let draft = viewModel.makeDraft()
        let item = HomeworkItem(context: viewContext)
        item.id = UUID()
        item.title = draft.title
        item.dueDate = draft.dueDate
        item.notes = draft.notes
        item.isDone = false
        item.createdAt = Date()

        do {
            try viewContext.save()
            dismiss()
        } catch {
            assertionFailure("Failed to save homework: \(error.localizedDescription)")
        }
    }
}
