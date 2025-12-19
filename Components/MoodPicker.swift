//
//  MoodPicker.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI

struct MoodPicker: View {
    @Binding var selected: Int16

    var body: some View {
        HStack(spacing: 12) {
            Text("Mood:").font(.headline)
            mood("🙂", 1)
            mood("😐", 2)
            mood("☹️", 3)
            Spacer()
        }
        .padding(.horizontal)
    }

    private func mood(_ emoji: String, _ value: Int16) -> some View {
        Button {
            selected = value
        } label: {
            Text(emoji)
                .font(.system(size: 28))
                .padding(8)
                .background(selected == value ? Color.primary.opacity(0.12) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
