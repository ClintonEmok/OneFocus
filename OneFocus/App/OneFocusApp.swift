//
//  OneFocusApp.swift
//  OneFocus
//
//  Created by Clinton Emok on 03/01/2026.
//

import SwiftUI
import SwiftData

@main
struct OneFocusApp: App {
    // Create a shared ModelContainer including the new DailyEntry model
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            DailyEntry.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    // Cold-launch-only timestamp (stored in UserDefaults). Set once per app process start/day.
    init() {
        let key = "appLaunchTimeInterval"
        let now = Date()
        let stored = UserDefaults.standard.double(forKey: key)
        if stored == 0 || !Calendar.current.isDate(Date(timeIntervalSince1970: stored), inSameDayAs: now) {
            UserDefaults.standard.set(now.timeIntervalSince1970, forKey: key)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
