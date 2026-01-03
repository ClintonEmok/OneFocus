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
                .ignoresSafeArea()

            TodayViewContainer()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: DailyEntry.self, inMemory: true)
}
