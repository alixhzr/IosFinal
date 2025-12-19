//
//  SettingsView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI
import CoreData

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var context

    @AppStorage("notifications_enabled") private var notificationsEnabled = false
    @State private var notifStatusText: String = "Checking…"

    @State private var showResetConfirm = false
    @State private var showSeedToast = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    Toggle("Daily reminders", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, newValue in
                            Task { await handleToggle(newValue) }
                        }

                    Text(notifStatusText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Demo / Presentation") {
                    Button {
                        DataAdminService.shared.seedDemoData(context: context)
                        showSeedToast = true
                    } label: {
                        Label("Add demo habits", systemImage: "wand.and.stars")
                    }

                    Button(role: .destructive) {
                        showResetConfirm = true
                    } label: {
                        Label("Reset all data", systemImage: "trash")
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "HabitSnap")
                    LabeledContent("Version", value: appVersionString())
                    Text("Track habits, log mood, and view insights to build consistency.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                Task { await refreshNotifStatus() }
            }
            .alert("Reset all data?", isPresented: $showResetConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    NotificationService.shared.cancelAll()
                    DataAdminService.shared.resetAllData(context: context)
                }
            } message: {
                Text("This will delete all habits and logs. This cannot be undone.")
            }
            .overlay(alignment: .bottom) {
                if showSeedToast {
                    ToastView(text: "Demo habits added ✅")
                        .padding(.bottom, 18)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                                withAnimation { showSeedToast = false }
                            }
                        }
                }
            }
        }
    }

    // MARK: - Notifications

    private func handleToggle(_ enabled: Bool) async {
        if enabled {
            let granted = await NotificationService.shared.requestPermission()
            if !granted {
                notificationsEnabled = false
            }
        } else {
            NotificationService.shared.cancelAll()
        }
        await refreshNotifStatus()
    }

    private func refreshNotifStatus() async {
        let authorized = await NotificationService.shared.isAuthorized()
        await MainActor.run {
            notifStatusText = authorized
            ? "Notifications: Authorized ✅"
            : "Notifications: Not authorized (enable in Settings)"
        }
    }

    // MARK: - Version

    private func appVersionString() -> String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }
}
