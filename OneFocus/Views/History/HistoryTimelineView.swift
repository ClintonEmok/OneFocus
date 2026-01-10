//
//  HistoryTimelineView.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//
import SwiftUI

// MARK: - Zoom Level

enum HistoryZoomLevel {
    case day
    case week
    case month
}

// MARK: - History Timeline Coordinator

struct HistoryTimelineView: View {

    // MARK: - State

    @State private var zoom: HistoryZoomLevel = .day
    @State private var anchorDate: Date =
        Calendar.current.startOfDay(for: Date())

    // MARK: - Gesture State

    @State private var dragOffset: CGFloat = 0

    // MARK: - Constants

    private let swipeThreshold: CGFloat = 80

    // MARK: - Body

    var body: some View {
        ZStack {

            Color.background
                .ignoresSafeArea()

            content
                .offset(x: dragOffset)
                .gesture(horizontalSwipeGesture)
                .simultaneousGesture(pinchGesture)
                .animation(
                    .interactiveSpring(
                        response: 0.32,
                        dampingFraction: 0.86
                    ),
                    value: anchorDate
                )
                .animation(
                    .easeInOut(duration: 0.28),
                    value: zoom
                )
        }
    }

    // MARK: - Content Switcher

    @ViewBuilder
    private var content: some View {
        switch zoom {

        case .day:
            todayView(for: anchorDate)

        case .week:
            weekView(for: anchorDate)

        case .month:
            monthView(for: anchorDate)
        }
    }

    // MARK: - Day

    private func todayView(for date: Date) -> some View {
        TodayView(
            date: date,
            focusText: .constant(""),
            reflectionText: .constant(""),
            openedAt: nil,
            lockDuration: 30 * 60,
            isLocked: true
        )
    }

    // MARK: - Week

    private func weekView(for date: Date) -> some View {
        let weekStart = startOfWeek(for: date)

        return WeekView(
            weekStart: weekStart,
            entriesByDay: mockEntries(for: weekStart),
            onSelectDay: { selectedDay in
                withAnimation {
                    anchorDate = selectedDay
                    zoom = .day
                }
            }
        )
    }

    // MARK: - Month (stub)

    private func monthView(for date: Date) -> some View {
        VStack {
            Spacer()

            Text("Month view coming soon")
                .font(.footnote)
                .foregroundColor(.secondaryText)

            Spacer()
        }
    }

    // MARK: - Gestures

    private var horizontalSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                dragOffset = value.translation.width
            }
            .onEnded { value in
                let translation = value.translation.width

                if translation > swipeThreshold {
                    moveBackward()
                } else if translation < -swipeThreshold {
                    moveForward()
                }

                dragOffset = 0
            }
    }

    private var pinchGesture: some Gesture {
        MagnificationGesture()
            .onEnded { value in
                if value > 1.2 {
                    zoomOut()
                } else if value < 0.8 {
                    zoomIn()
                }
            }
    }

    // MARK: - Navigation Logic

    private func moveBackward() {
        switch zoom {
        case .day:
            anchorDate = Calendar.current.date(
                byAdding: .day,
                value: -1,
                to: anchorDate
            )!

        case .week:
            anchorDate = Calendar.current.date(
                byAdding: .weekOfYear,
                value: -1,
                to: anchorDate
            )!

        case .month:
            anchorDate = Calendar.current.date(
                byAdding: .month,
                value: -1,
                to: anchorDate
            )!
        }
    }

    private func moveForward() {
        switch zoom {
        case .day:
            anchorDate = Calendar.current.date(
                byAdding: .day,
                value: 1,
                to: anchorDate
            )!

        case .week:
            anchorDate = Calendar.current.date(
                byAdding: .weekOfYear,
                value: 1,
                to: anchorDate
            )!

        case .month:
            anchorDate = Calendar.current.date(
                byAdding: .month,
                value: 1,
                to: anchorDate
            )!
        }
    }

    private func zoomOut() {
        switch zoom {
        case .day:
            zoom = .week
        case .week:
            zoom = .month
        case .month:
            break
        }
    }

    private func zoomIn() {
        switch zoom {
        case .month:
            zoom = .week
        case .week:
            zoom = .day
        case .day:
            break
        }
    }

    // MARK: - Date Helpers

    private func startOfWeek(for date: Date) -> Date {
        Calendar.current.date(
            from: Calendar.current.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: date
            )
        )!
    }

    // MARK: - Mock Data (temporary)

    private func mockEntries(for weekStart: Date) -> [Date: DailyEntry] {
        var dict: [Date: DailyEntry] = [:]
        let calendar = Calendar.current

        func day(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: weekStart)!
        }

        let d1 = DailyEntry(date: day(1), focus: "Design history zoom UX")
        d1.savedAt = Date()

        let d3 = DailyEntry(date: day(3), focus: "Implement WeekView")
        d3.savedAt = Date()

        dict[day(1)] = d1
        dict[day(3)] = d3

        return dict
    }
}

// MARK: - Preview

#Preview("History Timeline") {
    HistoryTimelineView()
        .preferredColorScheme(.dark)
}
