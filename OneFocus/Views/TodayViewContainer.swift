import SwiftUI
import SwiftData

struct TodayViewContainer: View {

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    // MARK: - Query (no filter for now)

    @Query(sort: \DailyEntry.date, order: .reverse)
    private var allEntries: [DailyEntry]

    // MARK: - Derived entry

    private var todayEntry: DailyEntry {
        if let entry = allEntries.first(where: {
            Calendar.current.isDateInToday($0.date)
        }) {
            return entry
        }

        let entry = DailyEntry(date: Date())
        entry.openedAt = Date()
        modelContext.insert(entry)
        return entry
    }

    // MARK: - Locking

    private var isLocked: Bool {
        guard !todayEntry.focus.isEmpty else { return false }
        return TodayLockPolicy.isLocked(entry: todayEntry)
    }

    // MARK: - Body

    var body: some View {
        TodayView(
            date: todayEntry.date,
            focusText: todayEntry.focus,
            reflectionText: todayEntry.reflection ?? "",
            openedAt: todayEntry.openedAt,
            lockDuration: TodayLockPolicy.lockDuration,
            isLocked: isLocked
        )
        .onChange(of: todayEntry.focus) { _, newValue in
            handleFocusChange(newValue)
        }
        .onChange(of: todayEntry.reflection) { _, newValue in
            handleReflectionChange(newValue ?? "")
        }
        .onAppear {
            ensureOpenedAt()
        }
    }

    // MARK: - Persistence

    private func handleFocusChange(_ newValue: String) {
        todayEntry.focus = newValue

        if isLocked && todayEntry.savedAt == nil {
            todayEntry.savedAt = Date()
        }

        try? modelContext.save()
    }

    private func handleReflectionChange(_ newValue: String) {
        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
        todayEntry.reflection = trimmed.isEmpty ? nil : trimmed
        try? modelContext.save()
    }

    private func ensureOpenedAt() {
        guard todayEntry.openedAt == nil else { return }
        todayEntry.openedAt = Date()
        try? modelContext.save()
    }
}
