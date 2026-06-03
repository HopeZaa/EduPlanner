import Combine
import Foundation

enum HomeworkSortOption: String, CaseIterable, Identifiable {
    case recent
    case name
    case date

    var id: String { rawValue }

    var title: String {
        switch self {
        case .recent:
            "Sort by Recent"
        case .name:
            "Sort by Name"
        case .date:
            "Sort by Date"
        }
    }
}

@MainActor
final class HomeworkListViewModel: ObservableObject {
    @Published var sortOption: HomeworkSortOption = .recent

    func sorted(_ items: [HomeworkItem]) -> [HomeworkItem] {
        switch sortOption {
        case .recent:
            items.sorted { $0.createdAt > $1.createdAt }
        case .name:
            items.sorted {
                $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }
        case .date:
            items.sorted { first, second in
                switch (first.dueDate, second.dueDate) {
                case let (firstDate?, secondDate?):
                    if firstDate == secondDate {
                        return first.createdAt > second.createdAt
                    }
                    return firstDate < secondDate
                case (_?, nil):
                    return true
                case (nil, _?):
                    return false
                case (nil, nil):
                    return first.createdAt > second.createdAt
                }
            }
        }
    }
}
