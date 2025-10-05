//
//  CoreDataStack.swift
//  PersonApp
//
//  Created by Quinton Clifton on 10/5/25.
//

import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack()

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "PersonApp")
        container.loadPersistentStores { _, error in
            if let error = error { fatalError("Unresolved error \(error)") }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()

    var context: NSManagedObjectContext { persistentContainer.viewContext }

    func saveIfNeeded() {
        guard context.hasChanges else { return }
        do { try context.save() } catch { print("CoreData save error:", error) }
    }
}
