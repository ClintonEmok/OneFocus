//
//  WeekView.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//
import SwiftUI

/// Vertical, read-only week view
/// Displays 7 days (Mon–Sun) as DayRowView
struct WeekView: View {

    // MARK: - Input

    /// Start of week (Monday)
    let weekStart: Date

    /// Entries keyed by day (startOfDay)
    let entriesByDay: [Date: DailyEntry]

    /// Called when user taps a day
    let onSelectDay: (Date) -> Void

    // MARK: - Derived

    private var daysOfWeek: [Date] {
        (0..<7).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: weekStart)
        }
    }

    private var today: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var weekNumber: Int {
        Calendar.current.component(.weekOfYear, from: weekStart)
    }

    private var yearForWeek: Int {
        Calendar.current.component(.yearForWeekOfYear, from: weekStart)
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 16) {

            // MARK: - Week Header

            HStack(spacing: 4) {
                            Text("Week \(weekNumber)")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.primaryText)
Spacer()
                Text(String(yearForWeek))
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(Color.secondaryText.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)

            // MARK: - Days

            VStack(spacing: 12) {
                ForEach(daysOfWeek, id: \.self) { day in
                    let entry = entriesByDay[day]

                    DayRowView(
                        date: day,
                        focusText: entry?.focus ?? "",
                        isToday: Calendar.current.isDate(day, inSameDayAs: today),
                        isEmpty: entry == nil,
                        isLocked: entry?.savedAt != nil
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onSelectDay(day)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - Previews

#Preview("Week – Mixed Days") {
    WeekViewPreview()
        .preferredColorScheme(.dark)
}

private struct WeekViewPreview: View {

    private let calendar = Calendar.current
    private let today = Calendar.current.startOfDay(for: Date())

    private var weekStart: Date {
        calendar.date(
            from: calendar.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: today
            )
        )!
    }

    private var mockEntries: [Date: DailyEntry] {
        var dict: [Date: DailyEntry] = [:]

        func day(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: weekStart)!
        }

        let d1 = DailyEntry(date: day(0), focus: "Design week view")
        d1.savedAt = Date()

        let d3 = DailyEntry(date: day(2), focus: "Ship history zoom UX")
        d3.savedAt = Date()

        let d5 = DailyEntry(date: day(4), focus: "Refine lock aftermath")
        d5.savedAt = Date()

        dict[day(0)] = d1
        dict[day(2)] = d3
        dict[day(4)] = d5

        return dict
    }

    var body: some View {
        WeekView(
            weekStart: weekStart,
            entriesByDay: mockEntries,
            onSelectDay: { _ in }
        )
    }
}
