//
//  TodayLockPolicy.swift
//  OneFocus
//
//  Created by Clinton Emok on 05/01/2026.
//

import Foundation

enum TodayLockPolicy {

    static let lockDuration: TimeInterval = 30 * 60 // 30 minutes

    static func isLocked(entry: DailyEntry) -> Bool {
        guard let openedAt = entry.openedAt else { return false }
        return Date().timeIntervalSince(openedAt) >= lockDuration
    }

    static func remainingSeconds(entry: DailyEntry) -> Int? {
        guard let openedAt = entry.openedAt else { return nil }

        let elapsed = Date().timeIntervalSince(openedAt)
        let remaining = lockDuration - elapsed

        return remaining > 0 ? Int(remaining) : nil
    }
}
