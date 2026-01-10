//
//  StatsScope.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation

/// Defines the temporal scope for stats
/// (weekly now, monthly later)
enum StatsScope: Equatable {

    case week(start: Date)
    case month(start: Date)

    // MARK: - Display

    var title: String {
        switch self {
        case .week:
            return "This week"
        case .month:
            return "This month"
        }
    }

    var subtitle: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        switch self {
        case .week(let start):
            let end = Calendar.current.date(
                byAdding: .day,
                value: 6,
                to: start
            )!
            return "\(formatter.string(from: start)) – \(formatter.string(from: end))"

        case .month(let start):
            formatter.dateFormat = "LLLL yyyy"
            return formatter.string(from: start)
        }
    }

    // MARK: - Period helpers (for navigation later)

    var startDate: Date {
        switch self {
        case .week(let start),
             .month(let start):
            return start
        }
    }
}

extension StatsScope {

    /// Returns true if a date falls within the scope
    func contains(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)

        switch self {

        case .week(let start):
            let startDay = calendar.startOfDay(for: start)
            let endDay = calendar.date(byAdding: .day, value: 6, to: startDay)!
            return day >= startDay && day <= endDay

        case .month(let start):
            let startDay = calendar.startOfDay(for: start)
            guard let range = calendar.range(of: .day, in: .month, for: startDay) else {
                return false
            }
            let endDay = calendar.date(
                byAdding: .day,
                value: range.count - 1,
                to: startDay
            )!
            return day >= startDay && day <= endDay
        }
    }
}
