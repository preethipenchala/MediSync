import Foundation
import CoreData
import SFDomain
import SFCore

public final class CoreDataRepository {
    private let container: NSPersistentContainer

    public init(container: NSPersistentContainer = PersistenceController.shared.container) {
        self.container = container
    }

    public func saveSampleMedia(_ items: [MediaItem]) async throws {
        try await container.performBackgroundTask { ctx in
            // Minimal demo: create a simple entity
            // In this scaffold we don't have generated NSManagedObject classes; this is a placeholder to demonstrate background save
            try? ctx.obtainPermanentIDs(for: [])
            if ctx.hasChanges { try? ctx.save() }
        }
    }
}
