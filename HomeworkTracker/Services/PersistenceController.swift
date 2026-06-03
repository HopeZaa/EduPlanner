import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(
            name: "HomeworkTracker",
            managedObjectModel: Self.makeManagedObjectModel()
        )

        let storeDescription = NSPersistentStoreDescription()
        if inMemory {
            storeDescription.url = URL(fileURLWithPath: "/dev/null")
        } else {
            storeDescription.url = Self.persistentStoreURL()
        }
        storeDescription.shouldAddStoreAsynchronously = false
        storeDescription.shouldInferMappingModelAutomatically = true
        storeDescription.shouldMigrateStoreAutomatically = true
        container.persistentStoreDescriptions = [storeDescription]

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Unable to load CoreData store: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    private static func persistentStoreURL() -> URL {
        let fileManager = FileManager.default
        let applicationSupportURL = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]
        let directoryURL = applicationSupportURL.appendingPathComponent("HomeworkTracker", isDirectory: true)

        do {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        } catch {
            fatalError("Unable to create CoreData directory: \(error.localizedDescription)")
        }

        return directoryURL.appendingPathComponent("HomeworkTracker.sqlite")
    }

    private static func makeManagedObjectModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        let homeworkEntity = NSEntityDescription()
        homeworkEntity.name = "HomeworkItem"
        homeworkEntity.managedObjectClassName = NSStringFromClass(HomeworkItem.self)
        homeworkEntity.properties = [
            attribute("id", type: .UUIDAttributeType),
            attribute("title", type: .stringAttributeType),
            attribute("dueDate", type: .dateAttributeType, isOptional: true),
            attribute("notes", type: .stringAttributeType),
            attribute("isDone", type: .booleanAttributeType, defaultValue: false),
            attribute("createdAt", type: .dateAttributeType)
        ]

        model.entities = [homeworkEntity]
        return model
    }

    private static func attribute(
        _ name: String,
        type: NSAttributeType,
        isOptional: Bool = false,
        defaultValue: Any? = nil
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = isOptional
        attribute.defaultValue = defaultValue
        return attribute
    }
}
