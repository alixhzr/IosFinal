//
//  MonthInsightsViewModel.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import Foundation
import CoreData
import Combine

@MainActor
final class MonthInsightsViewModel: ObservableObject {
    private let context: NSManagedObjectContext

    @Published var monthDate: Date = Date() { didSet { loadMonth() } }
    @Published var summariesByDay: [Date: DaySummary] = [:] // key = startOfDay
    @Published var monthCompletionRate: Double = 0
    @Published var selectedDay: Date? = nil

    init(context: NSManagedObjectContext) {
        self.context = context
        loadMonth()
    }

    func loadMonth() {
        let cal = Calendar.current
        let start = cal.startOfMonth(for: monthDate)
        let end = cal.date(byAdding: .month, value: 1, to: start)!

        
        let habitReq: NSFetchRequest<Habit> = Habit.fetchRequest()
        let totalHabits = (try? context.fetch(habitReq).count) ?? 0

        
        let logReq: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        logReq.predicate = NSPredicate(format: "date >= %@ AND date < %@", start as NSDate, end as NSDate)

        let logs = (try? context.fetch(logReq)) ?? []

        
        let grouped = Dictionary(grouping: logs) { log in
            cal.startOfDay(for: log.date ?? Date())
        }

        var dict: [Date: DaySummary] = [:]
        var completedLogsTotal = 0
        let logsTotal = logs.count

        for (day, dayLogs) in grouped {
            let completed = dayLogs.filter { $0.isCompleted }.count
            completedLogsTotal += completed

            
            let mood = (dayLogs.last?.mood ?? 0)

            dict[day] = DaySummary(
                date: day,
                completedCount: completed,
                totalCount: totalHabits,
                mood: mood
            )
        }

        summariesByDay = dict

        
        monthCompletionRate = logsTotal == 0 ? 0 : Double(completedLogsTotal) / Double(logsTotal)
    }

    func moveMonth(_ delta: Int) {
        monthDate = Calendar.current.date(byAdding: .month, value: delta, to: monthDate) ?? monthDate
    }

    func emoji(for mood: Int16) -> String {
        switch mood {
        case 1: return "🙂"
        case 2: return "😐"
        case 3: return "☹️"
        default: return ""
        }
    }
}
