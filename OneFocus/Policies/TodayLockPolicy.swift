//
//  TodayLockPolicy.swift
//  OneFocus
//
//  Created by Clinton Emok on 05/01/2026.
//

import Foundation

enum TodayLockPolicy {

    static let lockDuration: TimeInterval = 30 * 60

    static func hasTimerExpired(openedAt: Date?) -> Bool {
        guard let openedAt else { return false }
        return Date().timeIntervalSince(openedAt) >= lockDuration
    }

    static func remainingSeconds(openedAt: Date?) -> Int? {
        guard let openedAt else { return nil }
        let remaining = lockDuration - Date().timeIntervalSince(openedAt)
        return remaining > 0 ? Int(remaining) : nil
    }
}
