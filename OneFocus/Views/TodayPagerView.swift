import SwiftUI
import SwiftData
import UIKit
import Combine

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

    // MARK: - State

    @State private var currentPage: TimelinePage =
        .day(Calendar.current.startOfDay(for: Date()))

    @State private var dragOffset: CGFloat = 0
    @State private var showingDatePicker = false

    // MARK: - Constants

    private let pageWidth = UIScreen.main.bounds.width
    private let parallaxFactor: CGFloat = 0.35
    private let lockDuration = TodayLockPolicy.lockDuration

    // MARK: - Haptics

    private let boundaryHaptic = UIImpactFeedbackGenerator(style: .soft)

    // MARK: - Body

    var body: some View {
        ZStack {

            // Background parallax
            Color.background
                .ignoresSafeArea()
                .offset(x: dragOffset * parallaxFactor)

            // Foreground content
            HStack(spacing: 0) {
                pageContent
                    .frame(width: pageWidth)
            }
            .offset(x: dragOffset)
            .gesture(horizontalSwipeGesture)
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
            StatsView(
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

        return TodayView(
            date: day,

            focusText: Binding(
                get: { entry?.focus ?? "" },
                set: { newValue in
                    // Only allow mutation for today
                    if isToday(day), let entry {
                        entry.focus = newValue
                        handleFocusMutation(entry)
                    }
                }
            ),

            reflectionText: Binding(
                get: { entry?.reflection ?? "" },
                set: { newValue in
                    if isToday(day), let entry {
                        handleReflectionMutation(entry, newValue)
                    }
                }
            ),

            openedAt: entry?.openedAt,
            lockDuration: lockDuration,
            isLocked: entry?.savedAt != nil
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

// MARK: - Preview

#Preview("Today Pager – Focus Persistence") {
    TodayPagerView()
        .preferredColorScheme(.dark)
        .modelContainer(for: DailyEntry.self, inMemory: true)
}
#Preview("Today + Stats Pager") {
    TodayPagerView()
        .preferredColorScheme(.dark)
}
