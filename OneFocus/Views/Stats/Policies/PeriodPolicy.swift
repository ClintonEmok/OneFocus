//
//  PeriodPolicy.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation

/// Defines how time periods (weeks, months) are calculated
/// Central place for all temporal rules
enum PeriodPolicy {

    /// First weekday for weekly stats
    /// Monday = 2 in Gregorian calendar
    static let firstWeekday: Int = 2
}

// MARK: - Weekly Period

extension PeriodPolicy {

    /// Returns the start of the week for a given date
    /// Week starts on Monday
    static func startOfWeek(for date: Date) -> Date {
        var calendar = Calendar.current
        calendar.firstWeekday = firstWeekday

        let components = calendar.dateComponents(
            [.yearForWeekOfYear, .weekOfYear],
            from: date
        )

        return calendar.date(from: components)!
    }

    /// Returns the current week scope
    static func currentWeekScope() -> StatsScope {
        let today = Calendar.current.startOfDay(for: Date())
        return .week(start: startOfWeek(for: today))
    }
}

// MARK: - Monthly Period (Future)

extension PeriodPolicy {

    /// Returns the start of the month for a given date
    static func startOfMonth(for date: Date) -> Date {
        Calendar.current.date(
            from: Calendar.current.dateComponents([.year, .month], from: date)
        )!
    }

    /// Returns the current month scope
    static func currentMonthScope() -> StatsScope {
        let today = Calendar.current.startOfDay(for: Date())
        return .month(start: startOfMonth(for: today))
    }
}
