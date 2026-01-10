import SwiftUI
import SwiftData

/// Renders a single day (today or history)
/// Owns persistence for today only
struct TodayPagerView: View {

    // MARK: - Input

    let date: Date

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \DailyEntry.date, order: .reverse)
    private var allEntries: [DailyEntry]

    // MARK: - Constants

    private let lockDuration = TodayLockPolicy.lockDuration

    // MARK: - Derived Entry

    private var entry: DailyEntry? {
        allEntries.first {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    private var isLocked: Bool {
        guard let entry else { return true }
        return entry.savedAt != nil
    }

    // MARK: - Body

    var body: some View {
        TodayView(
            date: date,

            focusText: Binding(
                get: { entry?.focus ?? "" },
                set: { newValue in
                    guard isToday, let entry else { return }
                    entry.focus = newValue
                    handleFocusMutation(entry)
                }
            ),

            reflectionText: Binding(
                get: { entry?.reflection ?? "" },
                set: { newValue in
                    guard isToday, let entry else { return }
                    handleReflectionMutation(entry, newValue)
                }
            ),

            openedAt: entry?.openedAt,
            lockDuration: lockDuration,
            isLocked: isLocked
        )
        .onAppear {
            ensureEntryExistsIfToday()
        }
    }

    // MARK: - Persistence

    private func ensureEntryExistsIfToday() {
        guard isToday, entry == nil else { return }

        let newEntry = DailyEntry(date: date)
        newEntry.openedAt = Date()
        modelContext.insert(newEntry)
        try? modelContext.save()
    }

    private func handleFocusMutation(_ entry: DailyEntry) {
        if TodayLockPolicy.isLocked(entry: entry),
           entry.savedAt == nil {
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
}

private struct TodayPagerPreviewWrapper: View {

    let date: Date
    let isLocked: Bool

    @State private var showStats = false

    var body: some View {
        TodayPagerView(
            date: date,
          
        )
        .modelContainer(previewContainer)
    }

    private var previewContainer: ModelContainer {
        let container = try! ModelContainer(
            for: DailyEntry.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let entry = DailyEntry(
            date: date,
            focus: isLocked ? "Finish Timeline Architecture" : "",
            reflection: isLocked ? "Everything is finally clicking." : nil,
            openedAt: isLocked ? date : Date(),
            savedAt: isLocked ? Date() : nil
        )

        container.mainContext.insert(entry)
        return container
    }
}
// MARK: - Previews

#Preview("TodayPager – Editable Today") {
    TodayPagerPreviewWrapper(
        date: Calendar.current.startOfDay(for: Date()),
        isLocked: false
    )
    .preferredColorScheme(.dark)
}

#Preview("TodayPager – Locked Past Day") {
    let yesterday = Calendar.current.date(
        byAdding: .day,
        value: -1,
        to: Calendar.current.startOfDay(for: Date())
    )!

    TodayPagerPreviewWrapper(
        date: yesterday,
        isLocked: true
    )
    .preferredColorScheme(.dark)
}
