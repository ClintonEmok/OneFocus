//
//  DayRolloverPolicy.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation
import SwiftData

/// Central authority for day transitions.
/// Runs on app open / foreground.
enum DayRolloverPolicy {

    /// Applies calendar truth:
    /// - Locks yesterday if needed
    /// - Ensures today exists
    ///
    /// Safe to call multiple times (idempotent).
    static func apply(
        entries: [DailyEntry],
        modelContext: ModelContext,
        now: Date = Date()
    ) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        // 1️⃣ Lock yesterday if it exists and wasn't locked
        if let yesterdayEntry = entries.first(where: {
            calendar.isDate($0.date, inSameDayAs: yesterday)
        }) {
            if yesterdayEntry.savedAt == nil,
               !yesterdayEntry.focus.isEmpty {

                yesterdayEntry.savedAt =
                    yesterdayEntry.openedAt ?? yesterday
            }
        }

        // 2️⃣ Ensure today exists
        if entries.first(where: {
            calendar.isDate($0.date, inSameDayAs: today)
        }) == nil {

            let entry = DailyEntry(date: today)
            entry.openedAt = now
            modelContext.insert(entry)
        }

        try? modelContext.save()
    }
}
