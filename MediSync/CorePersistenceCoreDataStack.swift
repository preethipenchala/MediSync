//
//  CoreDataStack.swift
//  MedSync Pro - Persistence Layer (iOS 16 Fallback)
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import CoreData

// MARK: - Core Data Stack (iOS 16 Fallback)

final class CoreDataStack {
    // MARK: - Singleton
    
    static let shared = CoreDataStack()
    
    // MARK: - Properties
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MediSync")
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    // MARK: - Initialization
    
    private init() {}
    
    // MARK: - Save Context
    
    func saveContext() {
        let context = viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("❌ Core Data save error: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

// Note: Core Data models would be defined in the .xcdatamodeld file
// For this project, we're using SwiftData as primary with Core Data as fallback
