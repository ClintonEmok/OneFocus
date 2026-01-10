//
//  ContentView.swift
//  OneFocus
//
//  Created by Clinton Emok on 03/01/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some View {
        Group {
            if hasSeenOnboarding {
                ZStack {
                    Color.background
                        .ignoresSafeArea()

                    TimelineRootView()
                }
            } else {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
            }
        }
    }
}

#Preview("Timeline Root – Fixed Preview") {
    let container = try! ModelContainer(
        for: DailyEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let context = container.mainContext
    let cal = Calendar.current
    let today = cal.startOfDay(for: Date())

    // Seed today
    let todayEntry = DailyEntry(date: today, focus: "Preview fcus")
    todayEntry.openedAt = Date()
    context.insert(todayEntry)

    // Seed yesterday
    let yesterday = cal.date(byAdding: .day, value: -1, to: today)!
    let pastEntry = DailyEntry(date: yesterday, focus: "Yesterday")
    pastEntry.savedAt = Date()
    pastEntry.reflection = "Preview reflections"
    context.insert(pastEntry)

    return ContentView()
        .modelContainer(container)
        .preferredColorScheme(.dark)
}
