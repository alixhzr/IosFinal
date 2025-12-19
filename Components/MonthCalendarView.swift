//
//  MonthCalendarView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI

struct MonthCalendarView: View {
    let monthDate: Date
    let summariesByDay: [Date: DaySummary]
    let onSelectDay: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        let cal = Calendar.current
        let days = cal.daysInMonth(for: monthDate)
        let shift = cal.weekdayIndexOfFirstDay(inMonth: monthDate)

        VStack(alignment: .leading, spacing: 10) {
            
            let symbols = cal.shortWeekdaySymbols
            HStack {
                ForEach(symbols, id: \.self) { s in
                    Text(s).font(.caption).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 8) {
                
                ForEach(0..<shift, id: \.self) { _ in
                    Color.clear.frame(height: 48)
                }

                ForEach(1...days, id: \.self) { day in
                    let date = cal.date(
                        year: cal.component(.year, from: monthDate),
                        month: cal.component(.month, from: monthDate),
                        day: day
                    )
                    let key = cal.startOfDay(for: date)
                    let summary = summariesByDay[key]

                    CalendarDayCell(
                        day: day,
                        summary: summary
                    )
                    .onTapGesture { onSelectDay(key) }
                }
            }
        }
    }
}

private struct CalendarDayCell: View {
    let day: Int
    let summary: DaySummary?

    var body: some View {
        VStack(spacing: 4) {
            Text("\(day)")
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let s = summary, s.totalCount > 0 {
                Text(s.completionText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text(moodEmoji(s.mood))
                    .font(.caption)
            } else {
                Text(" ")
                    .font(.caption2)
                Text(" ")
                    .font(.caption)
            }
        }
        .padding(8)
        .frame(height: 56)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func moodEmoji(_ mood: Int16) -> String {
        switch mood {
        case 1: return "🙂"
        case 2: return "😐"
        case 3: return "☹️"
        default: return ""
        }
    }
}
