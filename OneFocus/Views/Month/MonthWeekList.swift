//
//  MonthWeekList.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import SwiftUI

struct MonthWeekList: View {

    let weekStarts: [Date]
    let entriesByDay: [Date: DailyEntry]
    let onSelectWeek: (Date) -> Void

    var body: some View {
        VStack(spacing: 20) {
            ForEach(weekStarts, id: \.self) { weekStart in
                weekRow(weekStart)
            }
        }
    }

    private func weekRow(_ weekStart: Date) -> some View {
        let weekNumber = Calendar.current.component(.weekOfYear, from: weekStart)

        let focusCount = entriesByDay.keys.filter {
            Calendar.current.isDate(
                $0,
                equalTo: weekStart,
                toGranularity: .weekOfYear
            )
        }.count

        return HStack {
            Text("Week \(weekNumber)")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            Text("\(focusCount) days")
                .font(.caption)
                .foregroundColor(Color.secondaryText.opacity(0.6))
        }
        .contentShape(Rectangle())
        .onTapGesture { onSelectWeek(weekStart) }
    }
}

#Preview("Month Week List") {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())

    let monthStart = calendar.date(
        from: calendar.dateComponents([.year, .month], from: today)
    )!

    let days = (0..<28).compactMap {
        calendar.date(byAdding: .day, value: $0, to: monthStart)
    }

    let weekStarts = Dictionary(grouping: days) {
        calendar.date(
            from: calendar.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: $0
            )
        )!
    }
    .keys
    .sorted()

    var entries: [Date: DailyEntry] = [:]
    for offset in [1, 2, 3, 8, 9, 14, 20] {
        let date = calendar.date(byAdding: .day, value: offset, to: monthStart)!
        let entry = DailyEntry(date: date, focus: "Focus")
        entry.savedAt = Date()
        entries[calendar.startOfDay(for: date)] = entry
    }

    return MonthWeekList(
        weekStarts: weekStarts,
        entriesByDay: entries,
        onSelectWeek: { _ in }
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
