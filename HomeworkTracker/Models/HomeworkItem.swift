import CoreData

@objc(HomeworkItem)
final class HomeworkItem: NSManagedObject, Identifiable {
    @NSManaged var id: UUID
    @NSManaged var title: String
    @NSManaged var dueDate: Date?
    @NSManaged var notes: String
    @NSManaged var isDone: Bool
    @NSManaged var createdAt: Date
}

extension HomeworkItem {
    @nonobjc class func fetchRequest() -> NSFetchRequest<HomeworkItem> {
        let request = NSFetchRequest<HomeworkItem>(entityName: "HomeworkItem")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HomeworkItem.createdAt, ascending: false)]
        return request
    }
}
