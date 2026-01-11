//
//  WeekPolicy.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import Foundation

enum WeekPolicy {

    static var firstWeekday: Int {
        // 2 = Monday (ISO)
        // Later: read from user preferences
        return 2
    }

    static func startOfWeek(for date: Date) -> Date {
        var calendar = Calendar.current
        calendar.firstWeekday = firstWeekday

        return calendar.date(
            from: calendar.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: date
            )
        )!
    }
}
