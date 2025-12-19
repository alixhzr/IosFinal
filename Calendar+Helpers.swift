//
//  Calendar+Helpers.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import Foundation

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let comps = dateComponents([.year, .month], from: date)
        return self.date(from: comps)!
    }

    func daysInMonth(for date: Date) -> Int {
        range(of: .day, in: .month, for: date)!.count
    }

    func weekdayIndexOfFirstDay(inMonth date: Date) -> Int {
        
        let first = startOfMonth(for: date)
        let weekday = component(.weekday, from: first)
        
        let shift = (weekday - firstWeekday + 7) % 7
        return shift
    }

    func date(year: Int, month: Int, day: Int) -> Date {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        return self.date(from: comps)!
    }
}
