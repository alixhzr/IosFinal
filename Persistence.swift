//
//  Persistence.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        
        let habit = Habit(context: viewContext)
        habit.id = UUID()
        habit.title = "Drink water"
        habit.icon = "drop.fill"
        habit.colorHex = "#34C759"
        habit.createdAt = Date()

        let log = HabitLog(context: viewContext)
        log.id = UUID()
        log.date = Calendar.current.startOfDay(for: Date())
        log.isCompleted = true
        log.mood = 1
        log.habit = habit

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "HabitSnap")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
