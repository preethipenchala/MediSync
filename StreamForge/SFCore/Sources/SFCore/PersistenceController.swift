import Foundation
import CoreData

public final class PersistenceController {
    public static let shared = PersistenceController(inMemory: true)

    public let container: NSPersistentContainer

    public init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "StreamForgeModel")
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }
        container.loadPersistentStores { desc, error in
            if let error = error {
                fatalError("Failed to load Core Data store: \(error)")
            }
        }
    }

    public var viewContext: NSManagedObjectContext { container.viewContext }

    public func save() throws {
        if viewContext.hasChanges {
            try viewContext.save()
        }
    }
}
