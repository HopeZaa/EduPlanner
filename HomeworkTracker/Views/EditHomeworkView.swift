import CoreData
import SwiftUI

struct EditHomeworkView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext

    @ObservedObject var item: HomeworkItem

    @State private var title: String
    @State private var hasDueDate: Bool
    @State private var dueDate: Date
    @State private var notes: String
    @State private var isDone: Bool

    init(item: HomeworkItem) {
        self.item = item
        _title = State(initialValue: item.title)
        _hasDueDate = State(initialValue: item.dueDate != nil)
        _dueDate = State(initialValue: item.dueDate ?? Date())
        _notes = State(initialValue: item.notes)
        _isDone = State(initialValue: item.isDone)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Title", text: $title)
                        .textInputAutocapitalization(.words)

                    Toggle("Set Due Date", isOn: $hasDueDate.animation())

                    if hasDueDate {
                        DatePicker(
                            "Due Date",
                            selection: $dueDate,
                            displayedComponents: .date
                        )
                    }

                    Toggle("Done", isOn: $isDone)
                }

                Section("Notes/Remarks") {
                    TextField("Notes/Remarks", text: $notes, axis: .vertical)
                        .lineLimit(5...9)
                }
            }
            .navigationTitle("Edit Homework")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
        }
    }

    private func saveChanges() {
        item.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        item.dueDate = hasDueDate ? dueDate : nil
        item.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        item.isDone = isDone

        do {
            try viewContext.save()
            dismiss()
        } catch {
            assertionFailure("Failed to update homework: \(error.localizedDescription)")
        }
    }
}
