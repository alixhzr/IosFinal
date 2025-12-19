//
//  AddHabitView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI

struct AddHabitView: View {
    @Environment(\.dismiss) private var dismiss

   
    @State private var daysMask: Int16 = 127

    
    @State private var title = ""
    @State private var icon = "leaf"
    @State private var colorHex = "#34C759"

    
    @State private var enableReminder = false
    @State private var reminderTime = Date()

    
    @State private var hasTargetDate = true
    @State private var targetDate = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()

    
    let onSave: (String, String, String, Date?, Date?, Int16) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Habit") {
                    TextField("Title", text: $title)

                    TextField("SF Symbol (e.g. flame.fill, leaf, book)", text: $icon)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("Color HEX (e.g. #34C759)", text: $colorHex)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Schedule") {
                    WeekdayPicker(daysMask: $daysMask)
                    Text("Select days when this habit should appear in the calendar.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Reminder (optional)") {
                    Toggle("Enable reminder", isOn: $enableReminder)
                    if enableReminder {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
            }
            .navigationTitle("New Habit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }

                        let safeIcon = icon.trimmingCharacters(in: .whitespacesAndNewlines)
                        let finalIcon = safeIcon.isEmpty ? "leaf" : safeIcon

                        let finalTargetDate: Date? = hasTargetDate ? targetDate : nil
                        let finalReminder: Date? = enableReminder ? reminderTime : nil

                        onSave(t, finalIcon, colorHex, finalReminder, finalTargetDate, daysMask)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
