//
//  HabitSnapApp.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI
import CoreData

@main
struct HabitSnapApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
