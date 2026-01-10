//
//  StatsBuilder.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation

/// Builds StatsSummary from DailyEntry data
enum StatsBuilder {

    static func build(
        entries: [DailyEntry],
        scope: StatsScope
    ) -> StatsSummary {

        let scopedEntries = entries
            .filter { scope.contains($0.date) }
            .sorted { $0.date > $1.date }

        let focusDays = scopedEntries.filter {
            !$0.focus.isEmpty
        }.count

        let reflectionDays = scopedEntries.filter {
            $0.reflection != nil
        }.count

        let completionRate: Double = {
            guard focusDays > 0 else { return 0 }
            return Double(reflectionDays) / Double(focusDays)
        }()

        let mostRecentFocus = scopedEntries
            .first { !$0.focus.isEmpty }
            .map { $0.focus }

        return StatsSummary(
            scope: scope,
            focusDays: focusDays,
            reflectionDays: reflectionDays,
            completionRate: completionRate,
            mostRecentFocus: mostRecentFocus,
            entriesCount: scopedEntries.count
        )
    }
}
