import SwiftUI
import SwiftData
import UIKit

// MARK: - Timeline Root View

struct TimelineRootView: View {

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \DailyEntry.date, order: .reverse)
    private var allEntries: [DailyEntry]

    // MARK: - State

    @State private var zoom: TimelineZoom =
        .day(Calendar.current.startOfDay(for: Date()))

    @State private var dragOffset: CGSize = .zero

    /// Tracks last active day to detect midnight rollover
    @State private var lastActiveDay: Date =
        Calendar.current.startOfDay(for: Date())

    // MARK: - Constants

    private let horizontalThreshold: CGFloat = 80
    private let verticalThreshold: CGFloat = 120
    private let parallaxFactor: CGFloat = 0.25

    // MARK: - Haptics

    private let boundaryHaptic = UIImpactFeedbackGenerator(style: .soft)

    // MARK: - Body

    var body: some View {
        ZStack {

            // Background
            Color.background
                .ignoresSafeArea()
                .offset(x: dragOffset.width * parallaxFactor)

            content
                .offset(x: dragOffset.width)
                .gesture(combinedGesture)
                .animation(
                    .interactiveSpring(
                        response: 0.32,
                        dampingFraction: 0.86
                    ),
                    value: zoom
                )
        }
        .onAppear {
            boundaryHaptic.prepare()
            handleMidnightRolloverIfNeeded()
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: UIApplication.willEnterForegroundNotification
            )
        ) { _ in
            handleMidnightRolloverIfNeeded()
        }
    }

    // MARK: - Content Router

    @ViewBuilder
    private var content: some View {
        switch zoom {

        case .day(let date):
            TodayPagerView(date: date)

        case .week(let weekStart):
            WeekView(
                weekStart: weekStart,
                entriesByDay: entriesByDay,
                onSelectDay: { transition(to: .day($0)) }
            )

        case .month(let monthStart):
            MonthView(
                monthStart: monthStart,
                entriesByDay: entriesByDay,
                onSelectDay: { transition(to: .day($0)) },
                onSelectWeek: { transition(to: .week($0)) }
            )

        case .stats:
            StatsView(
                focusDays: focusDays,
                reflectionDays: reflectionDays,
                recentFocus: recentFocus
            )
        }
    }

    // MARK: - Combined Gesture

    private var combinedGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height

                if abs(dx) > abs(dy) {
                    handleHorizontalSwipe(dx)
                } else {
                    handleVerticalSwipe(dy)
                }

                dragOffset = .zero
            }
    }

    // MARK: - Horizontal Navigation

    private func handleHorizontalSwipe(_ dx: CGFloat) {
        guard abs(dx) > horizontalThreshold else { return }

        switch zoom {

        case .day(let date):
            if dx > 0 {
                transition(to: .day(previousDay(from: date)))
            } else {
                isToday(date)
                ? transition(to: .stats)
                : transition(to: .day(nextDay(from: date)))
            }

        case .week(let weekStart):
            transition(
                to: .week(
                    Calendar.current.date(
                        byAdding: .weekOfYear,
                        value: dx > 0 ? -1 : 1,
                        to: weekStart
                    )!
                )
            )

        case .month(let monthStart):
            transition(
                to: .month(
                    Calendar.current.date(
                        byAdding: .month,
                        value: dx > 0 ? -1 : 1,
                        to: monthStart
                    )!
                )
            )

        case .stats:
            if dx > 0 {
                transition(to: .day(today))
            } else {
                boundaryHaptic.impactOccurred()
            }
        }
    }

    // MARK: - Vertical Zoom

    private func handleVerticalSwipe(_ dy: CGFloat) {
        guard abs(dy) > verticalThreshold else { return }
        dy < 0 ? zoomOut() : zoomIn()
    }

    private func zoomOut() {
        switch zoom {
        case .day(let date):
            transition(to: .week(startOfWeek(for: date)))
        case .week(let week):
            transition(to: .month(startOfMonth(for: week)))
        default:
            boundaryHaptic.impactOccurred()
        }
    }

    private func zoomIn() {
        switch zoom {
        case .week(let week):
            transition(to: .day(week))
        case .month(let month):
            transition(to: .week(month))
        default:
            boundaryHaptic.impactOccurred()
        }
    }

    // MARK: - Transition Helper

    private func transition(to newZoom: TimelineZoom) {
        withAnimation(.easeInOut(duration: 0.3)) {
            zoom = newZoom
        }
    }

    // MARK: - Midnight Rollover

    private func handleMidnightRolloverIfNeeded() {
        let today = Calendar.current.startOfDay(for: Date())

        guard lastActiveDay < today else { return }

        finalizeDay(lastActiveDay)
        ensureTodayEntryExists(today)

        lastActiveDay = today

        // Snap back to today if user was viewing a day
        if case .day = zoom {
            transition(to: .day(today))
        }
    }

    private func finalizeDay(_ day: Date) {
        guard let entry = entry(for: day) else { return }

        if !entry.focus.isEmpty && entry.savedAt == nil {
            entry.savedAt = Date()
        }

        try? modelContext.save()
    }

    private func ensureTodayEntryExists(_ today: Date) {
        guard entry(for: today) == nil else { return }

        let entry = DailyEntry(date: today)
        entry.openedAt = Date()

        modelContext.insert(entry)
        try? modelContext.save()
    }

    // MARK: - Entry Lookup

    private func entry(for date: Date) -> DailyEntry? {
        allEntries.first {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    // MARK: - Date Helpers

    private var today: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: today)
    }

    private func previousDay(from date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -1, to: date)!
    }

    private func nextDay(from date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: 1, to: date)!
    }

    private func startOfWeek(for date: Date) -> Date {
        Calendar.current.date(
            from: Calendar.current.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: date
            )
        )!
    }

    private func startOfMonth(for date: Date) -> Date {
        Calendar.current.date(
            from: Calendar.current.dateComponents([.year, .month], from: date)
        )!
    }

    // MARK: - Derived Data

    private var entriesByDay: [Date: DailyEntry] {
        Dictionary(
            grouping: allEntries,
            by: { Calendar.current.startOfDay(for: $0.date) }
        )
        .compactMapValues { $0.first }
    }

    // MARK: - Stats Derived

    private var focusDays: Int {
        allEntries.filter { !$0.focus.isEmpty }.count
    }

    private var reflectionDays: Int {
        allEntries.filter { $0.reflection != nil }.count
    }

    private var recentFocus: String? {
        allEntries.first { !$0.focus.isEmpty }?.focus
    }
}

// MARK: - Preview

#Preview("Timeline Root – Midnight Rollover") {
    TimelineRootView()
        .preferredColorScheme(.dark)
        .modelContainer(for: DailyEntry.self, inMemory: true)
}
