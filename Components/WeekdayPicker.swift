//
//  WeekdayPicker.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI

struct WeekdayPicker: View {
    @Binding var daysMask: Int16

    private let days: [(String, Int16)] = [
        ("Mon", 1), ("Tue", 2), ("Wed", 4), ("Thu", 8),
        ("Fri", 16), ("Sat", 32), ("Sun", 64)
    ]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(days, id: \.0) { d in
                let selected = (daysMask & d.1) != 0
                Button {
                    toggle(d.1)
                } label: {
                    Text(d.0)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(selected ? Color.primary.opacity(0.12) : Color.clear)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    private func toggle(_ bit: Int16) {
        if (daysMask & bit) != 0 {
            daysMask = daysMask & ~bit
        } else {
            daysMask = daysMask | bit
        }
        if daysMask == 0 { daysMask = bit } 
    }
}
