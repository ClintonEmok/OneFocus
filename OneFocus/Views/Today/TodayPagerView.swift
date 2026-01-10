import SwiftUI
import SwiftData
import UIKit

// MARK: - Timeline Page

enum TimelinePage: Equatable {
    case day(Date)
    case stats
}

// MARK: - Today Pager View

struct TodayPagerView: View {

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \DailyEntry.date, order: .reverse)
    private var allEntries: [DailyEntry]

    // MARK: - Input

    let date: Date

    // MARK: - State

    @State private var currentPage: TimelinePage
    @State private var dragOffset: CGFloat = 0
    @State private var showingDatePicker = false

    // MARK: - Constants

    private let pageWidth = UIScreen.main.bounds.width
    private let parallaxFactor: CGFloat = 0.35
    private let lockDuration = TodayLockPolicy.lockDuration

    // MARK: - Haptics

    private let boundaryHaptic = UIImpactFeedbackGenerator(style: .soft)

    // MARK: - Init

    init(date: Date) {
        self.date = Calendar.current.startOfDay(for: date)
        _currentPage = State(initialValue: .day(Calendar.current.startOfDay(for: date)))
    }

    // MARK: - Body

    var body: some View {
        ZStack {

            Color.background
                .ignoresSafeArea()
                .offset(x: dragOffset * parallaxFactor)

            HStack(spacing: 0) {
                pageContent
                    .frame(width: pageWidth)
            }
            .offset(x: dragOffset)
            .simultaneousGesture(horizontalSwipeGesture)
            .animation(
                .interactiveSpring(
                    response: 0.32,
                    dampingFraction: 0.86
                ),
                value: currentPage
            )
        }
        .onAppear {
            boundaryHaptic.prepare()
        }
        .sheet(isPresented: $showingDatePicker) {
            datePickerSheet
        }
    }

    // MARK: - Page Content

    @ViewBuilder
    private var pageContent: some View {
        switch currentPage {

        case .day(let date):
            todayView(for: date)
                .overlay(alignment: .top) {
                    tappableDateOverlay
                }

        case .stats:
            StatsOldView(
                focusDays: 0,
                reflectionDays: 0,
                recentFocus: nil
            )
        }
    }

    // MARK: - Today View Factory (History-safe)

    private func todayView(for date: Date) -> some View {
        let day = Calendar.current.startOfDay(for: date)
        let entry = entry(for: day)
        let editable = isToday(day)

        return TodayView(
            date: day,
            focusText: Binding(
                get: { entry?.focus ?? "" },
                set: { newValue in
                    guard editable, let entry else { return }
                    entry.focus = newValue
                    handleFocusMutation(entry)
                }
            ),
            reflectionText: Binding(
                get: { entry?.reflection ?? "" },
                set: { newValue in
                    guard editable, let entry else { return }
                    handleReflectionMutation(entry, newValue)
                }
            ),
            openedAt: entry?.openedAt,
            isLocked: entry?.savedAt != nil,
            isEditable: editable
        )
    }

    // MARK: - Entry lookup

    private func entry(for date: Date) -> DailyEntry? {
        let day = Calendar.current.startOfDay(for: date)
        return allEntries.first {
            Calendar.current.isDate($0.date, inSameDayAs: day)
        }
    }


    // MARK: - Date Tap Overlay

    private var tappableDateOverlay: some View {
        Color.clear
            .frame(height: 80)
            .contentShape(Rectangle())
            .onTapGesture {
                showingDatePicker = true
            }
    }

    // MARK: - Date Picker Sheet

    private var datePickerSheet: some View {
        VStack(spacing: 16) {
            Text("Jump to date")
                .font(.headline)

            DatePicker(
                "",
                selection: Binding(
                    get: {
                        if case .day(let date) = currentPage {
                            return date
                        }
                        return today
                    },
                    set: { newValue in
                        jump(to: newValue)
                        showingDatePicker = false
                    }
                ),
                in: ...today,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
        }
        .padding()
        .presentationDetents([.medium])
    }

    // MARK: - Gesture

    private var horizontalSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                dragOffset = value.translation.width
            }
            .onEnded { value in
                let translation = value.translation.width

                switch currentPage {

                case .day(let date):
                    if translation > pageWidth * 0.25 {
                        moveToPreviousDay(from: date)
                    } else if translation < -pageWidth * 0.25 {
                        if isToday(date) {
                            currentPage = .stats
                        } else {
                            moveToNextDay(from: date)
                        }
                    }

                case .stats:
                    if translation > pageWidth * 0.25 {
                        currentPage = .day(today)
                    } else {
                        boundaryHaptic.impactOccurred()
                    }
                }

                dragOffset = 0
            }
    }

    // MARK: - Navigation

    private func moveToPreviousDay(from date: Date) {
        currentPage = .day(
            Calendar.current.date(byAdding: .day, value: -1, to: date)!
        )
    }

    private func moveToNextDay(from date: Date) {
        let next = Calendar.current.date(
            byAdding: .day,
            value: 1,
            to: date
        )!

        if next <= today {
            currentPage = .day(next)
        }
    }

    private func jump(to date: Date) {
        currentPage = .day(Calendar.current.startOfDay(for: date))
    }

    // MARK: - Helpers

    private var today: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: today)
    }

    // MARK: - Persistence helpers (today only)

    private func handleFocusMutation(_ entry: DailyEntry) {

        // Finalize focus when the timer has expired
        if TodayLockPolicy.hasTimerExpired(openedAt: entry.openedAt),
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

// MARK: - Preview

#Preview("TodayPagerView – Editable Today + Read-only Past") {
    let container = try! ModelContainer(
        for: DailyEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let cal = Calendar.current
    let today = cal.startOfDay(for: Date())
    let yesterday = cal.date(byAdding: .day, value: -1, to: today)!

    let e1 = DailyEntry(date: today, focus: "")
    e1.openedAt = Date()
    container.mainContext.insert(e1)

    let e2 = DailyEntry(date: yesterday, focus: "Read-only past day")
    e2.savedAt = Date()
    e2.reflection = "This should not be editable."
    container.mainContext.insert(e2)

    return TodayPagerView(date: today)
        .preferredColorScheme(.dark)
        .modelContainer(container)
}
