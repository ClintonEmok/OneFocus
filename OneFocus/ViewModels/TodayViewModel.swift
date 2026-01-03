import Foundation
import Combine
import SwiftData

final class TodayViewModel: ObservableObject {
    static let editWindowSeconds: TimeInterval = 30 * 60 // 30 minutes

    static func isLocked(entry: DailyEntry?) -> Bool {
        guard let entry else { return true }
        // Past dates are locked
        let startOfToday = Calendar.current.startOfDay(for: Date())
        let entryDay = Calendar.current.startOfDay(for: entry.date)
        if entryDay < startOfToday { return true }

        // If openedAt exists, compare with 30 minutes window
        if let opened = entry.openedAt {
            return Date() > opened.addingTimeInterval(editWindowSeconds)
        }

        // If openedAt missing, treat as locked until autoseeded by the view
        return true
    }

    static func remainingSeconds(entry: DailyEntry?) -> Int {
        guard let entry, let opened = entry.openedAt else { return 0 }
        let expiry = opened.addingTimeInterval(editWindowSeconds)
        let remaining = Int(expiry.timeIntervalSinceNow)
        return max(0, remaining)
    }
}
