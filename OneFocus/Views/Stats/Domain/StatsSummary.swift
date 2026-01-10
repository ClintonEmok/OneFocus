//
//  StatsSummary.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation

/// Aggregated statistics for a given period (week, month, etc.)
struct StatsSummary: Equatable {

    /// The period this summary represents
    let scope: StatsScope

    /// Number of days with a focus set
    let focusDays: Int

    /// Number of days with a reflection written
    let reflectionDays: Int

    /// Reflection / focus ratio (0.0 – 1.0)
    let completionRate: Double

    /// Most recent non-empty focus in this period
    let mostRecentFocus: String?

    /// Total number of entries in this scope
    let entriesCount: Int
}

// MARK: - Convenience

extension StatsSummary {

    /// Whether the summary has no meaningful data yet
    var isEmpty: Bool {
        focusDays == 0 && reflectionDays == 0
    }

    /// Completion rate as percentage (0–100)
    var completionPercentage: Int {
        Int((completionRate * 100).rounded())
    }
}
