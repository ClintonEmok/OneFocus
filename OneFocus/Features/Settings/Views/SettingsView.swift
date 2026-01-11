import SwiftUI

struct SettingsView: View {
    @AppStorage("morningReminder") private var morningReminder = false
    @AppStorage("eveningReminder") private var eveningReminder = false

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Morning reminder", isOn: $morningReminder)
                Toggle("Evening reminder", isOn: $eveningReminder)
                Section("Export") {
                    Button("Export as Markdown") {
                        // stub
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
