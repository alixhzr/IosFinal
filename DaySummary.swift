//
//  DaySummary.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import Foundation

struct DaySummary: Identifiable {
    let id = UUID()
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let mood: Int16 

    var completionText: String {
        "\(completedCount)/\(totalCount)"
    }
}
