//
//  DataAdminService.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import Foundation
import CoreData

@MainActor
final class DataAdminService {
    static let shared = DataAdminService()
    private init() {}

    func seedDemoData(context: NSManagedObjectContext) {
        let demo = [
            ("Drink water", "drop.fill", "#34C759"),
            ("Read 10 pages", "book.fill", "#0A84FF"),
            ("Workout", "flame.fill", "#FF3B30"),
            ("Meditation", "brain.head.profile", "#BF5AF2")
        ]

        for (title, icon, hex) in demo {
            let h = Habit(context: context)
            h.id = UUID()
            h.title = title
            h.icon = icon
            h.colorHex = hex
            h.createdAt = Date()

            
            h.reminderTime = nil
            h.targetDate = Calendar.current.date(byAdding: .day, value: 30, to: Date())

        }

        save(context)
    }

    func resetAllData(context: NSManagedObjectContext) {
        
        let logReq: NSFetchRequest<NSFetchRequestResult> = HabitLog.fetchRequest()
        let logDelete = NSBatchDeleteRequest(fetchRequest: logReq)
        _ = try? context.execute(logDelete)

        
        let habitReq: NSFetchRequest<NSFetchRequestResult> = Habit.fetchRequest()
        let habitDelete = NSBatchDeleteRequest(fetchRequest: habitReq)
        _ = try? context.execute(habitDelete)

        save(context)
    }

    private func save(_ context: NSManagedObjectContext) {
        do { try context.save() } catch { print("Admin save error:", error) }
    }
}
