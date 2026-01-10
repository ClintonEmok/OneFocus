//
//  MonthView.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//
import SwiftUI

// MARK: - Zoom Level

enum MonthZoomLevel {
    case days
    case weeks
}

// MARK: - Month View

struct MonthView: View {

    // MARK: - Input

    let monthStart: Date
    let entriesByDay: [Date: DailyEntry]
    let onSelectDay: (Date) -> Void
    let onSelectWeek: (Date) -> Void

    // MARK: - State

    @State private var zoomLevel: MonthZoomLevel = .days
    @State private var magnification: CGFloat = 1.0

    // MARK: - Derived

    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "LLLL"
        return f.string(from: monthStart)
    }

    private var yearTitle: String {
        String(Calendar.current.component(.year, from: monthStart))
    }

    private var daysInMonth: [Date] {
        guard let range = Calendar.current.range(of: .day, in: .month, for: monthStart)
        else { return [] }

        return range.compactMap {
            Calendar.current.startOfDay(
                for: Calendar.current.date(byAdding: .day, value: $0 - 1, to: monthStart)!
            )
        }
    }

    private var weeksInMonth: [Date] {
        let grouped = Dictionary(grouping: daysInMonth) {
            Calendar.current.date(
                from: Calendar.current.dateComponents(
                    [.yearForWeekOfYear, .weekOfYear],
                    from: $0
                )
            )!
        }
        return grouped.keys.sorted()
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 24) {

            // Header
            VStack(spacing: 6) {
                Text(monthTitle)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.primaryText)

                Text(yearTitle)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText.opacity(0.6))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)

            // Summary
            MonthSummaryView(
                focusDays: entriesByDay.count,
                reflectionDays: entriesByDay.values.filter { $0.reflection != nil }.count
            )
            .padding(.horizontal, 16)

            // Body
            Group {
                switch zoomLevel {
                case .days:
                    MonthDayGrid(
                        monthStart: monthStart,
                        entriesByDay: entriesByDay,
                        onSelectDay: onSelectDay
                    )

                case .weeks:
                    MonthWeekList(
                        weekStarts: weeksInMonth,
                        entriesByDay: entriesByDay,
                        onSelectWeek: onSelectWeek
                    )
                }
            }
            .padding(.horizontal, 16)
        }
        .gesture(pinchGesture)
    }

    // MARK: - Pinch Gesture

    private var pinchGesture: some Gesture {
        MagnificationGesture()
            .onChanged { magnification = $0 }
            .onEnded { value in
                if value < 0.9 {
                    zoomLevel = .weeks
                } else if value > 1.1 {
                    zoomLevel = .days
                }
                magnification = 1.0
            }
    }
}

// MARK: - Preview

#Preview("MonthView") {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())

    let monthStart = calendar.date(
        from: calendar.dateComponents([.year, .month], from: today)
    )!

    var entries: [Date: DailyEntry] = [:]
    for offset in [1, 3, 5, 9, 14, 18, 22] {
        let date = calendar.date(byAdding: .day, value: offset, to: monthStart)!
        let entry = DailyEntry(date: date, focus: "Focus")
        entry.savedAt = Date()
        entries[calendar.startOfDay(for: date)] = entry
    }

    return MonthView(
        monthStart: monthStart,
        entriesByDay: entries,
        onSelectDay: { _ in },
        onSelectWeek: { _ in }
    )
    .preferredColorScheme(.dark)
}
