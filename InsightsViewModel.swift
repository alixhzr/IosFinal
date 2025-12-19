//
//  InsightsViewModel.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import Foundation
import CoreData
import Combine

struct DailyStat: Identifiable {
    let id = UUID()
    let date: Date
    let completed: Int
}

@MainActor
final class InsightsViewModel: ObservableObject {
    private let context: NSManagedObjectContext

    @Published var completionRate: Double = 0
    @Published var streak: Int = 0
    @Published var dailyStats: [DailyStat] = []

    init(context: NSManagedObjectContext) {
        self.context = context
        load()
    }

    func load() {
        calculateCompletionRate()
        calculateStreak()
        loadDailyStats()
    }

    private func calculateCompletionRate() {
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        guard let logs = try? context.fetch(request), !logs.isEmpty else {
            completionRate = 0
            return
        }

        let completed = logs.filter { $0.isCompleted }.count
        completionRate = Double(completed) / Double(logs.count)
    }

    private func calculateStreak() {
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HabitLog.date, ascending: false)]

        guard let logs = try? context.fetch(request) else { return }

        var currentStreak = 0
        var day = Calendar.current.startOfDay(for: Date())

        for log in logs {
            if Calendar.current.isDate(log.date ?? Date(), inSameDayAs: day),
               log.isCompleted {
                currentStreak += 1
                day = Calendar.current.date(byAdding: .day, value: -1, to: day)!
            } else {
                break
            }
        }

        streak = currentStreak
    }

    private func loadDailyStats() {
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        guard let logs = try? context.fetch(request) else { return }

        let grouped = Dictionary(grouping: logs) {
            Calendar.current.startOfDay(for: $0.date ?? Date())
        }

        dailyStats = grouped.map { date, logs in
            DailyStat(
                date: date,
                completed: logs.filter { $0.isCompleted }.count
            )
        }
        .sorted { $0.date < $1.date }
    }
}

