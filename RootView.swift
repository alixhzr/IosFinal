//
//  RootView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            HabitsView()
                .tabItem { Label("Today", systemImage: "checkmark.circle") }

            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.bar") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
