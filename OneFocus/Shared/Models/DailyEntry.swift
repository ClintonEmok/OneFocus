import Foundation
import SwiftData

@Model
final class DailyEntry {
    var id: UUID
    var date: Date
    var focus: String
    var reflection: String?
    var openedAt: Date?
    var savedAt: Date?

    init(date: Date, focus: String = "", reflection: String? = nil, openedAt: Date? = nil, savedAt: Date? = nil) {
        self.id = UUID()
        self.date = date
        self.focus = focus
        self.reflection = reflection
        self.openedAt = openedAt
        self.savedAt = savedAt
    }
}
