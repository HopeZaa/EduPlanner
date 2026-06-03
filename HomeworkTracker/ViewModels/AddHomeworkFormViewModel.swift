import Combine
import Foundation

@MainActor
final class AddHomeworkFormViewModel: ObservableObject {
    @Published var title: String
    @Published var hasDueDate: Bool
    @Published var dueDate: Date
    @Published var notes: String

    init(seed: AddHomeworkSeed) {
        title = seed.title
        hasDueDate = seed.hasDueDate
        dueDate = seed.dueDate ?? Date()
        notes = seed.notes
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func makeDraft() -> HomeworkDraft {
        HomeworkDraft(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            dueDate: hasDueDate ? dueDate : nil,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
