//
//  DayDetailsView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI
import CoreData

struct DayDetailsView: View {
    @Environment(\.managedObjectContext) private var context
    let day: Date

    @FetchRequest private var logs: FetchedResults<HabitLog>

    init(day: Date) {
        self.day = day
        let next = Calendar.current.date(byAdding: .day, value: 1, to: day)!

        _logs = FetchRequest<HabitLog>(
            sortDescriptors: [NSSortDescriptor(keyPath: \HabitLog.date, ascending: true)],
            predicate: NSPredicate(format: "date >= %@ AND date < %@", day as NSDate, next as NSDate),
            animation: .default
        )
    }

    var body: some View {
        List {
            if logs.isEmpty {
                ContentUnavailableView("No logs for this day",
                                       systemImage: "calendar",
                                       description: Text("Mark habits as done to see them here."))
            } else {
                ForEach(logs) { log in
                    HStack {
                        Image(systemName: (log.habit?.icon ?? "leaf"))
                            .frame(width: 26)
                        VStack(alignment: .leading) {
                            Text(log.habit?.title ?? "Habit")
                            Text("Mood: \(emoji(log.mood))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: log.isCompleted ? "checkmark.circle.fill" : "xmark.circle")
                    }
                }
            }
        }
        .navigationTitle(formatted(day))
    }

    private func emoji(_ mood: Int16) -> String {
        switch mood {
        case 1: return "🙂"
        case 2: return "😐"
        case 3: return "☹️"
        default: return "—"
        }
    }

    private func formatted(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}
