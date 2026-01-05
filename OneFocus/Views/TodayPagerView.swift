import SwiftUI
import UIKit

// MARK: - Timeline Page

enum TimelinePage: Equatable {
    case day(Date)
    case stats
}

// MARK: - Today Pager View

struct TodayPagerView: View {

    // MARK: - State

    @State private var currentPage: TimelinePage =
        .day(Calendar.current.startOfDay(for: Date()))

    @State private var dragOffset: CGFloat = 0
    @State private var showingDatePicker = false

    // MARK: - Constants

    private let pageWidth = UIScreen.main.bounds.width
    private let parallaxFactor: CGFloat = 0.35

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
                focusDays: mockStats.focusDays,
                reflectionDays: mockStats.reflectionDays,
                recentFocus: mockStats.recentFocus
            )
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
                        return Calendar.current.startOfDay(for: Date())
                    },
                    set: { newValue in
                        jump(to: newValue)
                        showingDatePicker = false
                    }
                ),
                in: ...Calendar.current.startOfDay(for: Date()),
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
                        // ➡️ Past
                        moveToPreviousDay(from: date)
                    } else if translation < -pageWidth * 0.25 {
                        // ⬅️ Future
                        if isToday(date) {
                            currentPage = .stats
                        } else {
                            moveToNextDay(from: date)
                        }
                    }

                case .stats:
                    if translation > pageWidth * 0.25 {
                        // ➡️ Back to Today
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

    // MARK: - Today View Factory

    private func todayView(for date: Date) -> some View {
        let key = Calendar.current.startOfDay(for: date)

        let entry = mockStore[key] ?? MockEntry(
            focus: "",
            reflection: "",
            openedAt: nil,
            isLocked: true
        )

        return TodayView(
            date: key,
            focusText: entry.focus,
            reflectionText: entry.reflection,
            openedAt: entry.openedAt,
            lockDuration: 30 * 60,
            isLocked: entry.isLocked
        )
    }
}


// MARK: - Mock Data

private struct MockEntry {
    let focus: String
    let reflection: String
    let openedAt: Date?
    let isLocked: Bool
}

private let mockStore: [Date: MockEntry] = {
    let cal = Calendar.current
    let today = cal.startOfDay(for: Date())

    func day(_ offset: Int) -> Date {
        cal.date(byAdding: .day, value: offset, to: today)!
    }

    return [
        day(0): .init(
            focus: "",
            reflection: "",
            openedAt: Date(),
            isLocked: false
        ),
        day(-1): .init(
            focus: "Ship the Stats UX",
            reflection: "Keeping it calm made everything click.",
            openedAt: cal.date(byAdding: .hour, value: -8, to: day(-1)),
            isLocked: true
        ),
        day(-2): .init(
            focus: "Design empty-day UX",
            reflection: "",
            openedAt: cal.date(byAdding: .hour, value: -7, to: day(-2)),
            isLocked: true
        )
    ]
}()

private let mockStats = (
    focusDays: 12,
    reflectionDays: 7,
    recentFocus: "Build a calm, intentional journaling experience"
)

// MARK: - Preview

#Preview("Today + Stats Pager") {
    TodayPagerView()
        .preferredColorScheme(.dark)
}
