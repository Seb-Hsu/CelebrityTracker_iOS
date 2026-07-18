//
//  SettingsView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    Toggle("New post alerts", isOn: $notificationsEnabled)
                }

                Section("About") {
                    LabeledContent("App", value: "CelebrityTracker")
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
