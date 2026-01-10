import SwiftUI
import SwiftData

struct TodayViewContainer: View {

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \DailyEntry.date, order: .reverse)
    private var allEntries: [DailyEntry]

    // MARK: - Body

    var body: some View {
        let entry = todayEntry

        TodayView(
            date: entry.date,

            focusText: Binding(
                get: { entry.focus },
                set: { newValue in
                    entry.focus = newValue
                    handleFocusMutation(entry)
                }
            ),

            reflectionText: Binding(
                get: { entry.reflection ?? "" },
                set: { newValue in
                    handleReflectionMutation(entry, newValue)
                }
            ),

            openedAt: entry.openedAt,
            lockDuration: TodayLockPolicy.lockDuration,
            isLocked: isLocked(entry)
        )
        .onAppear {
            DayRolloverPolicy.apply(
                entries: allEntries,
                modelContext: modelContext
            )
            ensureOpenedAt(entry)
        }
    }

    // MARK: - Derived helpers

    private var todayEntry: DailyEntry {
        let today = Calendar.current.startOfDay(for: Date())

        if let entry = allEntries.first(where: {
            Calendar.current.isDate($0.date, inSameDayAs: today)
        }) {
            return entry
        }

        // Fallback (should rarely happen)
        let entry = DailyEntry(date: today)
        entry.openedAt = Date()
        modelContext.insert(entry)
        return entry
    }

    private func isLocked(_ entry: DailyEntry) -> Bool {
        guard !entry.focus.isEmpty else { return false }
        return TodayLockPolicy.isLocked(entry: entry)
    }

    // MARK: - Persistence

    private func handleFocusMutation(_ entry: DailyEntry) {
        if isLocked(entry) && entry.savedAt == nil {
            entry.savedAt = Date()
        }
        try? modelContext.save()
    }

    private func handleReflectionMutation(
        _ entry: DailyEntry,
        _ newValue: String
    ) {
        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
        entry.reflection = trimmed.isEmpty ? nil : trimmed
        try? modelContext.save()
    }

    private func ensureOpenedAt(_ entry: DailyEntry) {
        guard entry.openedAt == nil else { return }
        entry.openedAt = Date()
        try? modelContext.save()
    }
}
