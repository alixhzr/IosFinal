//
//  HabitsView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI
import CoreData

struct HabitsView: View {
    @Environment(\.managedObjectContext) private var context

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: true)],
        animation: .default
    )
    private var habits: FetchedResults<Habit>

    @State private var monthDate: Date = Date()
    @State private var selectedDay: Date = Calendar.current.startOfDay(for: Date())

    @State private var showAdd = false
    @State private var mood: Int16 = 1 // 1🙂 2😐 3☹️

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader

                    MonthCalendarView(
                        monthDate: monthDate,
                        summariesByDay: summariesByDay()
                    ) { day in
                        selectedDay = day
                    }
                    .card()

                    MoodPicker(selected: $mood)

                    habitsSection
                        .card()
                }
                .padding()
            }
            .navigationTitle("Calendar")
            .toolbar {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showAdd) {
                // ВАЖНО: AddHabitView должен возвращать 6 параметров (daysMask тоже)
                AddHabitView { title, icon, colorHex, reminderTime, targetDate, daysMask in
                    addHabit(
                        title: title,
                        icon: icon,
                        colorHex: colorHex,
                        reminderTime: reminderTime,
                        targetDate: targetDate,
                        daysMask: daysMask
                    )
                }
            }
        }
    }

    // MARK: - UI

    private var monthHeader: some View {
        HStack {
            Button { moveMonth(-1) } label: { Image(systemName: "chevron.left") }
            Spacer()
            Text(monthTitle(monthDate))
                .font(.title3).bold()
            Spacer()
            Button { moveMonth(1) } label: { Image(systemName: "chevron.right") }
        }
        .padding(.horizontal, 6)
    }

    private var habitsSection: some View {
        let list = habitsForSelectedDay()

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Habits for \(formattedDay(selectedDay))")
                    .font(.headline)
                Spacer()
                Text("\(completedCount(for: selectedDay, habits: list))/\(list.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if list.isEmpty {
                ContentUnavailableView(
                    "No habits scheduled",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("Create a habit and select weekdays in schedule.")
                )
                .padding(.vertical, 16)
            } else {
                VStack(spacing: 10) {
                    ForEach(list) { habit in
                        HabitRow(
                            title: habit.title ?? "Untitled",
                            icon: habit.icon ?? "leaf",
                            isDone: isCompleted(habit, on: selectedDay),
                            targetDate: habit.targetDate
                        ) {
                            toggle(habit, on: selectedDay)
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                context.delete(habit)
                                save()
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    // MARK: - Filter habits by weekday

    private func habitsForSelectedDay() -> [Habit] {
        let bit = weekdayBit(for: selectedDay)
        return Array(habits).filter { ($0.daysMask & bit) != 0 }
    }

    private func weekdayBit(for date: Date) -> Int16 {
        let w = Calendar.current.component(.weekday, from: date)
        switch w {
        case 2: return 1   // Mon
        case 3: return 2   // Tue
        case 4: return 4   // Wed
        case 5: return 8   // Thu
        case 6: return 16  // Fri
        case 7: return 32  // Sat
        default: return 64 // Sun
        }
    }

    // MARK: - Calendar summaries (to show  done/total and mood per day)

    private func summariesByDay() -> [Date: DaySummary] {
        let cal = Calendar.current
        let start = cal.startOfMonth(for: monthDate)
        let end = cal.date(byAdding: .month, value: 1, to: start)!

        
        let req: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        req.predicate = NSPredicate(format: "date >= %@ AND date < %@", start as NSDate, end as NSDate)

        let logs = (try? context.fetch(req)) ?? []
        let grouped = Dictionary(grouping: logs) { cal.startOfDay(for: $0.date ?? Date()) }

        var dict: [Date: DaySummary] = [:]

        for (day, dayLogs) in grouped {
            let scheduledHabits = habitsScheduledCount(for: day)
            let completed = dayLogs.filter { $0.isCompleted }.count
            let mood = dayLogs.last?.mood ?? 0
            dict[day] = DaySummary(date: day, completedCount: completed, totalCount: scheduledHabits, mood: mood)
        }

        return dict
    }

    private func habitsScheduledCount(for day: Date) -> Int {
        let bit = weekdayBit(for: day)
        return Array(habits).filter { ($0.daysMask & bit) != 0 }.count
    }

    // MARK: - Per-day completion (HabitLog)

    private func toggle(_ habit: Habit, on day: Date) {
        let d = Calendar.current.startOfDay(for: day)

        if let log = fetchLog(for: habit, day: d) {
            log.isCompleted.toggle()
            log.mood = mood
        } else {
            let log = HabitLog(context: context)
            log.id = UUID()
            log.date = d
            log.isCompleted = true
            log.mood = mood
            log.habit = habit
        }
        save()
    }

    private func isCompleted(_ habit: Habit, on day: Date) -> Bool {
        let d = Calendar.current.startOfDay(for: day)
        return fetchLog(for: habit, day: d)?.isCompleted ?? false
    }

    private func completedCount(for day: Date, habits: [Habit]) -> Int {
        habits.filter { isCompleted($0, on: day) }.count
    }

    private func fetchLog(for habit: Habit, day: Date) -> HabitLog? {
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "habit == %@ AND date == %@", habit, day as NSDate)
        return (try? context.fetch(request))?.first
    }

    // MARK: - Create habit

    private func addHabit(title: String,
                          icon: String,
                          colorHex: String,
                          reminderTime: Date?,
                          targetDate: Date?,
                          daysMask: Int16) {
        let h = Habit(context: context)
        h.id = UUID()
        h.title = title
        h.icon = icon
        h.colorHex = colorHex
        h.reminderTime = reminderTime
        h.targetDate = targetDate
        h.daysMask = daysMask
        h.createdAt = Date()
        save()
    }

    private func save() {
        do { try context.save() }
        catch { print("Save error:", error) }
    }

    // MARK: - Month navigation

    private func moveMonth(_ delta: Int) {
        monthDate = Calendar.current.date(byAdding: .month, value: delta, to: monthDate) ?? monthDate

        let start = Calendar.current.startOfMonth(for: monthDate)
        if !Calendar.current.isDate(selectedDay, equalTo: monthDate, toGranularity: .month) {
            selectedDay = start
        }
    }

    // MARK: - Formatting

    private func monthTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "LLLL yyyy"
        return f.string(from: date)
    }

    private func formattedDay(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}
