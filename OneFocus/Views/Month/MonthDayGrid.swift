//
//  MonthDayGrid.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import SwiftUI

struct MonthDayGrid: View {

    let monthStart: Date
    let entriesByDay: [Date: DailyEntry]
    let onSelectDay: (Date) -> Void

    private var daysInMonth: [Date] {
        guard let range = Calendar.current.range(of: .day, in: .month, for: monthStart)
        else { return [] }

        return range.compactMap {
            Calendar.current.date(byAdding: .day, value: $0 - 1, to: monthStart)
        }
    }

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible()), count: 7),
            spacing: 16
        ) {
            ForEach(daysInMonth, id: \.self) { day in
                dayCell(day)
            }
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let entry = entriesByDay[day]
        let isToday = Calendar.current.isDateInToday(day)

        return VStack(spacing: 6) {
            Text("\(Calendar.current.component(.day, from: day))")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primaryText)

            if entry != nil {
                Circle()
                    .fill(Color.accentPurple)
                    .frame(width: 4, height: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            Group {
                if isToday {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.accentPurple.opacity(0.12))
                }
            }
        )
        .contentShape(Rectangle())
        .onTapGesture { onSelectDay(day) }
    }
}

#Preview("Month Day Grid") {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())

    let monthStart = calendar.date(
        from: calendar.dateComponents([.year, .month], from: today)
    )!

    var entries: [Date: DailyEntry] = [:]
    for offset in [0, 2, 6, 9, 15, 20, 26] {
        let date = calendar.date(byAdding: .day, value: offset, to: monthStart)!
        let entry = DailyEntry(date: date, focus: "Focus")
        entry.savedAt = Date()
        entries[calendar.startOfDay(for: date)] = entry
    }

    return MonthDayGrid(
        monthStart: monthStart,
        entriesByDay: entries,
        onSelectDay: { _ in }
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
