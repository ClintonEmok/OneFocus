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

#Preview {
    ContentView()
        .modelContainer(for: DailyEntry.self, inMemory: true)
}
