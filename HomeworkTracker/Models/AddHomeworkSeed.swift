import Foundation

struct AddHomeworkSeed: Identifiable {
    let id = UUID()
    let title: String
    let dueDate: Date?
    let notes: String

    var hasDueDate: Bool {
        dueDate != nil
    }

    static var blank: AddHomeworkSeed {
        AddHomeworkSeed(title: "", dueDate: Date(), notes: "")
    }

    static func cameraTitle(_ title: String) -> AddHomeworkSeed {
        AddHomeworkSeed(title: title, dueDate: nil, notes: "")
    }
}
