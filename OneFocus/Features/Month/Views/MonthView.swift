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
                for: Calendar.current.date(
                    byAdding: .day,
                    value: $0 - 1,
                    to: monthStart
                )!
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
        ZStack {

            // MARK: - Background (full bleed)

            Color.background
                .ignoresSafeArea()

            VStack(spacing: 24) {

                // MARK: - Header

                HStack(spacing: 6) {
                    Text(monthTitle)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.primaryText)

                    Spacer()

                    Text(yearTitle)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Color.secondaryText.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                // MARK: - Summary

                MonthSummaryView(
                    focusDays: entriesByDay.count,
                    reflectionDays: entriesByDay.values.filter { $0.reflection != nil }.count
                )
                .padding(.horizontal, 16)

                // MARK: - Body (Days / Weeks)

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
                // IMPORTANT:
                // Do NOT put contentShape / gestures here that block taps
                .onTapGesture(count: 2) {
                    toggleZoomLevel()
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } .simultaneousGesture(
            TapGesture(count: 2)
                .onEnded {
                    toggleZoomLevel()
                }
        )
    }

    // MARK: - Zoom Toggle

    private func toggleZoomLevel() {
        withAnimation(.easeInOut(duration: 0.25)) {
            zoomLevel = (zoomLevel == .days) ? .weeks : .days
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
