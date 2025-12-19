//
//  InsightsView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI
import CoreData
import Charts

struct InsightsView: View {
    @Environment(\.managedObjectContext) private var context
    @StateObject private var vm: MonthInsightsViewModel

    @State private var showDayDetails = false

    init() {
        _vm = StateObject(
            wrappedValue: MonthInsightsViewModel(
                context: PersistenceController.shared.container.viewContext
            )
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    
                    HStack {
                        Button { vm.moveMonth(-1) } label: { Image(systemName: "chevron.left") }
                        Spacer()
                        Text(monthTitle(vm.monthDate))
                            .font(.title3).bold()
                        Spacer()
                        Button { vm.moveMonth(1) } label: { Image(systemName: "chevron.right") }
                    }
                    .padding(.horizontal)

                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Month Completion")
                            .font(.headline)
                        ProgressView(value: vm.monthCompletionRate)
                        Text("\(Int(vm.monthCompletionRate * 100))%")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .card()

                   
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Calendar")
                            .font(.headline)

                        MonthCalendarView(
                            monthDate: vm.monthDate,
                            summariesByDay: vm.summariesByDay
                        ) { day in
                            vm.selectedDay = day
                            showDayDetails = true
                        }
                    }
                    .card()

                    
                    VStack(alignment: .leading) {
                        Text("Completed per day")
                            .font(.headline)

                        let stats = vm.summariesByDay.values.sorted { $0.date < $1.date }

                        Chart(stats) { s in
                            BarMark(
                                x: .value("Day", s.date, unit: .day),
                                y: .value("Completed", s.completedCount)
                            )
                        }
                        .frame(height: 200)
                    }
                    .card()
                }
                .padding()
            }
            .navigationTitle("Insights")
            .onAppear { vm.loadMonth() }
            .navigationDestination(isPresented: $showDayDetails) {
                if let d = vm.selectedDay {
                    DayDetailsView(day: d)
                }
            }
        }
    }

    private func monthTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "LLLL yyyy"
        return f.string(from: date)
    }
}
