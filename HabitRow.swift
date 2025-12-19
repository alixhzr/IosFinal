//
//  HabitRow.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI
import UIKit

struct HabitRow: View {
    let title: String
    let icon: String
    let isDone: Bool
    let targetDate: Date?
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.primary.opacity(0.06))
                    .frame(width: 42, height: 42)

                Image(systemName: icon)
                    .font(.title3)
            }

            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .lineLimit(1)

                    if isDone {
                        Text("Done")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.14))
                            .clipShape(Capsule())
                    } else if isOverdue {
                        Text("Overdue")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.14))
                            .clipShape(Capsule())
                    }
                }

                Text(subtitleText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            
            Button {
                haptic()
                withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                    onToggle()
                }
            } label: {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - Derived

    private var isOverdue: Bool {
        guard let d = targetDate else { return false }
        return !isDone && Calendar.current.startOfDay(for: d) < Calendar.current.startOfDay(for: Date())
    }

    private var subtitleText: String {
        guard let d = targetDate else { return "No target date" }

        let today = Calendar.current.startOfDay(for: Date())
        let date = Calendar.current.startOfDay(for: d)
        let days = Calendar.current.dateComponents([.day], from: today, to: date).day ?? 0
        let formatted = d.formatted(date: .abbreviated, time: .omitted)

        if days == 0 { return "Target: \(formatted) • today" }
        if days > 0 { return "Target: \(formatted) • \(days) days left" }
        return "Target: \(formatted) • \(abs(days)) days ago"
    }

    private func haptic() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }
}
