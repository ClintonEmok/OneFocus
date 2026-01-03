//
//  ContentView.swift
//  OneFocus
//
//  Created by Clinton Emok on 03/01/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        ZStack {
            Color.background
                .edgesIgnoringSafeArea(.all)

            TabView {
                TodayViewContainer()
                    .tabItem { Label("Today", systemImage: "sun.max") }

                HistoryView()
                    .tabItem { Label("History", systemImage: "calendar") }

                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gear") }
            }
        }
    }
}


#Preview {
    ContentView()
    .modelContainer(for: DailyEntry.self, inMemory: true)
}
