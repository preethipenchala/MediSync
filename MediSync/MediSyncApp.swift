//
//  MediSyncApp.swift
//  MediSync
//

import SwiftUI
import CoreData

@main
struct MediSyncApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(AppCoordinator.shared)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
